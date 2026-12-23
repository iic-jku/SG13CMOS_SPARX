# SPARX Known Issues

## KLayout Regular DRC

`klayout-drc-regular` is not clean due to antenna check violations. IHP has waived these DRC errors during the March 2026 tapeout. `make klayout-drc` (`macro` level) is clean. The 33 violations on `sparx160_top` are:

| Rule(s) | Count | Root cause |
| --- | :---: | --- |
| `Ant.e_Metal5`, `Ant.e_TopMetal1`, `Ant.e_TopMetal2` | 24 | Large RF/supply metal (incl. the M5 ground plane on `vss`) connects to the gates of the power-detector dummy devices `MMdummy1` and `MMdummy2`, which tie directly to `vss`/`vdd` (the gates of `MM1`–`MM4` sit on `bias2` and `bb_int`), so the cumulative-metal-to-gate-area ratio exceeds 20000. |
| `Ant.f_TopVia2` | 8 | Same nets as above. Cumulative TopVia2-to-gate-area ratio exceeds 500. |
| `Ant.h` | 1 | The `schottky` PCell contains a built-in antenna diode placed in NWell, which the rule forbids (`dantenna in NWell not allowed`). Device-cell quirk, not a SPARX layout defect. |

## gdscheck DRC

`make gdscheck-drc` (`macro` level, suite `core`) is clean. `make gdscheck-drc-regular` (suite `main`) reports 8 `Ant.e`, 8 `Ant.f` and 8 `Ant.h` on `sparx160_top`, the rules of the table above.

## kpex Schematic Comparison

`make klayout-pex` hands kpex the schematic netlist (`sak-pex.sh --schematic`). On `sparx_powdet_sbd`, kpex 0.15.0 of IIC-OSIC-TOOLS `2026.12` warns `Schematic net and device names retained from layout: topology or known device parameters do not match` and writes layout device names such as `X$1`, as the committed netlist of kpex 0.10.0 does. Its extraction puts the 24 NMOS bulks on the substrate net `sub!` and the 24 PMOS bulks on an n-well net of their own, where the schematic ties them to `vss` and `vdd`. Whether this is what fails the comparison is not checked. The KLayout LVS of the PDK matches the same layout, and the port check of the kpex netlist passes. Not yet reported to kpex.

## ngspice KLU

With `.options klu`, ngspice-47 does not run the post-layout transient of the power detector (`VARIANT=m1_pex`). Gmin and source stepping fail, only the transient fallback finds the operating point, and the transient aborts at 0.109 ps with `Timestep too small ... trouble with node "vss#branch"`. The default Sparse solver finds the operating point directly and completes the run, so both ngspice detector benches run without `klu`. The raw Magic netlist fails the same way once its Schottky geometry is corrected and converges with the drawn outline geometry, so the correct diode triggers it, not the rewrite in `scripts/powdet_variant.py`. To reproduce, add `klu` to the `.options` line of `sparx_powdet_sbd_tb_ngspice` and run `make sim-xschem TB=sparx_powdet_sbd_tb_ngspice VARIANT=m1_pex` (IIC-OSIC-TOOLS nightly of 2026-11-20, IHP Open PDK `c420dc6`). Not yet reported to ngspice.
