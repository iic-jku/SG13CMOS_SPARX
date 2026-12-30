# Repository conventions

Guidance for coding agents and contributors working in this repo (SPARX, a programmatically generated six-port receiver chip in IHP SG13G2).

## Reference template

The repo root follows the structure and tooling of the template https://github.com/iic-jku/ihp-sg13g2-ams-chip-template, extended with a GDSFactory layout generator and AWS Palace EM simulation. The template tutorial (https://iic-jku.github.io/ihp-sg13g2-ams-chip-template/index.html) explains the folder layout and the Makefile.
When adding a flow or a folder, mirror the template layout and its `Makefile` conventions.

## Environment

- Run every flow inside the IIC-OSIC-TOOLS container (https://github.com/iic-jku/IIC-OSIC-TOOLS), tag `2027.01` or later (`README.md`). CI uses `hpretl/iic-osic-tools:latest`.
- The PDK is `ihp-sg13g2`. `.designinit` exports `PDK` and the related variables, and `sak-pdk ihp-sg13g2` switches a running shell.
- The `Makefile` checks `$PDK` when it is parsed: every target except `help` and `clean` aborts if it is not `ihp-sg13g2`. Fix the PDK instead of passing `REQUIRED_PDK=`. A new target that does not read the PDK goes into `PDK_FREE_GOALS`, every other target inherits the guard.
- `make build-pdk` clones the GDSFactory PDK add-on (`IHP-GDSFactory-Addon`) into `IHP/` and installs it into `.venv/` (both git-ignored). `build-layout` and the EM targets run in that `.venv`, so run `build-pdk` (or `build-top`) once first.

## Repository layout

| Path | Contents |
| --- | --- |
| `Makefile`, `README.md` | The single flow for the whole chip. `README.md` documents every target. |
| `scripts/` | `six_port_gen.py` (GDSFactory generator of the full layout), `powdet_variant.py`, `prune_pex_symbol.py`, `check_pex_ports.py`, `img2lay.py`, logo `assets/` |
| `layout/` | Generated GDS: `sparx<FREQ>_top.gds` for 60 to 300 GHz and the power detector `sparx_powdet_sbd.gds` |
| `schematic/xschem/` | Power detector and six-port schematics and symbols, symbols of the lumped-element (LE) models |
| `testbenches/xschem/` | ngspice and VACASK testbenches, `plot_simulations/` scripts with their `data/` and `figures/` |
| `netlist/` | `schematic`, `layout`, `pex` (power detector), `spice` and `spectre` (LE models from snp2le) |
| `verification/drc/`, `verification/lvs/`, `verification/reports/` | DRC and LVS run folders, the build manifest of `build-top` |
| `verification/em/` | `layout/` (EM structures from `build-layout`), `comparison/` (Palace against mom25d, the figures and the notes), `metal_model/` (surface versus volume metal, the check and its scripts), `palace_model/` (Palace runs), `s-parameter/` (Touchstone files), `scripts/` (Palace and mom25d drivers, comparison), `stackups/` (stackup notes) |
| `render/`, `release/v.<version>/`, `doc/` | Renders, published releases, Quarto documentation site |
| `sscs-ose-code-a-chip/` | ISSCC'27 Code-a-Chip notebook with its own copies of GDS and assets, not driven by the `Makefile` |
| `measurements/` | Lab measurement notes |

## Makefiles

- The root `Makefile` drives every flow, and `README.md` documents each target. Read it before changing a flow.
- It sets `.DEFAULT_GOAL := help`, and `make help` lists every target from its `## ` comment. Give every new target a `## ` comment on the rule line and a `.PHONY:` line, and no comment above the rule line: what a target does and why goes into `README.md`. A recipe line that looks wrong without its reason (a commented-out line, a `-` that ignores an exit status) carries one short comment right above it. Section headers and a one-line description above a variable stay.
- Overridable variables use `?=` with a `# Override with: make <target> VAR=<value>` comment above them and are set on the command line, for example `FREQ=<GHz>`, `CELL=<cell>`, `TB=<testbench>`, `VARIANT=<m16|m1_pex|m1_kpex>`, `NP=<procs>`.
- There is no RTL and no cocotb testbench in this repo.
- Each folder with schematics has its own `xschemrc`, and the targets pass it with `--rcfile`. See "Xschem Configuration" in `README.md`.
- `doc/fig/targets_overview/targets_overview.drawio` draws the call tree of `make all` ("Makefile Structure" in `README.md`, `@fig-targets` in the documentation). After a change to `all`, `build-top`, the verify targets, `sparx-core` or `sim-all`, update the drawio and re-export the PNG, SVG and PDF together. The PDF render of the documentation uses the PDF next to the SVG, so a stale PDF ships even when the SVG is current.

## Build, simulate, verify

Run from the repo root. These are the narrow targets for checking a change. `make all` runs the Palace EM solves of the three blocks. `make sparx-core` (seven-port EM) is long enough that `all` runs it only with `WITH_CORE=1` (default `0`).

```sh
make help                                        # targets of the Makefile
make build-top                                   # build-pdk, build-layout at 160 GHz, manifest, render-gds
make build-layout FREQ=77 NO_FILL=1              # layout at another frequency, no metal fill
make klayout-verify CELL=sparx_powdet_sbd        # KLayout DRC, LVS, PEX
make magic-verify CELL=sparx_powdet_sbd          # Magic DRC, Netgen LVS, Magic PEX
make klayout-drc                                 # top cell at DRC_LEVEL=macro
make gdscheck-drc                                # top cell at DRC_LEVEL=macro, suite core
make sim-wpd-em                                  # Palace EM of the WPD (sim-blc-em, sim-bpf-em likewise)
make copy-sparam SPARAM=sparx160_wpd             # Palace output to verification/em/s-parameter/
make sim-wpd-mom                                 # mom25d EM of the WPD (sim-blc-mom, sim-bpf-mom likewise), seconds
make compare-em SPARAM=sparx160_wpd              # mom25d against Palace, fails above EM_TOL
make em-verify                                   # the four mom25d solves, core included, and their comparison
make snp2le SNP=verification/em/s-parameter/sparx160_wpd.s3p ORDER=10 LE_FORMAT=spice LE_OUT=netlist/spice/sparx_wpd_le.spice
make sim-xschem TB=sparx_wpd_le_tb_acsp_vacask   # one testbench, simulator from the name suffix
make regression                                  # tool/flow smoke test, reuses the committed WPD EM result
```

## CI

- `.github/workflows/license-check.yml` runs `reuse lint` on pushes and pull requests to `main`.
- `.github/workflows/regression.yml` runs `make regression-full` (the regression plus the KLayout LVS of the top cell, the WPD Palace solve and `em-verify`) at the repo root inside `hpretl/iic-osic-tools:latest`, on every push to `main` and on manual dispatch. It is a tool/flow smoke test, not sign-off. "Regression" in `README.md` lists what it covers.
- `.github/workflows/quarto-publish.yml` renders `doc/` and publishes it to `gh-pages` on every push to `main`.

## Design conventions

- `scripts/six_port_gen.py` holds every structure parameter (filter, divider shape `wpd_shape`, substrate permittivity). Change it there, rerun `build-layout`, then rerun the EM target. The EM targets solve the structures `build-layout` wrote to `verification/em/layout/`, so layout and EM stay consistent. The `sparx_core_le_tb_acsp_*` and `sparx_top_le_tb_*` benches read the committed full-core fit, which only `make sparx-core` or `make all WITH_CORE=1` regenerates.
- Top-level LVS: the detector, RF and LO feeds carry a TopMetal2 `lvsres` (the add-on cell `ihp.cells.straight_lvsres`, called in `six_port_gen.py`), which splits the metal net of the couplers and the divider. The detector feeds are replaced after the six-port core is copied for EM, so the EM structures keep plain lines. A change to these feeds keeps both, and `sparx_top_lvs.sch` states the resistor sizes. The two `vdd` pads are separate nets, labelled `vdd1` and `vdd2`.
- EM file names encode only the frequency (`sparx<FREQ>_blc`, `_wpd`, `_bpf`, `_core`). `BLC_EM_NAME` and the other `*_EM_NAME` variables in the `Makefile` must stay in sync with the `write_em_gds()` calls in `six_port_gen.py`.
- The EM port settings `SIGNAL_CROSS_SECTION`, `GROUND_CROSS_SECTION` and `Z0` are passed to `palace_sim.py`, not read from the layout. They must match `signal_cross_section`, `ground_cross_section` and `Z0` in `six_port_gen.py`.
- The Palace process stackup comes from the PDK (`$PDK_ROOT/$PDK/libs.tech/palace/XML_stackup/legacy/`, or `workflow/` in PDKs that pin a gds2palace from before 2026-09-26) and is not vendored here. The drivers look in both folders. `verification/em/stackups/README.md` describes the options.
- The EM drivers use gds2palace's surface metal model (no `filled_metals`, no `External` on the `Conductivity` boundaries). `verification/em/metal_model/README.md` records why and what it costs in accuracy. Read it before changing either setting.
- mom25d is a cross-check of Palace, never the source of a fit. `mom25d_sim.py` and the Palace drivers must read the same GDS layers, port markers, stackup and sweep, so a change to one goes into the other. `verification/em/comparison/README.md` records the mesh settings and what `EM_TOL` catches. Read it before changing either.
- snp2le fits the raw EM results (`sparx<FREQ>_<block>.sNp`, not `*_deembedded.sNp`), the full core in `sparx-core` with `LE_NOISE=thermal` (the core's thermal noise). The fit orders in use are in the `all` and `sparx-core` targets (BPF 17, WPD 10, BLC 8, core 24), chosen by a sweep of every order cap (#34). All four models are strictly passive at every frequency: snp2le 0.2.2 makes the BPF and WPD fits passive with its convex refit, which runs by default up to 100 states (ports times order), and the BLC fit at order 8 needs no enforcement.
- Testbench names end in `_ngspice` or `_vacask`, which selects the netlist format and the simulator in `sim-xschem`. VACASK runs with `-sp`, so `sim-xschem` calls the postprocess scripts itself by name pattern: a new kind of `_vacask` testbench needs its line there, as does an `_ngspice` testbench with a check script (`sparx_powdet_sbd_tb_acsp_ngspice`).
- Power-detector variants (`VARIANT=m16`, `VARIANT=m1_pex`, and `VARIANT=m1_kpex` for ngspice only) are rewritten from the emitted VACASK or ngspice netlist by `scripts/powdet_variant.py` and run in `testbenches/xschem/simulations/<VARIANT>/`.
- ngspice runs headless with `-b`, so `plot` commands in a `.control` block do nothing. Testbenches export their results to `testbenches/xschem/plot_simulations/data/`, and `make sim-view-xschem SCRIPT=<script>` plots them.
- Keep `spectre_format` on every symbol. Without it the Spectre netlister drops the instances from VACASK netlists without a warning.
- `<cell>_pex.sym` is regenerated from `<cell>.sym` before every extraction. Edit `<cell>.sym`, never the generated copy.

## Traps

- Most build outputs are committed (GDS, netlists, Palace results, Touchstone files, reports, renders). Targets overwrite them, and `make clean` deletes them, `layout/` included. Check `git status` after a run, commit only what the change needs, and `git restore` the rest.
- After `make clean`, `make regression` fails at `copy-sparam` until the WPD Palace result is restored or regenerated with `make sim-wpd-em`. The seven-port core result only comes back with `make sparx-core`.
- `em-verify` compares with the Palace files in `verification/em/s-parameter/`. After a change of the layout it fails until the Palace solves are redone, the core with `make sparx-core`. The BPF can also fail without a fault of either side: other mesh settings of mom25d move it by up to 0.08, the size of `EM_TOL`, and an update of mom25d may do the same. A rerun changes the last digits of the committed `*_mom.sNp` files, by up to 0.0005 in S with another number of threads.
- `make snp2le` without `LE_OUT=` writes to `netlist/spice/sparx_bpf_le.spice`, whatever `SNP` is. Pass `LE_OUT=<path>`, or `LE_OUT=` (empty) for a name derived from the input.
- A refit on another host rewrites the block netlists and their bench tables without a change of the model: between two hosts the BPF element values differed from their fifth digit on but S only by 1.6e-8, the WPD moved by 1e-9 in S and the BLC below the 9 digits of the bench tables. The convex refit of the BPF also follows the thread count of its solver, the CPU count of the host, by up to 1e-7 in S from 1 to 32 threads. `make regression` refits the WPD, so on another host it rewrites the WPD netlists and possibly the last digits of the WPD bench tables.
- `make release` defaults to `VERSION=2.0.0` and overwrites the committed `release/v.2.0.0/`. Never run it without an explicit new `VERSION`.
- `make klayout-drc-regular` reports antenna violations that IHP waived for the tapeout (`KNOWN_ISSUES.md`).
- The KLayout LVS of the top cell takes 6 to 30 minutes (depending on the load of the host) and 5 GB, so `regression` runs only the Magic LVS of the top cell, and `regression-full` both.
- KLayout is the sign-off DRC, and gdscheck and Magic pass too, so `magic-verify` and `make all` run the Magic DRC. Fix a report of any of them upstream, not with make's `-` prefix in a flow. Keep `--flatten` patterns for Magic away from the top cell: `sak-drc.py` refuses one that matches it, because Magic would check an empty cell. `DRC_JOBS=<n>` caps the KLayout processes and sets the gdscheck threads.
- `palace -np $(NP)` uses `NP=4` by default. Open MPI counts physical cores and aborts with "not enough slots" on smaller hosts: lower `NP` or set `OMPI_MCA_hwloc_base_use_hwthreads_as_cpus=1` as `regression.yml` does.
- An ngspice RF port (`portnum`) keeps its `z0` in series in every analysis, `op`, `ac` and `tran` included. It is the source resistance of the bench, and a resistor in front of it moves the `sp` reference plane and doubles the source impedance.
- `klayout-pex` runs the 2.5D engine of `kpex` through `sak-pex.py --engine kpex`. The image ships the engine from `2026.11` on (with kpex 0.10.0). A full-RC extraction of the small `sparx_powdet_sbd` takes about 2 min where Magic takes seconds, so use `magic-pex` for a quick netlist.

## License headers

The repo is licensed under the Solderpad Hardware License v2.1 (`LICENSE`), SPDX expression `Apache-2.0 WITH SHL-2.1`, and `reuse lint` must pass.

- Source files (Python, Makefiles, workflows) start with an SPDX header in `#` comments, below the shebang if there is one:

  ```
  # SPDX-FileCopyrightText: 2026 The SPARX Team
  # SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
  # Description: <one line>
  ```

- Team headers use `2026` or `2025-2026` as the year. The `Description:` line is what newer files carry (for example `scripts/check_pex_ports.py`). Do not paste the long Apache-2.0 boilerplate.
- Code derived from third-party sources keeps the original notice next to ours (`scripts/img2lay.py`).
- Files without a header (Markdown, notebooks, schematics, layouts, netlists, data, figures) are covered by path annotations in `REUSE.toml`. A new file without a header in a path no annotation covers fails `reuse lint`, so extend `REUSE.toml` in the same change.

## Writing style

These rules apply to documentation, code comments, commit messages, and pull request descriptions in this repo.

- No em-dashes, no double-hyphen dashes, and no semicolons in prose. Code is exempt. Use commas, colons, periods, or parentheses, and split long sentences instead.
- Plain, factual tone: numbers, paths, and verdicts over adjectives, no filler.
- Never hard-wrap prose at a fixed column. Put each sentence or paragraph on one line and let the editor wrap it. When editing, never reflow neighboring lines.
- Keep comments short and accurate: say what is non-obvious and why, never restate what the code already shows.
- Commits and pull requests carry no AI attribution: no `Co-Authored-By` trailers and no "generated with" lines for any coding agent.
