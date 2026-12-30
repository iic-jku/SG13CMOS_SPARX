#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 The SPARX Team
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: compares the mom25d and the Palace S-parameters of an EM structure, fails above a limit
"""Print the difference of the two solvers and draw it, one column of axes per excited port.

The difference is |dS|, the magnitude of the complex difference of one S-parameter, so it counts the
phase as well. The limit holds from 0.875 to 1.125 times the center frequency (140 to 180 GHz at 160 GHz).
"""
import argparse
import os
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import skrf
from matplotlib.ticker import MaxNLocator

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../testbenches/xschem/plot_simulations"))
from sparam_plot import set_style

BAND = (0.875, 1.125)


def parse_args():
    parser = argparse.ArgumentParser(description="Compare the mom25d and the Palace S-parameters of an EM structure")
    parser.add_argument("palace", help="raw Touchstone file of Palace")
    parser.add_argument("mom", help="Touchstone file of mom25d")
    parser.add_argument("--f_center", type=float, required=True, help="center frequency in Hz")
    parser.add_argument("--tol", type=float, required=True, help="largest |dS| in the band around the center frequency")
    parser.add_argument("--png", required=True, help="figure to write")
    return parser.parse_args()


def db(s):
    return 20 * np.log10(np.maximum(np.abs(s), 1e-6))


def worst(delta, freqs, rows):
    """Largest |dS| of the given frequency rows and where it is."""
    k, i, j = np.unravel_index(np.argmax(np.where(rows[:, None, None], delta, 0)), delta.shape)
    return delta[k, i, j], f"S{i + 1}{j + 1} at {freqs[k] / 1e9:g} GHz"


def plot(args, freqs, palace, mom, delta, title):
    set_style(plt)
    n = palace.shape[1]
    fig, axes = plt.subplots(2, n, figsize=(2.7 * n + 1.4, 5.6), sharex=True, sharey="row", squeeze=False,
                             height_ratios=(3, 2))
    ghz = freqs / 1e9
    colors = [plt.get_cmap("turbo")((i + 0.5) / n) for i in range(n)]
    for j in range(n):
        top, bottom = axes[0][j], axes[1][j]
        for i in range(n):
            top.plot(ghz, db(palace[:, i, j]), color=colors[i], linewidth=1.3)
            top.plot(ghz, db(mom[:, i, j]), color=colors[i], linewidth=1.3, linestyle=(0, (4, 2)))
            bottom.plot(ghz, delta[:, i, j], color=colors[i], linewidth=1.3)
        bottom.plot([edge * args.f_center / 1e9 for edge in BAND], [args.tol] * 2, color="0.25", linewidth=1.5)
        top.set_title(rf"excite port {j + 1}  ($S_{{i{j + 1}}}$)")
        for ax in (top, bottom):
            ax.grid(visible=True, which="major")
            ax.margins(x=0)
            ax.xaxis.set_major_locator(MaxNLocator(5))
            ax.tick_params(labelsize=8)
    axes[0][0].set_ylabel(r"$|S_{ij}|$ (dB)")
    axes[1][0].set_ylabel(r"$|\Delta S_{ij}|$")
    axes[1][0].set_ylim(0, 1.25 * max(args.tol, delta.max()))
    axes[1][0].annotate(f"limit {args.tol:g}", (args.f_center / 1e9, args.tol), xytext=(0, 3),
                        textcoords="offset points", ha="center", va="bottom", fontsize=8)
    fig.supxlabel(r"$f$ (GHz)", fontsize=10)
    fig.suptitle(title)
    fig.tight_layout()

    handles = [plt.Line2D([], [], color=colors[i], linewidth=1.3, label=f"port {i + 1}") for i in range(n)]
    handles += [plt.Line2D([], [], color="0.25", linewidth=1.3, label="Palace"),
                plt.Line2D([], [], color="0.25", linewidth=1.3, linestyle=(0, (4, 2)), label="mom25d")]
    fig.legend(handles=handles, loc="upper center", ncol=min(len(handles), 3 * n), fontsize=9, frameon=False,
               bbox_to_anchor=(0.5, 0.0))
    os.makedirs(os.path.dirname(os.path.abspath(args.png)), exist_ok=True)
    fig.savefig(args.png, dpi=150, bbox_inches="tight")


def main():
    args = parse_args()
    for path in (args.palace, args.mom):
        if not os.path.isfile(path):
            sys.exit(f"ERROR: {path} not found, solve this structure with Palace (and copy-sparam) and with mom25d first")
    palace, mom = skrf.Network(args.palace), skrf.Network(args.mom)
    if palace.s.shape != mom.s.shape or not np.allclose(palace.f, mom.f, rtol=1e-6):
        sys.exit(f"ERROR: {args.palace} and {args.mom} differ in their ports or frequencies")
    if not np.allclose(palace.z0, mom.z0):
        sys.exit(f"ERROR: {args.palace} and {args.mom} differ in their reference impedance")

    freqs, delta = palace.f, np.abs(mom.s - palace.s)
    ratio = freqs / args.f_center
    band = (ratio > BAND[0] - 1e-6) & (ratio < BAND[1] + 1e-6)
    edges = [edge * args.f_center / 1e9 for edge in BAND]
    if ratio[0] > BAND[0] or ratio[-1] < BAND[1]:
        sys.exit(f"ERROR: {args.palace} does not cover {edges[0]:g} to {edges[1]:g} GHz, do SPARAM and FREQ belong together?")
    in_band, where = worst(delta, freqs, band)
    overall, where_overall = worst(delta, freqs, np.ones(len(freqs), bool))

    name = palace.name
    center = np.argmin(np.abs(freqs - args.f_center))
    print(f"{name}: |S| at {freqs[center] / 1e9:g} GHz in dB, and the largest |dS| of the band")
    print(f"  {'':6}{'Palace':>9}{'mom25d':>9}{'|dS|':>9}")
    for i in range(palace.nports):
        for j in range(i + 1):
            print(f"  S{i + 1}{j + 1:<4}{db(palace.s[center, i, j]):9.2f}{db(mom.s[center, i, j]):9.2f}"
                  f"{delta[band, i, j].max():9.3f}")
    print(f"  {edges[0]:g} to {edges[1]:g} GHz: max |dS| {in_band:.3f} ({where}), limit {args.tol:g}")
    print(f"  {freqs[0] / 1e9:g} to {freqs[-1] / 1e9:g} GHz: max |dS| {overall:.3f} ({where_overall})")

    plot(args, freqs, palace.s, mom.s, delta,
         rf"{name}: Palace and mom25d, $|\Delta S| \leq$ {in_band:.3f} from {edges[0]:g} to {edges[1]:g} GHz")
    print("Wrote", args.png)
    if not in_band <= args.tol:
        sys.exit(f"ERROR: {name}: the two solvers differ by {in_band:.3f}, more than the limit of {args.tol:g}. Either "
                 f"one of the files is older than the layout, or one of the solvers changed.")


if __name__ == "__main__":
    main()
