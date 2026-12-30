#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 The SPARX Team
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: solves an EM structure with the mom25d method of moments, a cross-check of the Palace results
"""Solve one GDS of verification/em/layout with mom25d and write <gds name>_mom.sNp.

The inputs are those of palace_sim.py: the same GDS, the port markers on layers 201 and up, the
same stackup XML of the PDK and the same frequency sweep.
"""
import argparse
import json
import math
import os
import sys
import time
from importlib.metadata import distribution

import klayout.db as kdb
import numpy as np
import skrf
from gds2palace import stackup_reader
from shapely import Polygon

try:
    from mom25d.skeleton import Slab, Structure
except ModuleNotFoundError as error:
    raise SystemExit(f"ERROR: {error}. mom25d.skeleton ships with IIC-OSIC-TOOLS 2027.01 or later.")

UM = 1e-6
METALS = {"TM2": "TopMetal2", "TM1": "TopMetal1", "M5": "Metal5", "M4": "Metal4", "M3": "Metal3", "M2": "Metal2",
          "M1": "Metal1"}

# Number of current sheets that stand for the thickness of a metal, see verification/em/comparison/README.md.
TOP_METAL_SHEETS = 4
THIN_METAL_SHEETS = 2
GROUND_SHEETS = 1  # on its upper face, enough for a ground plane with no metal below it
# Tolerances of the solver, the next one if the sweep takes the scatter of the solutions for noise and stops early. The
# default of 3e-3 does so for the 160 GHz BPF, 1e-3 for the 300 GHz BLC.
TOLERANCES = (1e-3, 3e-4, 1e-4)
ACCURACY = 1e-3  # largest estimated error of the solver and the interpolation, for this mesh


def parse_args():
    parser = argparse.ArgumentParser(description="Solve an EM structure of SPARX with mom25d")
    parser.add_argument("gds", help="GDSII file with the geometry and the port markers")
    parser.add_argument("--out_dir", required=True, help="folder of the Touchstone file")
    parser.add_argument("--f_center", type=float, required=True, help="center frequency in Hz, swept from 0.5 to 1.5 times it")
    parser.add_argument("--signal_cross_section", choices=METALS, default="TM2", help="signal metal of the ports")
    parser.add_argument("--ground_cross_section", choices=METALS, default="M5", help="ground metal of the ports")
    parser.add_argument("--Z0", type=float, default=50.0, help="reference impedance of the ports in Ohms")
    parser.add_argument("--termination_port", choices=METALS, default=None,
                        help="the last port lies in the plane of this metal, across a gap in x (the core's R4)")
    parser.add_argument("--stackup", default="SG13G2_nosub.xml", help="stackup XML, a name in the PDK or a path")
    parser.add_argument("--threads", type=int, default=4, help="number of threads")
    return parser.parse_args()


def resolve_stackup(stackup):
    """A path as it is, a bare name from the folders of the PDK that palace_sim.py searches."""
    pdk = os.path.join(os.environ.get("PDK_ROOT", ""), os.environ.get("PDK", "ihp-sg13g2"))
    folder = os.path.join(pdk, "libs.tech", "palace")
    candidates = [stackup] if os.path.dirname(stackup) else [
        os.path.join(folder, "XML_stackup", "legacy", stackup), os.path.join(folder, "workflow", stackup)]
    for path in candidates:
        if os.path.isfile(path):
            return path
    raise SystemExit("ERROR: stackup not found: " + ", ".join(candidates))


def read_first_line(path):
    try:
        with open(path, encoding="utf-8") as file:
            return file.readline().strip() or "unknown"
    except OSError:
        return "unknown"


def mom25d_version():
    """Version and commit. Only the commit tells two builds apart, the image keeps it in SOURCES of the checkout that pip
    installed mom25d from, the parent of the folder in direct_url.json."""
    package = distribution("mom25d")
    folder = json.loads(package.read_text("direct_url.json") or "{}").get("url", "").removeprefix("file://")
    return f"{package.version} {read_first_line(os.path.join(os.path.dirname(folder), 'SOURCES')).split()[-1]}"


class Gds:
    """Polygons of the GDS in metres. Only datatype 0 counts, as in palace_sim.py, so the Metal5 slits are left out."""

    def __init__(self, path):
        self.layout = kdb.Layout()
        self.layout.read(path)
        self.cell = self.layout.top_cell()

    def region(self, layer):
        index = self.layout.find_layer(layer, 0)
        return kdb.Region() if index is None else kdb.Region(self.cell.begin_shapes_rec(index)).merged()

    def polygons(self, layer):
        scale = self.layout.dbu * UM
        for polygon in self.region(layer).each():
            holes = [[(p.x * scale, p.y * scale) for p in polygon.each_point_hole(k)] for k in range(polygon.holes())]
            yield Polygon([(p.x * scale, p.y * scale) for p in polygon.each_point_hull()], holes)

    def markers(self):
        """Boxes of the port markers on layers 201, 202, ... in um."""
        boxes = []
        while not (region := self.region(201 + len(boxes))).is_empty():
            boxes.append(region.bbox().to_dtype(self.layout.dbu))
        return boxes


def slabs(materials, dielectrics):
    """The dielectrics from bottom to top. mom25d has open air above them, so the air of the Palace box is dropped."""
    layers = [(d, materials.get_by_name(d.material)) for d in reversed(dielectrics.dielectrics)]
    while layers and layers[-1][1].eps == 1 and layers[-1][1].sigma == 0:
        layers.pop()
    return [Slab(d.thickness * UM, m.eps, m.tand, m.sigma) for d, m in layers]


def build(args, gds, stackup):
    materials, dielectrics, layers = stackup_reader.read_substrate(stackup)
    chip = Structure(slabs(materials, dielectrics))
    signal, ground = METALS[args.signal_cross_section], METALS[args.ground_cross_section]

    drawn = [layer for layer in layers.metals if not gds.region(int(layer.layernum)).is_empty()]
    metals = sorted((layer for layer in drawn if not layer.is_via), key=lambda layer: layer.zmin)
    for metal in metals:
        sheets = (GROUND_SHEETS if metal.name == ground and metal is metals[0] else
                  TOP_METAL_SHEETS if metal.name.startswith("TopMetal") else THIN_METAL_SHEETS)
        chip.add_metal(metal.name, z=metal.zmin * UM, t=(metal.zmax - metal.zmin) * UM,
                       sigma=materials.get_by_name(metal.material).sigma, sheets=sheets, ground=metal.name == ground)
    for via in (layer for layer in drawn if layer.is_via):
        below = [metal.name for metal in metals if math.isclose(metal.zmax, via.zmin, abs_tol=1e-3)]
        above = [metal.name for metal in metals if math.isclose(metal.zmin, via.zmax, abs_tol=1e-3)]
        if not below or not above:
            raise SystemExit(f"ERROR: {via.name} is drawn without the metal below or above it")
        chip.add_via_layer(via.name, below[0], above[0], materials.get_by_name(via.material).sigma)
    for layer in drawn:
        for polygon in gds.polygons(int(layer.layernum)):
            chip.add_polygon(layer.name, polygon)

    markers = gds.markers()
    if not markers:
        raise SystemExit("ERROR: no port markers on layer 201 and up")
    for number, box in enumerate(markers, 1):
        left, right, bottom, top = (value * UM for value in (box.left, box.right, box.bottom, box.top))
        x, y = (left + right) / 2, (bottom + top) / 2
        if args.termination_port and number == len(markers):
            # plus on the right, the direction 'x' of the Palace port
            metal = METALS[args.termination_port]
            chip.add_port(f"P{number}", metal, metal, ((right, bottom), (right, top)),
                          minus_line=((left, bottom), (left, top)), z_ref=args.Z0)
        else:
            line = ((x, bottom), (x, top)) if box.width() < box.height() else ((left, y), (right, y))
            chip.add_port(f"P{number}", signal, ground, line, z_ref=args.Z0)
    return chip


def main():
    args = parse_args()
    stackup = resolve_stackup(args.stackup)
    commit = read_first_line(os.path.join(os.environ.get("PDK_ROOT", ""), os.environ.get("PDK", "ihp-sg13g2"), "COMMIT"))
    print("Stackup:    ", stackup)
    print("PDK commit: ", commit)
    print("mom25d:     ", mom25d_version(), flush=True)

    start = time.perf_counter()
    chip = build(args, Gds(args.gds), stackup)
    mesh = chip.mesh()
    freqs = np.linspace(0.5, 1.5, 101) * args.f_center
    for tolerance in TOLERANCES:
        result = chip.sweep(freqs, ACCURACY, mesh=mesh, tol=tolerance, threads=min(args.threads, os.cpu_count() or 1))
        if result.error <= ACCURACY:
            break
    print(f"{len(chip.ports)} ports, {mesh.n_unknowns} unknowns, {result.solved.sum()} of {len(freqs)} frequencies "
          f"solved in {time.perf_counter() - start:.0f} s, estimated error {result.error:.1e}")

    # A sweep that ran into noise or out of points only warns, and its interpolated S can be off by 0.01 and more.
    if not result.error <= ACCURACY:
        sys.exit(f"ERROR: the sweep stopped at an estimated error of {result.error:.1e} (reason: {result.reason}), "
                 f"{ACCURACY:.0e} is required. No Touchstone file written.")

    # With the extension, since skrf adds none to a name with a dot in it (sparx76.5_wpd).
    name = f"{os.path.splitext(os.path.basename(args.gds))[0]}_mom.s{len(chip.ports)}p"
    network = skrf.Network(f=freqs, f_unit="Hz", s=result.S, z0=args.Z0)
    network.frequency.unit = "ghz"
    network.comments = "\n".join([
        f" mom25d {mom25d_version()}", f" {os.path.basename(stackup)} of PDK {commit}",
        f" {mesh.n_unknowns} unknowns, {result.solved.sum()} of {len(freqs)} frequencies solved"])
    # The solver works in single precision, more digits would only carry its rounding.
    network.write_touchstone(name, dir=args.out_dir, skrf_comment=False, form="db", format_spec_freq="{:.6f}",
                             format_spec_A="{:.5f}", format_spec_B="{:.4f}")
    print("Wrote", os.path.join(args.out_dir, name))


if __name__ == "__main__":
    main()
