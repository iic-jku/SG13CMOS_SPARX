# SPARX Known Issues

## KLayout Regular DRC

`klayout-drc-regular` is not clean due to antenna check violations. IHP has waived these DRC errors during the March 2026 tapeout. `make klayout-drc` (`macro` level) is clean. The 33 violations on `sparx160_top` are:

| Rule(s) | Count | Root cause |
| --- | :---: | --- |
| `Ant.e_Metal5`, `Ant.e_TopMetal1`, `Ant.e_TopMetal2` | 24 | Large RF/supply metal (incl. the M5 ground plane on `vss`) connects to the gates of the power-detector dummy devices `MMdummy1` and `MMdummy2`, which tie directly to `vss`/`vdd` (the gates of `MM1`–`MM4` sit on `bias2` and `bb_int`), so the cumulative-metal-to-gate-area ratio exceeds 20000. |
| `Ant.f_TopVia2` | 8 | Same nets as above. Cumulative TopVia2-to-gate-area ratio exceeds 500. |
| `Ant.h` | 1 | The `schottky` PCell contains a built-in antenna diode placed in NWell, which the rule forbids (`dantenna in NWell not allowed`). Device-cell quirk, not a SPARX layout defect. |

## gdscheck DRC

`make gdscheck-drc` (`macro` level, suite `core`) is clean with gdscheck 0.2.2, the version in IIC-OSIC-TOOLS from `2026.11` on. `make gdscheck-drc-regular` (suite `main`) reports 8 `Ant.e`, 8 `Ant.f` and 8 `Ant.h` on `sparx160_top`, the rules of the table above. gdscheck 0.2.0 also reported `nSDB.e` on the contact of the `schottky` PCell ([gdscheck issue 53](https://github.com/aesc-silicon/gdscheck/issues/53)).

## Magic DRC

`make magic-drc` is clean with the Magic deck of the IHP Open-PDK from iic-jku `dev` `a869c003` (2026-12-07) on, in IIC-OSIC-TOOLS from `2026.12` on. Older decks report `MIM.i` for `Via4` within 0.81 µm of a MIM capacitor, 38 items on `sparx160_top` and 9 on `sparx_powdet_sbd`, and `magic-verify` and `make all` stop there. The layout rules dropped `MIM.i` in Rev. 0.2, and the KLayout deck has no such check. [iic-jku/IHP-Open-PDK#87](https://github.com/iic-jku/IHP-Open-PDK/pull/87) removes it (merged as `a869c003`), upstream it is still open as [IHP-Open-PDK issue 1342](https://github.com/IHP-GmbH/IHP-Open-PDK/issues/1342) and [pull request 1416](https://github.com/IHP-GmbH/IHP-Open-PDK/pull/1416). Magic before 8.3.704 also reported `MIM.e` on plain MIM capacitors, 976 items on `sparx160_top` and 244 on `sparx_powdet_sbd`. IIC-OSIC-TOOLS `2026.11` already ships Magic 8.3.706. KLayout reports no `MIM.e`, also at `regular` level.

## ngspice KLU

With `.options klu`, ngspice-47 does not run the post-layout transient of the power detector (`VARIANT=m1_pex`). Gmin and source stepping fail, only the transient fallback finds the operating point, and the transient aborts at 0.109 ps with `Timestep too small ... trouble with node "vss#branch"`. The default Sparse solver finds the operating point directly and completes the run, so both ngspice detector benches run without `klu`. The raw Magic netlist fails the same way once its Schottky geometry is corrected and converges with the drawn outline geometry, so the correct diode triggers it, not the rewrite in `scripts/powdet_variant.py`. To reproduce, add `klu` to the `.options` line of `sparx_powdet_sbd_tb_ngspice` and run `make sim-xschem TB=sparx_powdet_sbd_tb_ngspice VARIANT=m1_pex` (IIC-OSIC-TOOLS nightly of 2026-11-20, IHP Open PDK `c420dc6`). Not yet reported to ngspice.
