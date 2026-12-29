# Xschem Testbenches

This folder holds every circuit-level testbench of SPARX, for both simulators the flow uses, together with the post-processing scripts that turn the raw simulator output into the numbers and figures used in the documentation.

There are 26 testbenches in four groups:

| group | what is simulated | count |
|---|---|---|
| [Passive models, S-parameters](#1-passive-models-s-parameters) | the snp2le lumped-element fits of the EM results, resimulated | 10 |
| [Passive models, transient](#2-passive-models-transient) | the same fits, in the time domain | 3 |
| [SBD power detector](#3-sbd-power-detector) | the active block, from square-law verification to noise figure | 8 |
| [Receiver and top level](#4-receiver-and-top-level) | the six-port core driving the four detectors, and the receiver noise figure | 5 |

Everything below is reproducible with the `make` targets given in each section. All results quoted here come from those targets, at the typical corner and 27 degrees Celsius unless stated otherwise.

## Running a testbench

The flow runs inside the [IIC-OSIC-TOOLS](https://github.com/iic-jku/IIC-OSIC-TOOLS) container. Source the repository environment first, then call the generic target:

```bash
source .designinit                                   # sets PDK=ihp-sg13g2 and the tool paths
make sim-xschem TB=<testbench name without .sch>     # netlist, simulate, post-process
make sim-all                                         # every testbench, in the order below
```

`sim-xschem` netlists the schematic, runs the simulator, and then calls the matching post-processing script, so a single command takes you from schematic to figure. The Makefile refuses to run with any PDK other than `ihp-sg13g2`, because the container default (`ihp-sg13cmos5l`) is a different metal stack and silently produces wrong extractions.

**Netlists without Xschem.** `netlists/` holds the VACASK netlists of the five benches the Code-a-Chip notebook runs, `sparx_powdet_sbd_tb_pss_vacask`, `sparx_powdet_sbd_tb_nf_vacask`, `sparx_powdet_sbd_tb_tn_vacask`, `sparx_top_le_tb_rx_vacask` and `sparx_top_le_tb_nf_vacask`, each with its `.save` file, for environments without Xschem such as Google Colab. They are what the netlisting step of `sim-xschem` writes to `simulations/`, and their relative includes and post-processing paths assume they run there: copy them to `simulations/` and run `vacask -qp -sp <testbench>.spectre` in that folder, then the matching script from `plot_simulations/`. The post-layout receiver is not stored, it is produced the way `sim-xschem` does it, by `scripts/powdet_variant.py --variant m1_pex` into `simulations/m1_pex/`. After a change to one of these schematics, export the netlist again with `make sim-xschem TB=<testbench>` and copy it from `simulations/`.

The notebook runs them on VACASK `fb8cc20`, which it downloads as an image layer of the IIC-OSIC-TOOLS `2026.10` image, so all five are plain exports of their schematics. The submitted notebook reads its own copies from the branch `CaC-ISSCC2027`, which keep the default `gmin`, so its noise figures are about 1 dB lower than the ones here. On an older binary the NF plot script still post-processes the NF deck and skips the shooting cross-check when the `pac` and `pnoise` rawfiles are missing.

Five ordering constraints matter:

- The detector PSS testbench must run before the NF testbench, because the NF script reads the fitted responsivity out of `plot_simulations/data/sparx_powdet_sbd_beta<variant>.json` to convert noise into NEP and MDS.
- The two VACASK transient-noise testbenches of the detector must run after the NF testbench, because their scripts check the ladder against the `hbnoise` rawfiles of the NF run, turn it into a noise figure with the NF bench's conversion, and take the `pnoise` result for their comparison figures from the NF bench's JSON. The ngspice one follows them, its script reads the JSON files of both.
- The receiver noise-figure testbench runs after the detector NF testbench and the receiver testbench of the same variant, because its script checks the result against the two (it skips that check without their JSON files), and the receiver transient-noise testbench runs after the receiver NF testbench for the reasons of the detector one.
- The ngspice input-match testbench runs after the PSS testbench of the same variant, because its script checks the input impedance against the PSS bench's JSON (it skips that check without the file).
- The passive fits must exist in `netlist/spice/` and `netlist/spectre/` before any testbench that instantiates them. They are produced by `make snp2le` from the raw Touchstone files, the EM results without de-embedding, see the repository README. The full-core fit also carries the core's own thermal noise: `make snp2le SNP=verification/em/s-parameter/sparx160_core.s7p ORDER=24 LE_FORMAT=spectre LE_OUT=netlist/spectre/sparx_core_le.inc LE_NOISE=thermal`.

**The detector PSS and NF benches and the receiver NF bench need VACASK `1b48553` (2026-09-29) or later, which the 2026.10 image ships as `fb8cc20`.** The NF benches run `pac` and `pnoise`, which reached VACASK `main` on 2026-09-25 and 2026-09-28. The PSS bench relies on `pss` treating a circuit as driven unless `oscillator=1` is given, which came with `pac`: older builds need `driven=1` and solve for the period of an oscillator without it. The 2026.09 image ships `89e888d` (2026-09-21), which has `hbnoise` but neither `pac` nor `pnoise`, and the 2026.08 image ships `a9d8860`, which has none of the three. On such a binary the PSS bench aborts its nine shooting analyses ("PSS transient failed") and the NF bench reports `Analysis type 'pac' not found` for each `pac` and `pnoise` and runs the rest, while VACASK still exits 0. Check the binary first: `strings $(which vacask) | grep -c "PNOISE periodic"` prints 0 on a build without `pnoise`. The other VACASK benches use no analysis newer than the 2026.09 image.

**`sparx_powdet_sbd_tb_tn_ngspice` needs ngspice 48 or later**, the first version with device noise in the transient. The other ngspice benches run on ngspice-47 as well.

The noise results were produced with VACASK `74d7d6d` of the 2026.12 image and with ngspice `pre-master-48` at `d27bf31`. The other results in this folder were produced with `main` at `1b48553`, built inside the running 2026.09 container the way IIC-OSIC-TOOLS builds its release binary (`_build/images/vacask/scripts/install.sh`: Boost 1.88 static with `BOOST_PROCESS_V2_DISABLE_PIDFD_OPEN`, `-march=x86-64-v2`, OpenVAF from `/foss/tools/openvaf/bin`). Four development packages the runtime container lacks have to be installed first: `libopenblas-dev`, `libsuitesparse-dev`, `libtomlplusplus-dev` and `libfftw3-dev`, the last one new with `pac` and `pnoise`. The build takes about 8 minutes on 14 cores and the result replaces `/foss/tools/vacask`, so it is lost when the container is recreated.

The NF bench as it stood before `pac` and `pnoise` were added gives the same `noise`, `hbac` and `hbnoise` results on `1b48553`, on the 2026.09 binary `89e888d` and on the earlier `e7b5e41` build to 1e-12 relative. The upstream `hbnoise` fixes in between, among them the linearisation at the converged HB solution instead of a stale buffer (`28a0895`), therefore changed nothing on these benches.

Every build since 2026-09-07 carries a newer SPICE BJT model than `a9d8860`, and the difference is visible in these results, see [the model note](#model-note-the-bjt-area-scaling-changed-between-vacask-builds) under the noise figure bench.

Outputs land in three places. The raw simulator output goes to `simulations/` (git-ignored), the machine-readable results to `plot_simulations/data/` as CSV and JSON, and the overview figures to `plot_simulations/figures/` as PNG.

## VACASK analyses, and why each one is used

[VACASK](https://codeberg.org/arpadbuermen/VACASK) is the reason the active parts of SPARX can be characterized at all in an open-source flow. ngspice has no large-signal periodic analysis, so for a detector pumped by a strong local oscillator it only offers the transient, with the noise of the devices from version 48 on.

These are the analyses this folder uses. Which analyses a given build has is worth checking against the binary rather than the documentation or the source tree, because the checked-out `designs/VACASK` tree is not necessarily the installed build. Two ways to check: run a one-line probe deck, where an unregistered analysis reports `Analysis type 'x' not found.` and a registered one with a bad parameter reports `Parameter 'y' not found.`, or read the registry strings out of the binary with `strings $(which vacask) | grep "Analysis type:"`.

| analysis | what it computes | where it is used here |
|---|---|---|
| `op`, `dc` | operating point and DC sweep | bias check in every bench |
| `ac` | small-signal AC around the DC operating point | not used directly |
| `acsp` | S-parameters from an AC analysis with port definitions | all 10 passive-model benches |
| `noise` | small-signal noise around the **DC** operating point | detector NF and NEP, receiver NF |
| `tran` | transient, with optional noise sources (`noisefmax`, `noisescale`) | receiver transient, transient-noise benches |
| `hb` | harmonic balance, the large-signal periodic solution in the frequency domain, single tone or multi-tone | detector transfer curve, receiver LO and RF levels, and the steady state under `hbac` and `hbnoise` |
| `pss` | periodic steady state by shooting, the same solution in the time domain | independent check of the HB transfer curve, and the steady state under `pac` and `pnoise` |
| `hbac` | small-signal transfer around the HB solution, sideband to sideband | detector conversion gain and video response, receiver IF response and conversion |
| `hbnoise` | small-signal noise around the HB solution, every source modulated by the pumped operating point and folded from all spurs to the output | detector and receiver noise figure, with the LO on |
| `pac` | small-signal transfer around the shooting PSS solution, sideband to sideband | check of the detector and receiver `hbac` conversion |
| `pnoise` | small-signal noise around the shooting PSS solution, modulated and folded like `hbnoise` | check of the detector and receiver `hbnoise` noise figure, over the IF and against the LO drive |

The theory behind these analyses is the subject of the appendix [RF Circuit Simulation](https://iic-jku.github.io/radio-frequency-integrated-circuits/rfic.html#sec-simulation) of the JKU course Radio-Frequency Integrated Circuits: what each analysis assumes and computes, how they compare, and [which one to choose](https://iic-jku.github.io/radio-frequency-integrated-circuits/rfic.html#sec-simulation-selection) for mixers, oscillators, switched-capacitor circuits and power detectors. It uses the SPARX detector as its worked example.

### Why two ways to compute the same steady state

`hb` and `pss` both produce the periodic steady state, and they are complementary rather than redundant. Harmonic balance solves for the Fourier coefficients directly, which suits mildly nonlinear, high-Q and multi-tone problems. Shooting solves for the initial condition that reproduces itself after one period, which suits stiff, sharply switching circuits. Running both on the same detector and getting the same transfer curve is the strongest evidence available that the curve is real, because the two algorithms share no code path. They agree within 0.6 percent here. The NF bench extends the pairing to the small-signal analyses on top, `pac` against `hbac` and `pnoise` against `hbnoise`.

### What `hbac` is, and how it relates to PAC

Once a periodic steady state exists, linearizing around it gives a linear periodically time-varying system, and a small signal applied at one sideband appears at others. That analysis exists in two flavours, named after the engine that produced the large-signal solution underneath:

| large-signal engine | small-signal | noise | transfer function | S-parameters |
|---|---|---|---|---|
| shooting (`pss`) | `pac` | `pnoise` | `pxf` | `psp` |
| harmonic balance (`hb`) | `hbac` | `hbnoise` | `hbxf` | `hbsp` |

So `hbac` is literally harmonic-balance AC, and it is the same class of analysis as `pac`, only built on the HB solution instead of the shooting solution. VACASK's own registry string calls it "HBAC (quasi)periodic small-signal", where "quasi" acknowledges that an HB state can carry two incommensurate tones, which a strictly periodic shooting solution cannot represent.

**VACASK `main` has had `hbac` and `hbnoise` since 2026-09-17, and the shooting-based `pac` and `pnoise` since 2026-09-25 and 2026-09-28.** Until 2026-09-17 no periodic noise analysis existed in any build, and the detector noise figure rested on the `noise` analysis at the dc operating point, with the caveat that the LO-induced bias shift and the folding from the LO harmonics were missing. `hbnoise` removes that caveat. The noise figure bench keeps the small-signal noise at the dc operating point next to the pumped result, and the difference is not second order: the LO raises the output noise of the fabricated detector by a factor 1.5 to 1.8 at the operating point, see [the noise figure testbench](#33-noise-figure-nep-and-minimum-detectable-power).

Before the analysis was trusted on this circuit it was checked five ways, all in `testbenches/xschem/simulations/_hbnoise_chk/` (not tracked), on top of the two regression tests VACASK ships for it (`test/test_hbnoise1.sim` and `test_hbnoise2.sim`, which passed on the `hbnoise` build of 2026-09-18):

- On a resistor with a modulated white noise source in an LTI network, `hbnoise` reproduces the closed form, the time average of the modulated PSD through the filter, to 1e-6 at `nharm=15` and 1e-5 at `nharm=5`. A modulated flicker source reproduces the folded closed form to 1e-5 for every drive amplitude, harmonic count and sampling factor tried. One trap on the way: the resistor's flicker is modulated by its own current, which is the source current after the RC filter, so a closed form written with the source current is off by the filter's response at the pump frequency.
- With the LO amplitude set to zero, `hbnoise` around the zero-drive HB solution reproduces the `noise` analysis of the detector, `onoise`, `gain` and every contributor to 1e-9. On `fc997ca` itself the `r3_cmc` resistor sub-contributions differed, because `hbnoise` folded every flicker source as exactly 1/f while those carry a frequency exponent below 1. They are five orders of magnitude below the total here, and the exponent is honoured since the `update-hbnoise` fix.
- The source resistor's thermal noise is stationary, so its `hbnoise` contribution must equal 4kTRs times the sum of |H_k|^2 over all 19 spurs, with H_k the `hbac` transfer from spur k to the IF. It does, to five digits at every IF, and the implied temperature is the simulator default of 300.15 K.
- The `gain` that `hbnoise` reports for a tone at its input spur equals the `hbac` conversion to 1e-5 dB over the IF sweep and 0.005 dB over the LO sweep.
- A transient-noise ladder with the LO on, at noise amplitudes small enough to stay linear, reproduces the `hbnoise` output noise within 11 percent in amplitude at every IF from 0.5 GHz to 3 GHz, where the small-signal `noise` analysis at the dc operating point sits 26 to 47 percent low. The transient and the periodic analysis share no code path. This is the [transient-noise testbench](#34-transient-noise-the-independent-check-of-hbnoise).

A sixth check runs in the NF bench itself since 2026-10-05: `pnoise` around a shooting PSS of the same LO, a large-signal solution that shares no code with harmonic balance, reproduces the `hbnoise` output noise within 0.2 dB at every IF from 1 kHz to 5 GHz for all three detector versions, and `pac` the `hbac` conversion within 0.03 dB. The residual is the harmonic truncation of `hbnoise`, see [the shooting cross-check](#the-shooting-cross-check-pac-and-pnoise). The same check showed that the LO sweep needs more harmonics than the fixed-LO analyses, see [the harmonic count](#nine-harmonics-are-not-enough-above-compression).

Two properties of the analysis to know before writing a bench: a `sweep` applies to the one analysis that follows it, so a swept `hbac` and a swept `hbnoise` need two sweeps, and an offset frequency that lands exactly on a harmonic of the pump puts one spur at zero frequency, where flicker noise is undefined. On `fc997ca` that point returned `nan`, since the `update-hbnoise` fix the spur is left out with a warning. Both are documented upstream now.

Five fixes from this work, one commit each and all verified on this detector, were merged upstream on 2026-09-18 and are in every build since, `89e888d` and `1b48553` included: the `nan` at pump harmonics (`3ee1db5`), the flicker exponent (`811f098`), the sweep documentation (`3759843`), a skip instead of a failure for the four `absdelay` tests when the Verilog-A compiler emits OSDI 0.4 (`19fe50e`), and a note on the BJT base-collector area scaling that differs from released ngspice (`e8f0de7`). The container's OpenVAF-Reloaded emits OSDI 0.4, and VACASK reads delay descriptors only from 0.5, so a delay compiled there is silently zero.

## ngspice, and why both simulators

Every passive model is simulated in both ngspice and VACASK. `snp2le` emits two netlist dialects from the same fit, a SPICE one and a Spectre-style one, and running both is how that conversion is validated. The two agree within 0.001 dB across the band. That validates the two dialects and nothing more, since both describe the same fitted network.

ngspice is also used for the top-level transients, as an independent integrator against the VACASK transient of the same circuit, and for the transient noise of the detector, as an independent noise implementation, see [3.8](#38-transient-noise-in-ngspice).

---

## 1. Passive models, S-parameters

**What they are.** The EM results from AWS Palace are fitted to lumped-element models by `snp2le`, and these benches resimulate those models so the fit can be compared against the Touchstone data it came from.

| testbench | DUT | ports |
|---|---|---|
| `sparx_bpf_le_tb_acsp_ngspice`<br>`sparx_bpf_le_tb_acsp_vacask` | hairpin bandpass filter fit, order 17 | 2 |
| `sparx_wpd_le_tb_acsp_ngspice`<br>`sparx_wpd_le_tb_acsp_vacask` | Wilkinson divider fit, order 10 | 3 |
| `sparx_blc_le_tb_acsp_ngspice`<br>`sparx_blc_le_tb_acsp_vacask` | branch-line coupler fit, order 8 | 4 |
| `sparx_core_le_tb_acsp_ngspice`<br>`sparx_core_le_tb_acsp_vacask` | **single fit of the whole core**, order 24 | 7 |
| `sparx_core_tb_acsp_ngspice`<br>`sparx_core_tb_acsp_vacask` | **composition** of BPF, WPD and three BLCs | 7 |

**Read the last two rows carefully.** `sparx_core_le_tb_*` is the single 7-port fit of the full-core EM solve. `sparx_core_tb_*` is the core built by wiring the individual block fits together. The `le` suffix marks the single fit, not the lumped-element composition, which is the opposite of what the name suggests on first reading.

**Post-processing.** `plot_simulations/plot_n_port_tb_acsp_ngspice.py` and `plot_n_port_tb_acsp_vacask.py`. One script serves every port count. The VACASK script discovers the port count by probing the `s(i,j)` vector names, the ngspice script reads the column header of the `wrdata` table.

**Settings.** ngspice runs `sp lin 1001 f_min f_max`, VACASK runs `analysis sp1 acsp ports=["V1", "R1", ...]` over the same band. The band comes from `sim_range.inc` and `sim_range.spice`, currently 80 GHz to 240 GHz.

```bash
make sim-xschem TB=sparx_core_le_tb_acsp_vacask
```

![Full-core fit, resimulated](plot_simulations/figures/sparx_core_le_tb_acsp_vacask.png)

**Findings.**

- The order-24 full-core fit reproduces the EM Touchstone at 160 GHz within 0.45 dB and 9.9 degrees across all 49 S-parameters. Both extremes fall on one output-to-output coupling at -35 dB. Every other parameter is within 0.36 dB and 5 degrees, and every one above -20 dB within 2.7 degrees.
- The composed core reproduces the LO-path imbalances of the full-core solve within 0.4 dB and 5.1 degrees, but overestimates the RF-path amplitude imbalance by up to 2.5 dB, because it contains neither the coupling between adjacent couplers nor the interconnects between the blocks.
- ngspice and VACASK agree within 0.001 dB on both models.

**Limits.**

- `sim_range.{inc,spice}` claims to be auto-generated but `make snp2le` does not regenerate it. If the fit band is changed, both files must be edited by hand, otherwise the benches sweep outside the band the fit ever saw, where a vector fit extrapolates confidently and wrongly.
- Where the full-core EM is at -55 dB and below, as in the BPF stopband, a dB comparison of the core models says little: the full-core fit misses the EM there by up to 3.4 dB and the composed core by up to 34 dB, while the linear error stays below 0.003. Compare in the passband, or compare linear. The BPF fit itself follows its EM within 0.07 dB down to -79 dB.
- The fitted resistors are emitted noiseless on purpose, since their noise would follow the fit and not the structure, so the BPF, WPD and BLC models carry no noise and must not be used for a noise budget of the passives. The full-core fit carries the core's thermal noise instead, from a generator snp2le adds with `--thermal-noise`, and it adds 0.0001 dB to the receiver noise figure, see [the receiver noise figure](#42-receiver-noise-figure-from-four-noise-estimates).

## 2. Passive models, transient

**What they are.** Time-domain sanity checks that the fitted models are stable and causal, and a cross-check of the two netlist dialects outside the frequency domain.

| testbench | DUT | analysis |
|---|---|---|
| `sparx_blc_le_tb_tran_ngspice` | branch-line coupler fit | `tran 100f 40p` |
| `sparx_wpd_le_tb_tran_ngspice` | Wilkinson divider fit | `tran 100f 20p` |
| `sparx_core_le_tb_tran_ngspice` | full-core fit, ideal sources | `tran 100p 4n 0 20f` |

**Post-processing.** `plot_simulations/plot_n_port_tb_tran_ngspice.py`.

**Limits.** The trailing `20f` on the core bench is a maximum timestep, and it is not optional. Without it the Gear integrator takes steps of about 0.3 ps on a 160 GHz carrier, damps it, and the result is quietly wrong rather than obviously wrong. This is the same trap as in the top-level transients below.

## 3. SBD power detector

The active block. A forward-biased Schottky barrier diode feeds a transimpedance amplifier, with a replica branch for differential readout. Eight testbenches cover it, from the verification that existed at tapeout to the full receiver-front-end characterization added later.

[SBD-PD-RESULTS.md](SBD-PD-RESULTS.md) traces every number of Section IV of the NorCAS 2026 paper to these testbenches and their data files, and derives the equations behind them.

### 3.1 Two-tone verification, as at tapeout

| | |
|---|---|
| **Testbench** | `sparx_powdet_sbd_tb_hb_vacask` |
| **Post-processing** | `plot_sparx_powdet_sbd_tb_hb_V-W_vacask.py`, `plot_sparx_powdet_sbd_tb_hb_dBV-dBV_vacask.py` |
| **Analyses** | two-tone `hb` at 159 GHz and 161 GHz, `truncate="diamond"`, LO amplitude stepped over 30 mV, 100 mV and 300 mV, RF amplitude swept 10 uV to 30 mV |

This is what was available when the chip was taped out in March 2026, and it confirms square-law detection, the IF output proportional to the product of the RF and LO amplitudes, over the intended input range. It says nothing about responsivity in absolute terms, input impedance, compression, or noise.

**Limits.** A cold two-tone solve does not converge on this circuit. The LO amplitude is ramped for that reason, and the spectrum size dominates the cost: `nharm=[5,2]` runs in seconds where `[9,5]` takes about 30 s per point, and the two differ by 0.4 dB in the IF amplitude, so a small spectrum is a cross-check and not a measurement. The bench runs `[9,5]` and takes about 30 minutes for its three LO steps.

```bash
make sim-xschem TB=sparx_powdet_sbd_tb_hb_vacask
```

### 3.2 Transfer curve and input impedance

| | |
|---|---|
| **Testbench** | `sparx_powdet_sbd_tb_pss_vacask` |
| **Post-processing** | `plot_sparx_powdet_sbd_tb_pss_vacask.py` |
| **Analyses** | single-tone `hb` at 161 GHz, `nharm=15`, amplitude swept 100 uV to 1.4 V at 8 points per decade, which is -76 dBm to +6.9 dBm available into 50 Ohm, followed by nine shooting `pss` runs from 100 uV to 1.0 V, one every 10 dB from -76 dBm to +4 dBm |
| **Outputs** | `data/sparx_powdet_sbd_beta<variant>.json`, `data/sparx_powdet_sbd_pss<variant>.csv`, `data/sparx_powdet_sbd_pss_check<variant>.csv`, `figures/sparx_powdet_sbd_pss_sweep<variant>.png` |

![Detector transfer curve](plot_simulations/figures/sparx_powdet_sbd_pss_sweep.png)

The detected output voltage is the differential output of the detector against its replica, measured from its zero-drive value. The zero-drive value is a *fitted* parameter of the square-law line rather than a measured point, because the lowest sweep point carries its own detected term and the `op` analysis, which runs before the tight HB tolerances are set, sits 0.5 uV away from it. At the HB tolerances the `op` result lands within 0.1 nV of the fitted value. Fitting both the offset and the slope on the square-law region avoids subtracting either bias twice.

**Findings**, fabricated design:

| quantity | value |
|---|---|
| responsivity | 41 V/W, flat from -71 dBm to -8 dBm |
| 1 dB compression | -2.7 dBm |
| input impedance at 161 GHz | 51 - j10 Ohm, flat up to compression |
| coupling efficiency | 0.25 percent of the available power reaches the junction |
| shooting PSS against HB | within 0.05 percent from -66 dBm to -16 dBm, 0.57 percent at +4 dBm, 1.2 percent at -76 dBm |

The coupling efficiency is the headline result of the block. The 52 Ohm termination that gives the flat, drive-independent match is also what burns the power: it shunts all but about 2 percent of the input into the diode branch, and the cell's 1.36 kOhm series resistance and its junction capacitance take most of that at 161 GHz.

**Limits.**

- The HB block runs at `reltol=1e-8 abstol=1e-16 vntol=1e-9`. The detected term is about 1 nV at the bottom of the sweep, riding on a 7 mV offset, and at default tolerances the fitted responsivity comes out 25 percent low at -40 dBm.
- The PSS block relaxes back to `reltol=1e-3`, because the shooting stabilization transient aborts at tighter settings: at `reltol=1e-5` (1e-4 for 16 cells), and at 1 mV and below already with `abstol=1e-15`, or `abstol=1e-13` with `vntol=1e-7`. The default tolerances are still enough. On the fabricated design the shooting at zero drive lands 0.03 nV from the fitted HB offset, PSS and HB agree within 0.05 percent down to 10 nV of detected voltage (-66 dBm), and `tstab` from 20 to 200 periods moves that by less than 1e-3. At -76 dBm, where the detected voltage is 1 nV, they differ by 1.2 percent, both 2 to 4 percent above the square-law line. The post-layout netlist gives the same numbers. For 16 cells the shooting sits 1 nV off the HB offset, which limits the agreement to 0.5 percent at -56 dBm and 1 percent at -66 dBm. The plot script leaves points below 100 nV out of the stated maximum deviation. It relies on two defaults of VACASK `1b48553`: `pss` takes the circuit as driven unless `oscillator=1`, and `maxacfreq` is 0. Older builds need `driven=1`, without which the solver looks for an oscillator that is not there.
- The nine PSS points are nine separate analyses rather than a sweep, because a failing rung of a sweep takes the whole rawfile with it.

### 3.3 Noise figure, NEP and minimum detectable power

| | |
|---|---|
| **Testbench** | `sparx_powdet_sbd_tb_nf_vacask` |
| **Post-processing** | `plot_sparx_powdet_sbd_tb_nf_vacask.py` |
| **Analyses** | small-signal `noise` from 1 kHz to 5 GHz with the LO off, `hbac` for the upper and the lower sideband over the same range, `hbnoise` over the same range with the LO on, once with the gain referred to each sideband, and `hbac` plus `hbnoise` at a fixed 2 GHz IF while the LO amplitude is swept from 1 mV to 1.4 V. The same set again from the shooting PSS of the LO as the check: `pac` for both sidebands and `pnoise` over the IF range, and `pnoise` over the same LO sweep |
| **Outputs** | `data/sparx_powdet_sbd_nf<variant>.{json,csv}`, `data/sparx_powdet_sbd_nf_lo<variant>.csv`, `figures/sparx_powdet_sbd_nf<variant>.png` |

![Detector noise figure and NEP](plot_simulations/figures/sparx_powdet_sbd_nf.png)

In the LO-offset mode the detector is a mixer, so a noise figure is well defined. The conversion gain of each sideband to the IF comes from `hbac`, the output noise with the LO on from `hbnoise`, and the double-sideband noise figure follows, both sidebands carrying signal in a six-port. The script computes it a second time with the small-signal `noise` result at the dc operating point in the numerator, which is what the bench reported before `hbnoise` existed, so the correction is visible in every output: `nf_dsb_db` is the `hbnoise` result and `nf_dsb_quiescent_db` the old estimate. A third time it uses `pnoise` and `pac`, the shooting check, which lands in the `shooting_check` block of the JSON and in the columns appended to the CSVs (`g_usb_pac`, `g_lsb_pac`, `asd_pnoise_v`, `nf_dsb_pnoise_db`, and `g_usb_pnoise`, `s_out_pnoise`, `nf_dsb_pnoise_db` in the LO CSV). Without `pac` and `pnoise` rawfiles from the same run the block is `null` and the columns are left out. NEP and MDS are detector figures without an LO and stay built on the small-signal noise at the dc operating point.

**Findings**, at a 2 GHz IF and -6.5 dBm of LO:

| quantity | m = 1, fabricated | m = 1, post-layout | m = 16 |
|---|---|---|---|
| NF (double sideband), `hbnoise` | 43.3 dB | 43.7 dB | 27.3 dB |
| NF (double sideband), `pnoise` with `pac`, the check | 43.3 dB | 43.7 dB | 27.4 dB |
| NF (double sideband), small-signal noise at the dc operating point | 40.0 dB | 40.8 dB | 24.0 dB |
| NF without the PCell PNP flicker, `hbnoise` | 35.2 dB | 36.0 dB | 26.5 dB |
| output noise with the LO on over LO off, at 2 GHz | 2.12 | 1.98 | 2.10 |
| NEP at 1 MHz | 8.7 nW per root Hz | 9.5 | 0.77 |
| NEP at 1 GHz | 227 pW per root Hz | 248 | 14.0 |
| minimum detectable power, 1 MHz to 5 GHz | -16.6 dBm | -16.2 dBm | -27.0 dBm |
| video bandwidth, -3 dB interpolated between grid points | 1.24 GHz | 1.08 GHz | 1.60 GHz |
| best NF against LO drive at 2 GHz, `hbnoise` | 43.3 dB at -6.3 dBm | 43.7 dB at -6.3 dBm | 27.1 dB at -3.0 dBm |
| NF at +6.9 dBm of LO, 2 GHz, `hbnoise` | 46.5 dB | 47.0 dB | 28.9 dB |

Three results worth carrying forward. About 98 percent of the pumped output noise power between 1 MHz and 5 GHz (97 percent of the small-signal noise at the dc operating point) is flicker noise of the parasitic vertical PNP that the PDK model of the Schottky diode contains, so nothing that was sized in this design sets the noise floor. Because that noise is 1/f across the whole video band, detecting at DC as a conventional six-port does is expensive: moving the outputs to a 1 GHz IF improves the NEP 38-fold. And the LO does not leave the noise alone: at the operating point it raises the output noise of the fabricated detector by a factor 1.9 at low IF and 2.4 near 1 GHz, which is 2.9 to 3.8 dB of noise figure the small-signal noise at the dc operating point missed. For the 16-cell variant the LO leaves the noise at low IF within 5 percent of its value at the dc operating point and doubles it at 2 GHz.

**The noise figure against LO drive has its minimum at the operating point, and for 16 cells 3 dB above it.** With the small-signal noise at the dc operating point the curve keeps falling past compression, to 37.5 dB at +6.9 dBm for the fabricated detector, because the conversion keeps rising once the LO switches the junction. The pumped noise rises faster, 8.0 times the value at the dc operating point at +6.9 dBm, so the noise figure climbs from its minimum of 43.3 dB at -6.3 dBm to 46.5 dB at +6.9 dBm. The post-layout detector follows, 43.7 dB at -6.3 dBm rising to 47.0 dB, and the 16-cell variant has its minimum of 27.1 dB at -3.0 dBm and reaches 28.9 dB. The LO drive is not a lever for the noise figure beyond the square-law region. Until 2026-10-05 this paragraph reported a curve that kept improving to 39.6 dB at +6.9 dBm, an artefact of too few harmonics, see the next section.

#### The simulator's gmin has to be far below its default

The noise benches run at `gmin=1e-15`. At VACASK's default of 1e-12 the pumped noise comes out too low, because of the base current of the PNP. It is 20 pA at the dc operating point, but the LO swings the junction voltage by 150 mV and takes it down to 10 fA in every period. The junction between cathode and substrate is reverse-biased, and its `gmin` current of 0.5 pA is then larger and has the opposite sign, so the base current of the model reverses for a third of the LO period. `sp_bjt` gives the flicker noise the sign of that current, so `hbnoise`, `pnoise` and the transient noise all subtract this share. The sign is right for a current that really reverses ([Coram et al.](https://doi.org/10.1109/TCAD.2020.2966444)), but here only `gmin` reverses it, a numerical aid and not a current of the device. With the `gmin` current left out of the noise, in a rebuilt `sp_bjt` that keeps the sign, `hbnoise` at 1e-12 and 1e-15 agrees within 0.0001 dB. Output noise of `hbnoise` at 15 harmonics (LO on) and of `noise` (LO off) against the result at `gmin=1e-18`:

| `gmin` | m = 1, fabricated, 1 MHz | 2 GHz | m = 1, post-layout, 1 MHz | 2 GHz | m = 16, 1 MHz | 2 GHz |
|---|---|---|---|---|---|---|
| 1e-12, LO on | -1.04 dB | -0.95 dB | -1.16 dB | -1.05 dB | -5.92 dB | -0.51 dB |
| 1e-13, LO on | -0.38 dB | -0.35 dB | -0.44 dB | -0.41 dB | -1.79 dB | -0.26 dB |
| 1e-14, LO on | -0.02 dB | -0.02 dB | -0.02 dB | -0.02 dB | -0.57 dB | -0.09 dB |
| 1e-15, LO on | -0.002 dB | -0.002 dB | -0.001 dB | -0.001 dB | -0.02 dB | -0.004 dB |
| 1e-12, LO off | -0.06 dB | -0.04 dB | -0.06 dB | -0.03 dB | -0.61 dB | -0.19 dB |

The conversion does not depend on `gmin`, so the noise figure moves by the same amounts. At nine harmonics, as in the IF sweep, the default reads another 0.15 dB lower on the fabricated detector. Until 2026-12-28 the benches ran at the default. The noise figures of the NorCAS 2026 paper, 42.3 dB as fabricated, 42.7 dB post-layout and 26.8 dB for 16 cells, are from those runs and are 0.94 dB, 1.04 dB and 0.35 dB too low. The agreement of `hbnoise` and `pnoise` could not show it, since both evaluate the same model equations. ngspice, whose BJT takes the magnitude of the base current, did, see [3.8](#38-transient-noise-in-ngspice). The large-signal and S-parameter benches keep the default, no result of theirs contains noise.

#### Nine harmonics are not enough above compression

Until 2026-10-05 the LO sweeps ran at the nine harmonics of the fixed-LO analyses, and above P(1 dB) that is not converged. On the fabricated detector nine harmonics put the noise figure at +6.9 dBm at 40.1 dB, the best value of the whole curve, where the converged value is 46.6 dB. `pnoise` exposed it, and harmonic balance itself confirms the shooting result once it gets more harmonics. Noise figure at 2 GHz of the fabricated detector, cold solves at each LO level:

| LO | NF, `pnoise` | `hbnoise` − `pnoise`, 9 harmonics | 12 | 15 | 19 | 25 |
|---|---|---|---|---|---|---|
| -6.5 dBm | 43.28 dB | +0.00 dB | -0.00 dB | -0.00 dB | -0.00 dB | -0.00 dB |
| -2.0 dBm | 44.08 dB | -0.11 dB | -0.01 dB | +0.01 dB | -0.01 dB | -0.00 dB |
| +0.9 dBm | 45.03 dB | -0.84 dB | +0.02 dB | -0.00 dB | -0.00 dB | -0.00 dB |
| +4.0 dBm | 45.95 dB | -6.46 dB | +0.08 dB | +0.02 dB | +0.04 dB | +0.04 dB |
| +6.9 dBm | 46.63 dB | -6.52 dB | +0.09 dB | -0.05 dB | +0.00 dB | +0.02 dB |

The error sits in the large-signal solution, not in the small-signal analyses. At 1.0 V and 1.4 V of LO the nine-harmonic HB puts the DC of the diode bias node 4 mV and 9 mV above the period average of the shooting PSS, where 25 and 40 harmonics land within 0.7 mV of it, and its `hbac` conversion at 2 GHz is 8.4 dB and 6.8 dB too high against `pac` and against `hbac` at 25 harmonics. The post-layout and 16-cell variants were hit less, up to 0.9 dB in conversion and 0.6 dB in noise figure at +6.9 dBm. At -6.5 dBm nine harmonics land within 0.004 dB of `pnoise` in noise on the fabricated detector and within 0.13 dB on 16 cells, and within 0.03 dB of `pac` in conversion, which is why the fixed-LO analyses stay at nine harmonics and nothing derived from them changed. The receiver bench sweeps its LO to +15 dBm at the pad, about -3 dBm at the detectors, where 9 and 25 harmonics agree within 0.1 dB in all four IF outputs, so it stays at nine.

#### The shooting cross-check, `pac` and `pnoise`

The bench repeats the fixed-LO analyses and the noise LO sweep around the periodic steady state of the LO found by shooting (`pss`), a large-signal solution that shares no code with harmonic balance. `pac` gives the conversion of each sideband, `pnoise` the pumped output noise and, through its `gain`, the conversion once more. The script reads them only if their rawfiles come from the same run, overlays them as open circles on every panel of the figure above, and reports the differences. The transient-noise bench draws `pnoise` into [its comparison figure](#the-four-noise-estimates-in-one-figure) as well.

| | m = 1, fabricated | m = 1, post-layout | m = 16 |
|---|---|---|---|
| `pac` − `hbac`, conversion, both sidebands, 1 kHz to 5 GHz | +0.005 to +0.007 dB | -0.010 to -0.007 dB | +0.011 to +0.029 dB |
| `pnoise` − `hbnoise`, output noise, 1 kHz to 5 GHz | +0.001 to +0.004 dB | -0.005 to -0.001 dB | +0.02 to +0.12 dB |
| NF_DSB at 1.99 GHz, `pnoise` and `hbnoise` | 43.30 and 43.30 dB | 43.73 and 43.73 dB | 27.36 and 27.26 dB |
| `pnoise` − HB, NF against LO drive, -56 dBm to +6.9 dBm | -0.00 to +0.08 dB | -0.07 to +0.01 dB | -0.06 to +0.01 dB |
| `pnoise` `gain` against `pac` | 1.5e-12 dB | 4e-12 dB | 1.2e-11 dB |

What remains is the harmonic truncation of `hbnoise`, not a disagreement. `pnoise` moves by 2e-4 dB on the fabricated detector and 0.004 dB on 16 cells between `truncharm` 9 and 40. On 16 cells `hbnoise` at 15, 25 and 40 harmonics lands within 0.03 dB of `pnoise`. The PNP flicker of the signal diode, 84 percent of the output noise of the fabricated detector at 2 GHz, agrees within 0.1 percent between the two analyses, the thermal sources within 0.01 percent. At the default `gmin` the flicker differed by 2.3 percent and `hbnoise` scattered by up to 0.17 dB over the harmonic count: the sign reversal is a step in the modulation of the source, and a harmonic series resolves a step slowly.

Like the transient, `pnoise` shares the device models with `hbnoise` and the convention that a noise source is modulated by the square root of its instantaneous PSD, so the agreement proves the numerics of `hbnoise` and of the folding, not the noise model: both carried the `gmin` error above, and neither says that the PNP flicker model describes the part.

**Limits.**

- The `hbac` conversion is cross-checked against the closed form for a square-law detector and agrees within 0.16 dB for all three versions, the `gain` that `hbnoise` reports agrees with `hbac` to 0.005 dB, and `pac` agrees with `hbac` within 0.03 dB, so the conversion side of the noise figure is on firm ground.
- The dominant noise source is a model extrapolation. The PNP flicker model is evaluated at about 20 pA of base current, and down to 10 fA over the LO period, far below any plausible characterization current, so the script also reports every figure with those contributors removed. Silicon decides which is right.
- The LO sweeps run at 15 harmonics and the analyses at the fixed -6.5 dBm at 9, see [the harmonic count](#nine-harmonics-are-not-enough-above-compression). At -6.5 dBm the two counts agree within 0.01 dB in the noise figure of the fabricated detector and 0.15 dB on 16 cells.
- The LO sweep runs `hbac` and `hbnoise` in two separate sweeps, because a VACASK sweep body holds one analysis. A swept HB solution continues from the previous amplitude, and at 1.4 V it sits 0.7 percent away in pumped noise from a cold solve at the same amplitude.
- `pac` and `pnoise` linearise at one stored PSS (`store` and `psssolve=0`), so the four fixed-LO analyses cost one shooting solve. The `pnoise` LO sweep solves a PSS at each of its 20 points, about 2 s each on the schematic and 15 to 30 s on the extracted netlist (two runs). The bench takes about 1 minute for the fabricated design, 1.5 minutes for 16 cells and 8 to 13 minutes post-layout, of which the HB analyses are 11 s, 15 s and 1.5 minutes and the rest is shooting.
- `pss_minpts` above its default of 1000 steps per period makes the stabilisation transient abort on this circuit ("Timestep too small"), and nothing needs it: `truncharm=9` asks for 20 points per period.
- An `include` of the operating-point `.save` file breaks `hbac` and `hbnoise` binding and only those. It is not included in this bench for that reason.

#### Model note: the BJT area scaling changed between VACASK builds

Every quantity in the table that the PCell PNP dominates is larger than the same quantity computed with the 2026.08 container binary, by a factor 1.95 in noise power: NEP at 1 MHz was 6.2 nW per root Hz, the NF from the small-signal noise at the dc operating point at 2 GHz was 38.2 dB, the MDS from 1 MHz was -18.0 dBm. The quantities without the PNP are unchanged to 1e-5, and so are HB, `hbac`, the responsivity and the compression point.

The cause is the SPICE Gummel-Poon model `sp_bjt`, updated in VACASK on 2026-09-07 (`devices/spice/bjt.va`, commit `2428fa3`, "ngspice pre-master-48"). When the model card gives no separate `ibc`, the base-collector saturation current is now `is` times the area factor once, `BJTBCtSatCur = BJTtSatCur / area` followed by the multiplication with `areab`, which defaults to `area`. The August version and ngspice up to version 47 derive it from the already area-scaled `BJTtSatCur` and multiply by `areab` again, which is `area` squared. The PNP inside `schottky_nbl1` has `area` = 0.3 for one cell, so its reverse-active current was 0.3 times too small before, and it is 3.5 times larger now: flicker scales as `kf * Ib^0.53`, which is the factor 1.95. A `noise` analysis of the whole detector with ngspice-47 reproduces the old binary to four digits from 1 kHz to 1 GHz and sits 1.95 times below the new one, so the numbers of the March 2026 tapeout report and of the paper draft are the ngspice-47 reading, and the numbers here are the single-area-scaling reading. ngspice 48 scales once as well: its `noise` agrees with VACASK within 2e-4 from 1 kHz to 1 GHz. The single scaling is the physically consistent one, and it is what the card means if it was fitted with a simulator that scales once. Which reading the fabricated part follows is the same open question as the PNP flicker model itself.

### 3.4 Transient noise, the independent check of hbnoise

| | |
|---|---|
| **Testbench** | `sparx_powdet_sbd_tb_tn_vacask` |
| **Post-processing** | `plot_sparx_powdet_sbd_tb_tn_vacask.py` |
| **Analyses** | three transient runs with the LO on at -6.5 dBm, 100 ns at 0.15 ps maximum step, `noisefmax=20G`, differing only in `noisescale` (0.01, 0.0316, 0.1) |
| **Outputs** | `data/sparx_powdet_sbd_tn<variant>.{json,csv}`, `data/sparx_powdet_sbd_nf_compare<variant>.csv`, `figures/sparx_powdet_sbd_tn<variant>.png`, `figures/sparx_powdet_sbd_nf_compare<variant>.png` |

![Transient noise](plot_simulations/figures/sparx_powdet_sbd_tn.png)

Transient noise and `hbnoise` share no code path, so a transient with the LO on is the one check of the periodic noise analyses that does not rest on a linearization at all. The deterministic check on a second large-signal engine is `pnoise` in the NF bench, see [the shooting cross-check](#the-shooting-cross-check-pac-and-pnoise). The script takes the output PSD of each run by Welch's method at 100 MHz resolution, splits it as a term linear in `noisescale` squared plus a remainder, solves the two from the extreme rungs, and compares the linear term against the `hbnoise` and the small-signal `noise` result at the dc operating point of the NF bench. With the same `hbac` conversion in the denominator it then states the noise figure from all four noise estimates, `pnoise` taken from the NF bench when that run had it:

| IF | transient, linear term | `hbnoise` | small-signal noise at the dc operating point | `pnoise` |
|---|---|---|---|---|
| 0.5 GHz | 47.6 dB | 48.8 dB | 45.0 dB | 48.8 dB |
| 1 GHz | 46.6 dB | 45.9 dB | 42.1 dB | 45.9 dB |
| 2 GHz | 43.3 dB | 43.3 dB | 40.0 dB | 43.3 dB |
| 3 GHz | 41.6 dB | 42.0 dB | 39.3 dB | 42.0 dB |

The transient lies between -1.2 dB and +0.7 dB of `hbnoise` and 2.3 to 4.5 dB above the small-signal noise at the dc operating point, and the three rungs collapse onto one curve within 2 percent when normalised by `noisescale`, so the ladder is in its linear regime. The bench costs about 4 minutes and is part of `sim-all`.

**Band mean against band mean.** The transient value at an IF is the mean over plus and minus 20 percent around it, because a single 100 MHz bin scatters too much. The spectrum falls and the lowest bands hold only two and four bins, so this mean differs from the value at the center: for `hbnoise` over the same bins it lies 0.48, 0.43, 0.76 and 0.57 dB above it at the four IFs. The scripts therefore scale the mean back to the center with the shape of `hbnoise`. Until 2026-12-28 they did not, and most of the 0.6 to 1.1 dB by which the transient was reported to lie above `hbnoise`, in the NorCAS 2026 paper as well, was this effect.

A change of the VACASK build or of the deck gives the same seed another noise realisation. The values above then move within the seed scatter below.

#### The four noise estimates in one figure

![Noise figure of the fabricated detector from hbnoise, pnoise, transient noise and the small-signal noise at the dc operating point](plot_simulations/figures/sparx_powdet_sbd_nf_compare.png)

The figure is the fabricated detector at -6.5 dBm of LO. All curves share the `hbac` conversion of the NF bench in the denominator, so what differs between them is only the output-noise estimate: `hbnoise` with the LO on, the small-signal `noise` analysis at the dc operating point with the LO off, `pnoise` around the shooting PSS of the same LO as open circles, and the linear term of the transient ladder with the LO on, drawn bin by bin at the 100 MHz Welch resolution from 200 MHz up and as band means at the four reported IFs. Below 200 MHz only the small-signal analyses exist, a 100 ns record cannot resolve less. The `pnoise` circles sit on `hbnoise` over the whole IF range, which is what places the scatter on the transient side. The script takes `pnoise` from the NF bench's JSON and draws the figure with three curves when that run had none, as on a VACASK before `1b48553`.

**Small-signal noise at the dc operating point against `hbnoise`: 2.9 dB at low IF, 3.8 dB at 1 GHz, 1.9 dB at 5 GHz.** This is the difference between linearising the noise sources at the DC bias and at the pumped operating point, and it is plausible in size, sign and shape:

- At -6.5 dBm the signal diode rectifies about 10 uA on top of its 30 uA bias (the detected output moves from -7.0 mV to -16.4 mV across the 920 Ohm transimpedance), so every noise source that scales with current is evaluated at the wrong current in the analysis at the dc operating point.
- The parasitic PNP of the signal diode carries 92 percent of the pumped output noise at 1 GHz. Its flicker noise follows `kf Ib^0.53`, and its base current follows the junction voltage exponentially, so the LO modulates the flicker noise with `Ib(t)^0.265`. The IF sees the average of this modulation, and the noise power grows by the square of the mean of `Ib(t)^0.265` over `Ib0^0.53`. In the HB solution the junction swings by 150 mV at 159 GHz around a mean that is 15 mV below its value at the dc operating point, which gives a factor of 2.8. The simulated contribution grows by 2.5 to 2.7.
- The shot noise of the Schottky junction doubles, the average current is up and the white source folds from the sidebands, but it is 1 percent of the total. The thermal sources of the transimpedance amplifier and of the series resistance move by less than 10 percent, as they should. The replica diode's PNP drops to 0.77 of its contribution at the dc operating point: it is not pumped, and its transfer to the differential output changes with the operating point of the signal branch.
- The ratio of the totals is not flat because the mix is not: at low IF the replica PNP still holds an eighth of the pumped noise and pulls the ratio down to 1.9, at 1 GHz the signal PNP dominates and the ratio is 2.4, above the video pole the flat thermal sources, which the LO barely touches, take a larger share and the ratio falls to 1.6 at 5 GHz.

Nothing in that list is new physics. The small-signal noise at the dc operating point is what every bench had to use before a periodic noise analysis existed, and it is optimistic by exactly the amount the pumped current adds, so the older 38 to 40 dB figures have to be read as lower bounds.

**Transient against `hbnoise`: the same within 0.1 dB.** Eight ladders at -6.3 dBm that differ only in `noiseseed`, each in a deck of its own, lie -0.08 dB from `hbnoise` at the same LO level in the mean output noise from 1 GHz to 5 GHz, with a standard error of 0.06 dB. A single seed scatters by 0.2 dB in this mean and by more at a single IF:

| IF | mean of eight seeds | against `hbnoise` | standard error of the mean | scatter of one seed | `hbnoise` |
|---|---|---|---|---|---|
| 0.5 GHz | 48.8 dB | -0.01 dB | 0.19 dB | 0.5 dB | 48.8 dB |
| 1 GHz | 45.9 dB | -0.02 dB | 0.18 dB | 0.5 dB | 45.9 dB |
| 2 GHz | 43.3 dB | +0.04 dB | 0.16 dB | 0.4 dB | 43.3 dB |
| 3 GHz | 41.8 dB | -0.17 dB | 0.15 dB | 0.4 dB | 42.0 dB |

The committed ladder uses seed 1. `hbnoise`, `pnoise` and the transient share the device models but not the noise algorithm, so their agreement excludes an error in the folding, not one in the models. The second simulator of [3.8](#38-transient-noise-in-ngspice) covers a part of that.

**Limits.**

- **The ladder has to stay at small noise amplitude.** At `noisescale` 1 the output noise is many times that of `hbnoise`. The excess comes from the diode model: the collector resistance of the parasitic PNP, `rc` of 420 kOhm at an area of 0.3, is 1.4 MOhm, and the model has no junction capacitance behind it. The thermal noise of this resistance, 22 mV rms over the 20 GHz of `noisefmax`, reaches the exponential base-collector junction unfiltered, which rectifies it. The excess therefore grows with `noisefmax` without converging. ngspice shows it as well, and it is gone without the noise of this resistor. In a real device a capacitance would limit that bandwidth, so the total at full amplitude is not a prediction. The script prints the order of the excess in the noise amplitude, 2 for rectified noise.
- With `ampl_lo=0` in the netlist the ladder runs unpumped and the script checks it against the small-signal `noise` analysis at the dc operating point instead, which is the configuration this bench had until 2026-09-17.
- Five settings are mandatory and each was found by bisecting an aborting run: `noisemode="sde"`, an `rsw` on every diode model card, `tran_noiselte` far above its default of 1, `tran_itl=50` (from the small `gmin` on, the default of 10 Newton iterations per step is not enough), and no `noise` analysis anywhere in the same deck.
- **The Newton tolerances are tightened to `reltol=1e-4 vntol=1e-9 abstol=1e-15`.** What the Newton iteration leaves unsolved in each step acts as noise that does not scale with `noisescale`. At the default tolerances the 0.01 rung read 5.6 dB above `hbnoise` at +0.3 dBm of LO and the 0.1 rung 0.4 dB. At the tightened ones both read within 0.3 dB, and tightening `reltol` further to 1e-5 changes nothing at the operating point.

### 3.5 Noise figure against LO drive from four noise estimates

| | |
|---|---|
| **Testbench** | `sparx_powdet_sbd_tb_tn_lo_vacask` |
| **Post-processing** | `plot_sparx_powdet_sbd_tb_tn_lo_vacask.py` |
| **Analyses** | the three-rung transient-noise ladder of the TN bench at nine LO levels of the NF bench's LO sweep grid, from -49.4 dBm every 6.6 dB to -16.3 dBm, then -6.3, +0.3 and +6.9 dBm, 27 transient runs |
| **Outputs** | `data/sparx_powdet_sbd_tn_lo<variant>.{json,csv}`, `figures/sparx_powdet_sbd_nf_lo_compare<variant>.png` |

![Noise figure against LO drive from hbnoise, pnoise, transient noise and the small-signal noise at the dc operating point](plot_simulations/figures/sparx_powdet_sbd_nf_lo_compare.png)

The bench takes the comparison of the previous section from the IF axis to the LO axis, at the 2 GHz IF of the NF bench's LO sweep. The script averages the linear term of each ladder over a band of plus and minus 20 percent around 2 GHz, scales it to 2 GHz with the shape of `hbnoise` at the same drive, which the NF bench samples at five frequencies, and turns it into a noise figure with the `hbac` conversion of the LO sweep, so all four estimates share one denominator. The band mean lies 0.70 dB above the value at 2 GHz at low drive and 0.83 dB at +6.9 dBm. `pnoise` and the small-signal noise at the dc operating point come from the NF bench's JSON.

| LO | transient, linear term | `hbnoise` | `pnoise` | small-signal noise at the dc operating point |
|---|---|---|---|---|
| -49.4 dBm | 81.9 dB | 82.0 dB | 82.0 dB | 82.1 dB |
| -42.8 dBm | 75.3 dB | 75.4 dB | 75.4 dB | 75.5 dB |
| -36.2 dBm | 68.7 dB | 68.8 dB | 68.8 dB | 68.8 dB |
| -29.5 dBm | 62.1 dB | 62.1 dB | 62.1 dB | 62.2 dB |
| -22.9 dBm | 55.5 dB | 55.5 dB | 55.5 dB | 55.5 dB |
| -16.3 dBm | 49.1 dB | 49.1 dB | 49.1 dB | 48.8 dB |
| -6.3 dBm | 43.3 dB | 43.3 dB | 43.3 dB | 40.0 dB |
| +0.3 dBm | 44.9 dB | 44.8 dB | 44.8 dB | 38.1 dB |
| +6.9 dBm | 46.8 dB | 46.5 dB | 46.6 dB | 37.5 dB |

- `pnoise` stays within 0.08 dB of `hbnoise` over the whole 20-point LO sweep on all three detector versions.
- The small-signal noise at the dc operating point leaves the other three above about -16 dBm. It is 3.3 dB optimistic at the noise-figure minimum and 9.0 dB at +6.9 dBm, where it keeps falling while `hbnoise`, `pnoise` and the transient rise.
- The transient lies -0.1 dB to +0.3 dB from `hbnoise`, inside the scatter of one seed below. It follows the rise past compression, 3.5 dB from -6.3 to +6.9 dBm against 3.3 dB, where the small-signal noise at the dc operating point falls by 2.5 dB.

**The distance of one ladder to `hbnoise` is its noise realization.** Eight seeds at five of the levels, one process per seed and level outside the flow, give for the transient against `hbnoise`:

| LO | mean of eight seeds | standard error | single seeds |
|---|---|---|---|
| -29.5 dBm | +0.08 dB | 0.12 dB | -0.54 to +0.50 dB |
| -16.3 dBm | +0.07 dB | 0.12 dB | -0.55 to +0.54 dB |
| -6.3 dBm | +0.04 dB | 0.16 dB | -0.81 to +0.80 dB |
| +0.3 dBm | +0.03 dB | 0.17 dB | -0.89 to +0.87 dB |
| +6.9 dBm | +0.18 dB | 0.18 dB | -0.80 to +1.01 dB |

The mean agrees with `hbnoise` within one standard error at every level. The offset of one seed changes by less than 0.6 dB over the LO range, while the seeds differ by up to 1.8 dB at one level. `noiseseed` does not pin the realization independently of the deck: any added analysis changes the random numbers of every level, even one appended at the end. Within one level the three rungs see the same realization, as the ladder split needs. The noise figure at one IF from a single 100 ns record is therefore good to about 1 dB. The bench keeps seed 1, the seed of the TN bench.

**Limits.**

- The levels must be points of the NF bench's LO sweep grid, and the script refuses others, because the conversion and the three other estimates are taken from that sweep. Run the NF bench first.
- About 35 minutes for the fabricated design, three transients of about 75 s per level. The bench is part of `sim-all`.
- The levels at -42.8 and -22.9 dBm were appended last, so the deck is not in power order. The script sorts the levels by power. Reordering or adding levels changes every result within the realization scatter above.

### 3.6 ngspice cross-check

| | |
|---|---|
| **Testbench** | `sparx_powdet_sbd_tb_ngspice` |
| **Analyses** | `op` and `tran 0.05p 22n 20n` |
| **Outputs** | `simulations/<variant>/result.txt` with the LO and RF amplitude at `rfin` and the IF amplitude at `out` |

The independent cross-simulator check of the detector, a two-tone transient with the LO at 300 mV and the RF at 3 mV from 50 Ohm, -6.5 dBm and -46.5 dBm available, the LO at the operating point of the VACASK NF bench. The RF port `Vin3` is that 50 Ohm source: an ngspice port keeps its `z0` in series in every analysis, `op`, `ac` and `tran` included, so the bench has no source resistor. A resistor in front of the port doubles the source impedance and halves the IF output. The amplitudes come from a Fourier projection over the 2 ns window, a whole number of LO, RF and IF periods, since `meas ... FIND` on an `fft` returns the real part of the complex bin. `VARIANT=m16` and `VARIANT=m1_pex` run it on the other versions, see [Design variants](#design-variants-and-why-no-symbol-is-swapped), and `sim-powdet-variants` runs the post-layout one.

**Findings.** As fabricated, 153.7 mV of LO and 1.54 mV of RF reach `rfin` and the 2 GHz IF at `out` is 60.6 uV. Post-layout (`m1_pex`) it is 152.1 mV and 43.4 uV, 2.90 dB less IF, where the `hbac` conversion of the NF bench gives 2.84 dB at the same LO.

Both ngspice detector benches use ngspice's default Sparse solver. With `.options klu` the extracted netlist reaches its operating point only through the transient fallback, after gmin and source stepping fail, and the transient aborts at 0.1 ps with "Timestep too small". Observed on ngspice-47: the raw Magic netlist with nothing but the Schottky geometry corrected misses the direct operating point the same way, without the rewrite's 1 TOhm ties, while the raw netlist with the outline geometry converges directly. Removing `rshunt` or the ties changes nothing, and `gmin=1e-9` lets the transient through but not the direct operating point. [`KNOWN_ISSUES.md`](../../KNOWN_ISSUES.md) has the repro.

### 3.7 Input match in ngspice

| | |
|---|---|
| **Testbench** | `sparx_powdet_sbd_tb_acsp_ngspice` |
| **Post-processing** | `check_sparx_powdet_sbd_tb_acsp_ngspice.py` |
| **Analyses** | `op` and `sp lin 101 100G 200G` |
| **Outputs** | `data/sparx_powdet_sbd_tb_acsp_ngspice<variant>.txt` with S11 in dB and degrees and the real and imaginary part of Z_in |

S11 and Z_in at `rfin`, the detector input, from port 1 of the `sp` analysis on `rfin` and a dummy port 2, since ngspice needs two ports. It runs as fabricated and with both extractions:

```bash
make sim-xschem TB=sparx_powdet_sbd_tb_acsp_ngspice
make sim-xschem TB=sparx_powdet_sbd_tb_acsp_ngspice VARIANT=m1_pex
make sim-xschem TB=sparx_powdet_sbd_tb_acsp_ngspice VARIANT=m1_kpex
```

**Findings** at 160 GHz:

| version | S11 | Z_in |
|---|---|---|
| fabricated | -20.2 dB | 50.9 - j9.8 Ohm |
| post-layout, Magic (`m1_pex`) | -10.9 dB | 40.4 - j25.0 Ohm |
| post-layout, kpex (`m1_kpex`) | -8.5 dB | 49.7 - j40.4 Ohm |

The two extractions differ mostly in the resistance of the 30-cell bias MIM array, which Magic keeps on one node. The script compares Z_in at 161 GHz with the small-signal input impedance of the [PSS bench](#32-transfer-curve-and-input-impedance) of the same variant and fails above 1 Ohm. ngspice `sp` and VACASK HB agree within 0.01 Ohm on the fabricated design, `m1_pex` and `m16`. `m1_kpex` has no VACASK run, so its check is skipped. `make regression` runs the fabricated case against the committed PSS result, so a resistor between the port and `rfin` fails it.

The Magic row is the variant: the raw Magic netlist, without the ground idealization and the Schottky override of the rewrite, gives 40.0 - j24.7 Ohm.

**Limits.** The bench is separate from the transient of 3.6 because the kpex netlist is slow there: 0.3 ns of that transient took 680 s, so its 22 ns would take about 14 hours, while this bench runs in seconds.

### 3.8 Transient noise in ngspice

| | |
|---|---|
| **Testbench** | `sparx_powdet_sbd_tb_tn_ngspice`, needs ngspice 48 or later |
| **Post-processing** | `plot_sparx_powdet_sbd_tb_tn_ngspice.py` |
| **Analyses** | five transients with device noise and the LO on at -6.5 dBm, 100 ns at 0.15 ps maximum step, `noisefmax=20g`: four at `noisescale=0.1` that differ only in `noiseseed`, and one at 0.01 |
| **Outputs** | `data/sparx_powdet_sbd_tn_ngspice<variant>.{json,csv}`, `figures/sparx_powdet_sbd_tn_ngspice<variant>.png` |

![Noise figure of the fabricated detector from ngspice transient noise](plot_simulations/figures/sparx_powdet_sbd_tn_ngspice.png)

From version 48 on ngspice simulates the noise of the devices in a transient (`noisefmax`, `noiseseed`, `noisescale` and `noiseosr` on the `tran` line). That gives the detector noise figure an estimate from a second simulator, with its own integrator, its own noise generator and its own BJT code. Only the model cards are shared with VACASK. The script averages the spectra of the four seeds and turns them into a noise figure with the conversion of the NF bench:

| IF | ngspice transient, mean of four seeds | single seeds | `hbnoise` | VACASK transient, one seed, [3.4](#34-transient-noise-the-independent-check-of-hbnoise) |
|---|---|---|---|---|
| 0.5 GHz | 48.5 dB | 48.4 to 48.6 dB | 48.8 dB | 47.6 dB |
| 1 GHz | 45.9 dB | 44.9 to 46.4 dB | 45.9 dB | 46.6 dB |
| 2 GHz | 43.2 dB | 42.8 to 43.7 dB | 43.3 dB | 43.3 dB |
| 3 GHz | 42.5 dB | 42.2 to 43.0 dB | 42.0 dB | 41.6 dB |

- **ngspice agrees with `hbnoise` within 0.5 dB at each IF and within 0.1 dB in the mean.** The mean output noise from 1 GHz to 5 GHz is 0.1 ± 0.1 dB above `hbnoise`, with the standard error of four seeds. The script stops with an error above 0.5 dB. A single IF averages only two to ten bins, so its value scatters more, and the narrow spread of the four seeds at 0.5 GHz is chance: the scatter of one seed there is 0.5 dB in VACASK.
- **The comparison is what exposed the [`gmin` error](#the-simulators-gmin-has-to-be-far-below-its-default).** ngspice takes the magnitude of the base current in the flicker noise, so the reversal takes no noise away. At the default `gmin` of 1e-12 in both simulators it lies 1.3 dB above `hbnoise`, and the script fails. About 1.0 dB of that is `hbnoise` reading low. The rest is ngspice reading 0.24 dB high, because the magnitude includes the `gmin` current, so this bench sets `gmin=1e-15` as well.
- **The other two versions agree as well.** With `VARIANT` the same mean is +0.04 ± 0.16 dB for the post-layout detector and +0.08 ± 0.06 dB for 16 cells. These results are not committed.
- **The noise is in its linear range.** The runs at `noisescale` 0.01 and 0.1 with the same seed agree within 0.01 dB after normalisation.

**Limits.**

- ngspice-47 stops with `unknown parameter on .tran`, and `make` with it.
- ngspice reads the spectral density of each source once per step of its noise grid, whose rate is `2*noiseosr*noisefmax`. A rate at the LO frequency reads 2.4 dB low and one at twice the LO 3.0 dB low. `noiseosr=32` puts it at 1280 GHz, eight times the LO.
- At `d27bf31`, the commit used here, ngspice counts the capacitor current of a junction as shot noise in a transient ([ngspice bug 939](https://sourceforge.net/p/ngspice/bugs/939/)). With the fix, `73dc4c5` in `pre-master-48`, the mean of +0.10 dB over `hbnoise` becomes +0.07 dB. The SPICE diode and BJT of VACASK count it as well ([VACASK issue 242](https://codeberg.org/arpadbuermen/VACASK/issues/242)), which adds 0.04 dB to `hbnoise` and `pnoise` at 2 GHz.
- `noisefmax` leaves out the white noise around the LO harmonics that `hbnoise` folds to the IF. The white noise of the signal diode is 3 percent of the output noise at 2 GHz, which bounds the effect.
- About 5 minutes for the fabricated design and for 16 cells, 26 minutes post-layout.

## 4. Receiver and top level

### 4.1 Receiver characterization

| | |
|---|---|
| **Testbench** | `sparx_top_le_tb_rx_vacask` |
| **Post-processing** | `plot_sparx_top_le_tb_rx_vacask.py` |
| **DUT** | the order-24 full-core fit driving four detectors, post-layout with `VARIANT=m1_pex`, with 5 pF off-chip on every output |
| **Outputs** | `data/sparx_top_le_rx<variant>.json`, three CSVs, `figures/sparx_top_le_rx<variant>.png` |

![Receiver simulation](plot_simulations/figures/sparx_top_le_rx_m1_pex.png)

Eight analyses in one bench, all at 159 GHz LO and 161 GHz RF applied through 50 Ohm at the pads:

| analysis | purpose |
|---|---|
| `op1` | bias check of four detectors at once |
| `rx_hb_rf` | RF alone, single-tone HB, gives the RF-path loss from pad to each detector |
| `rx_hb` | LO alone, single-tone HB, gives the LO-path loss and the drive each detector sees |
| `rx_hbac_if` | IF response of the four outputs from 1 MHz to 5 GHz |
| `rx_hbac_lo` | IF output at 2 GHz against LO power at the pad, the compression curve |
| `rx_hb2` | two-tone HB at the transient's levels, an independent cross-check |
| `op2` | a fresh operating point for the transient, see Limits |
| `rx_tran` | 10 ns transient, the waveform figure |

**Findings.**

- The LO path through filter, divider and coupler loses 17.3 dB to 18.6 dB, so +12 dBm at the pad places each detector at -6.6 dBm to -5.3 dBm, which is the operating point the detector was characterized at.
- The RF path through two couplers loses 5.4 dB to 9.3 dB.
- The differential I and Q outputs show an amplitude imbalance of 2.0 dB and a phase difference of 85.4 degrees in the transient (85.6 degrees from `hbac`), which the six-port calibration absorbs.
- The EM data alone predict that imbalance within 0.1 dB and 0.1 degrees. Terminating the de-embedded core on its four detector ports with the post-layout detector impedance, 40.3 - j25.0 Ohm at 161 GHz, and forming the product of the conjugated LO-path and the RF-path waves per output gives 2.1 dB and 85.3 degrees. The circuit simulation and the EM solve agree without any fitting. With 50 Ohm on every port the EM gives 2.5 dB and 84.5 degrees, so that 0.5 dB and 1.0 degree difference is the mismatch of the detectors.
- The same mismatch makes out3 (V_Q-) the largest of the four outputs, 3.0 dB to 3.8 dB above the others. With 50 Ohm on every port out4 (V_Q+) would be the largest.
- The transient reproduces the `hbac` amplitudes within 0.2 dB, and the two-tone HB within 0.5 dB.

**Limits.**

- The transient starts from an operating point of its own, `op2`, solved right before it. Started from the state the HB analyses leave, the transient with the post-layout detectors aborts with "Timestep too small" on VACASK `89e888d` and `1b48553`, and `sim-all` stops there. The run of 2026-09-04 on the 2026.08 image did not need it.
- The transient runs 10 ns because the detected DC needs that long to settle. At 3 ns the residual drift still biased the extracted IF amplitude. At 10 ns the drift in the last nanosecond is 6 to 9 uV per ns against IF amplitudes of 358 to 537 uV.
- The IF amplitude is extracted by a least-squares fit of the 2 GHz fundamental with constant and drift columns in the basis. Half the peak-to-peak reads up to 1.4 dB high, because the carrier feed-through rides on the outputs.
- The full-core fit carries the core's thermal noise, which adds 0.0001 dB to the receiver noise figure. [The receiver noise figure](#42-receiver-noise-figure-from-four-noise-estimates) measures that and shows that the composition of the detector figure and the RF path loss, which the paper states, holds within 0.2 dB once both are referred to the power delivered into the detector.

### 4.2 Receiver noise figure from four noise estimates

| | |
|---|---|
| **Testbench** | `sparx_top_le_tb_nf_vacask` |
| **Post-processing** | `plot_sparx_top_le_tb_nf_vacask.py` |
| **DUT** | the circuit of the receiver bench, the order-24 full-core fit driving the four detectors, as fabricated and post-layout (`VARIANT=m1_pex`), LO at 159 GHz and +12 dBm at the pad, RF at 159 GHz plus the IF, both behind 50 Ohm |
| **Analyses** | per output, from 1 kHz to 5 GHz at 10 points per decade: small-signal `noise` at the dc operating point (LO off), `hbnoise` around a stored HB solution of the LO at 15 harmonics, and `pnoise` around a stored shooting PSS of the LO, with `hbac` and `pac` for both sidebands. Against the LO power at the pad at a 2 GHz IF: `hbac` and `hbnoise` from -6 dBm to +18 dBm in 2 dB steps, and `pnoise` of the I and Q outputs at -6, 0, +6, +12 and +18 dBm |
| **Outputs** | `data/sparx_top_le_nf<variant>.{json,csv}`, `data/sparx_top_le_nf_lo<variant>.csv`, `figures/sparx_top_le_nf<variant>.png` |

![Receiver noise figure](plot_simulations/figures/sparx_top_le_nf.png)

Until this bench the receiver noise figure was stated as a composition, the detector noise figure of [3.3](#33-noise-figure-nep-and-minimum-detectable-power) plus the RF path loss of [4.1](#41-receiver-characterization), because the fitted core had no noise of its own. This bench simulates it, through a core fit that carries the core's thermal noise: the four detectors pumped through the fitted LO path, the RF reaching them through the fitted RF path, and the detectors loading the core with their own input impedance. It evaluates six outputs, the four differential detector outputs out1 to out4 (V_I-, V_I+, V_Q-, V_Q+ in the paper's naming) and the six-port outputs I = out2 - out1 and Q = out4 - out3, which every noise analysis takes as a node pair. The noise figure is the double-sideband one of the detector bench, referred to the RF pad: `hbac` gives the conversion of each sideband from the RF source, and each noise analysis gives the output noise less the share of `Rrf`, the RF source resistor. The LO source resistor `Rlo` and the on-chip termination of core port 7 stay in the numerator, they belong to the receiver.

**All four noise analyses converge on the order-24 fit, as fabricated and post-layout.** The small-signal `noise` and the HB family (`hb`, `hbac`, `hbnoise`) needed nothing beyond the settings of the detector bench. The shooting PSS needed one, `stabstep=50f`. At its default first step of T/1000 = 6.3 fs the stabilisation transient on the fitted core aborts at once (see [Traps](#traps-worth-knowing)). At 10 fs it runs at +12 dBm and still aborts at -6 dBm of LO, and 20 fs and 50 fs run at every LO level from -6 dBm to +18 dBm. The stabilisation transient only supplies the starting point of the shooting, which still integrates at T/1000: going from 10 fs to 50 fs moves `pac` by 2e-8 dB and `pnoise` by 3e-7 dB. The transient-noise ladder runs as well, see [4.3](#43-receiver-transient-noise).

**Findings**, NF_DSB referred to the RF pad at a 2 GHz IF and +12 dBm of LO at the pad. The composition column is the detector bench plus the RF path loss, explained below:

| output | `hbnoise` | `pnoise` | transient, [4.3](#43-receiver-transient-noise) | dc operating point | composition | post-layout, `hbnoise` | post-layout, `pnoise` | post-layout, composition |
|---|---|---|---|---|---|---|---|---|
| out1 (V_I-) | 51.4 dB | 51.4 dB | 51.1 dB | 48.2 dB | 51.3 dB | 52.2 dB | 52.2 dB | 52.0 dB |
| out2 (V_I+) | 53.6 dB | 53.6 dB | 53.0 dB | 49.4 dB | 53.4 dB | 52.7 dB | 52.7 dB | 52.8 dB |
| out3 (V_Q-) | 49.3 dB | 49.3 dB | 49.4 dB | 45.9 dB | 49.3 dB | 48.8 dB | 48.8 dB | 48.8 dB |
| out4 (V_Q+) | 51.2 dB | 51.2 dB | 50.3 dB | 47.1 dB | 51.2 dB | 52.4 dB | 52.4 dB | 52.5 dB |
| I | 49.5 dB | 49.5 dB | 48.2 dB | 45.8 dB | | 49.5 dB | 49.5 dB | |
| Q | 47.3 dB | 47.3 dB | 46.7 dB | 43.5 dB | | 47.5 dB | 47.5 dB | |

- **The composition holds within 0.16 dB as fabricated and 0.20 dB post-layout.** Each detector output equals the detector bench's noise figure at the LO drive that detector sees plus its RF path loss into the detector, both from the receiver bench, once the detector figures are referred to the power delivered into the detector as the path loss is. Added as they stand, the detector figure referred to the 50 Ohm source and the path loss into the detector count the detector's mismatch loss twice: 0.04 dB as fabricated, and 0.37 dB post-layout, where the detector input is 40 - j25 Ohm. The paper's post-layout composition of 48 dB to 52 dB, 42.7 dB plus 5.4 dB to 9.3 dB, carries that 0.37 dB and the `gmin` error of [3.3](#the-simulators-gmin-has-to-be-far-below-its-default). With 43.7 dB it is 49 dB to 53 dB, and the simulated detector outputs read 48.8 dB to 52.7 dB. What remains, -0.11 dB to +0.20 dB, is what the core's impedance at the IF and at the LO harmonics, its behaviour outside the RF band and the coupling between the detectors through it add.
- **I and Q are better than either of their detectors**, by 1.9 dB and 2.1 dB as fabricated and 2.7 dB and 1.3 dB post-layout. The two members of a pair sit about 180 degrees apart at the IF, so their signals add coherently in the difference while their noise adds in power: the output noise of I is that of out1 plus out2 to four digits in both variants, the two detectors add uncorrelated noise. Q leads I by 2.2 dB as fabricated and 2.0 dB post-layout because the Q pair receives more RF.
- **The LO source noise cancels in I and Q.** It reaches both detectors of a pair through the same LO path, and their difference holds it 13.5 dB (I) and 17.0 dB (Q) below the sum of the two single outputs, 15.9 dB and 22.2 dB post-layout. The thermal noise of a 50 Ohm LO source is 1e-6 of the output noise or less either way. The mechanism is what matters, it rejects the AM noise of a real LO the same way.
- **The small-signal noise at the dc operating point is 3.2 dB to 4.2 dB optimistic** (3.1 dB to 3.7 dB post-layout), as on the single detector and for the same reason: about 86 percent of the noise of the I output at 2 GHz comes from the parasitic PNPs of the two signal diodes, the source the LO raises in the detector bench.
- **The noise figure against LO drive has its minimum at the operating point.** I and Q reach their minimum at +12 dBm, as fabricated and post-layout, and at +18 dBm, which drives the detectors past their P(1 dB), they rise to 50.9 dB and 48.8 dB (50.9 dB and 49.0 dB post-layout). The estimate from the dc operating point keeps falling instead, to 44.1 dB for I at +18 dBm (44.5 dB post-layout). Below the minimum the noise figure falls by 1 dB per dB of LO, the square-law regime. At +2 dBm and +4 dBm on the pad, either side of the probe-fed +3 dBm of the measurement plan, I reads 54.8 dB and 53.0 dB (55.1 dB and 53.3 dB post-layout).
- **Cross-checks.** `pac` and `hbac` agree within 0.0014 dB on all six outputs and both sidebands, `pnoise` and `hbnoise` within 0.004 dB in output noise over the IF sweep and within 0.03 dB in noise figure at the `pnoise` LO levels, as fabricated and post-layout. The `gain` of `hbnoise` equals the `hbac` conversion within 3e-14 dB over the IF sweep and 0.003 dB over the LO sweep, that of `pnoise` the `pac` conversion within 1e-11 dB.
- **The core's own thermal noise adds 0.0001 dB.** The full-core fit carries it, kT(I - S S<sup>H</sup>) at its seven ports, from the generator snp2le appends with `--thermal-noise` (`LE_NOISE=thermal`): seven noisy resistors `Rnz_e1` to `Rnz_e7` behind 161 states, while the fit's own resistors stay `noisy=0` because their noise would follow the fit and not the structure. The script reports the core's share and stops if any other core element contributes noise. As fabricated the core carries 1.7e-5 to 2.6e-5 of the output noise at 2 GHz, 0.9 to 5.6 times the share of the RF source resistor `Rrf`, and adds 0.00007 dB to 0.00011 dB to NF_DSB, post-layout 1.6e-5 to 2.6e-5 and 0.00007 dB to 0.00011 dB. It is this small because 6 dB to 10 dB of passive loss sits in front of detectors with a noise figure of 43 dB. The other resistors of the bench, `Rrf`, `Rlo` and the port 7 termination, carry 5e-9 to 1.9e-5 of the output noise each.

**Limits.**

- The core's thermal noise is only as good as the loss in the EM data it was fitted to.
- **The fit extrapolates at the IF and at the LO harmonics.** It was fitted from 80 GHz to 240 GHz, while the detectors also see the core at the IF, through their 150 fF input capacitor, and at the LO harmonics from 318 GHz up. The fit is passive from 1 kHz to 5 THz (largest singular value of its S-matrix 0.9999 at 31 frequencies over that range), so the extrapolation is physically realisable, but no EM data constrains it there. The composition, whose detector sees 50 Ohm at every frequency, agrees within 0.2 dB, which bounds what the extrapolation changes at the operating point.
- The fixed-LO HB analyses run at 15 harmonics like the LO sweep. At +18 dBm on the pad, 9 harmonics put the conversion up to 0.8 dB away from 25 harmonics, 15 harmonics within 0.07 dB.
- `pnoise` against LO drive runs at five levels and for the I and Q outputs only, because every level solves its own PSS: 30 s to 75 s as fabricated, depending on the load of the machine, and about 8 minutes post-layout. A first run with all 13 levels as fabricated, at the default `gmin`, agreed with `hbnoise` within -0.02 dB to +0.06 dB at each of them.
- The bench takes about 36 minutes of CPU time as fabricated and about 2.5 hours post-layout, most of it in the shooting analyses, the `pnoise` LO sweep alone about 1.4 hours post-layout.

### 4.3 Receiver transient noise

| | |
|---|---|
| **Testbench** | `sparx_top_le_tb_tn_vacask` |
| **Post-processing** | `plot_sparx_top_le_tb_tn_vacask.py` |
| **Analyses** | the three-rung ladder of the detector bench on the receiver: three transients of 100 ns at 0.15 ps maximum step with the LO at +12 dBm on the pad, `noisefmax=20G`, differing only in `noisescale` (0.01, 0.0316, 0.1) |
| **Outputs** | `data/sparx_top_le_tn<variant>.{json,csv}`, `data/sparx_top_le_nf_compare<variant>.csv`, `figures/sparx_top_le_tn<variant>.png`, `figures/sparx_top_le_nf_compare<variant>.png` |

![Receiver noise figure from four noise estimates](plot_simulations/figures/sparx_top_le_nf_compare.png)

The fourth estimate, by the method of [3.4](#34-transient-noise-the-independent-check-of-hbnoise): transient noise with the LO on, which shares no code with the small-signal analyses, split into a term linear in noisescale squared and an excess. The bench saves the four detector outputs, the script forms I and Q from them sample by sample and turns the linear term into a noise figure with the `hbac` conversion of the NF bench, so all four estimates share one denominator.

- The ladder runs on the fitted receiver with the settings of the detector bench, `noisemode="sde"`, `rsw` on the diode cards, `tran_noiselte=1e6`, `tran_itl=50`, the tightened Newton tolerances and no `noise` analysis in the deck, plus a first step of 0.1 ps.
- The rungs collapse within 1.9 percent when normalised by noisescale (I at 1 GHz: 2.03e-8, 2.03e-8 and 2.06e-8 V per root Hz), so the ladder is in its linear regime.
- The linear term reproduces `hbnoise` within an ASD ratio of 0.86 to 1.09 on all six outputs at 0.5, 1, 2 and 3 GHz, and the noise figure from it lies -1.3 dB to +0.8 dB around `hbnoise`, -0.1 dB in the mean over all outputs and IFs. That is the realisation scatter of a 100 ns record that [3.5](#35-noise-figure-against-lo-drive-from-four-noise-estimates) measured on the detector, about 1 dB.
- The scatter is the realisation, not the circuit: a change that adds sources of 2e-5 of the output noise, such as the core's thermal noise, changes the random draws of every other source and moved single figures by up to 2.4 dB. Read no single transient figure more closely than that.

**Limits.**

- Run on the fabricated detectors only, `sim-all` runs no post-layout variant of it. It takes about 40 minutes of CPU time.
- The NF bench has to run first, see the ordering constraints at the top.

### 4.4 Top-level transients in ngspice

| testbench | core model | analysis |
|---|---|---|
| `sparx_top_le_tb_tran_ngspice` | single 7-port fit | `tran 1p 10n 0 20f` |
| `sparx_top_tb_tran_ngspice` | composed from block fits | `tran 1p 3n 0 20f` |

The independent integrator check of the receiver transient. ngspice reproduces the VACASK 2 GHz fundamental within 1 percent.

**Limits.** The `20f` maximum timestep is mandatory, as in the passive transients. Without it the Gear integrator takes 0.3 ps steps on the 161 GHz carrier, damps it, and the IF outputs come out twelve times too small in a run that finishes quickly and looks healthy. The `.option interp` keeps the rawfile at 48 MB instead of 519 MB.

---

## Design variants, and why no symbol is swapped

The detector is characterized in three versions, but there is only one schematic. `scripts/powdet_variant.py` rewrites the **emitted netlist** before the simulator sees it, the VACASK and the ngspice one alike:

| variant | what the rewrite does |
|---|---|
| `m1` | the design as fabricated, copied unchanged |
| `m16` | both Schottky instances set to `nx=4 ny=4`, that is 16 parallel unit cells |
| `m1_pex` | the schematic subcircuit replaced by the Magic full-RC extraction from `netlist/pex/`, translated into VACASK or SPICE syntax |
| `m1_kpex` | the same with the kpex full-RC extraction, its ground mesh kept, for the ngspice benches only |

```bash
make sim-xschem TB=sparx_powdet_sbd_tb_pss_vacask VARIANT=m16
make sim-powdet-variants        # both variants of both VACASK detector benches, input match of both extractions, m1_pex transient
```

Each variant runs in `simulations/<variant>/` and every output file carries the variant as a suffix. The ngspice benches write their tables themselves, so the rewrite also moves their `wrdata` path one folder up and appends the variant to the file name.

**The PEX symbols in the testbenches are dormant and are never simulated.** Each detector bench does instantiate `sparx_powdet_sbd_pex.sym` next to the schematic symbol, but it carries `spice_ignore=true` and `spectre_ignore=true`. The verification is that the string `sparx_powdet_sbd_pex` appears zero times in every emitted netlist. The post-layout results come from the netlist rewrite above, not from a symbol swap. The same holds at the top level, where `sparx_top_le.sch` instantiates the schematic symbol four times and the PEX symbol not at all.

What the extraction contributes is worth stating exactly, since "post-layout" can mean many things. With the resistance-gated `extresist` settings the Makefile uses, the extracted netlist is the schematic plus its parasitic capacitors, plus the deterministic route resistances of the supply, output and reference nets, of which the 22 Ohm in series with the feedback resistor is the largest. Net effect on the fabricated design: the responsivity falls 5.9 percent, from 41.2 V/W to 38.8 V/W, the input impedance detunes from 51 - j10 Ohm to 40 - j25 Ohm, and the video bandwidth falls 13 percent. The ground net is idealized onto the pin, because the extraction returns the transistor sources to ground through a substrate-like path that the layout does not have, and leaving it in place changes every large-signal number by 6 to 16 dB.

The netlist in `netlist/pex/` carries a correction that must not be lost. The `EXT_MODE=3` full-RC run it was built from (2026-08-30) hit [magic#557](https://github.com/RTimothyEdwards/magic/issues/557): the coupling capacitance was emitted twice, and the substrate capacitance that `extresist` parks on internal nodes of the ground net was discarded when the variant script idealises `vss`. The committed netlist has the capacitance per net pair rebuilt from an `extract all` plus `ext2spice hierarchy off` reference of the same layout, which its header documents. Magic 8.3.715 of the `2026.12` image no longer emits the coupling capacitance twice, but its full-RC run gives 226.7 fF in total against the 210.0 fF of the corrected netlist (60.1 fF against 50.3 fF on `vout` and its subnodes), so re-running `make magic-pex` alone still replaces the netlist the post-layout results come from. That is worth knowing because such a failure is quiet: before the correction the post-layout responsivity read 41.4 V/W, that is 0.5 percent *above* the schematic, and the plausible-sounding story that the routing resistance gives back what the capacitors take was an artefact of the double count.

## Traps worth knowing

These cost real time to find, and none of them announce themselves.

- **A maximum timestep is not optional on any 160 GHz transient.** Gear damps the carrier and the answer is wrong by a factor of twelve while the run looks healthy.
- **A symbol without a `spectre_format` attribute is dropped from a VACASK netlist entirely**, without a warning, and the netlist still simulates. Assert that the device name appears in the emitted netlist.
- **VACASK is case sensitive where ngspice is not.** A `body=VSS` attribute on a net called `vss` becomes a second, floating node and the operating point stops on a zero pivot.
- **`vacask` exits 0 when an analysis aborts** and leaves a part-written rawfile. Grep the transcript for `aborted` or `failed`, do not trust the exit status. An analysis the binary does not have, `pac` on `89e888d` for example, is reported as `Analysis type 'pac' not found` and skipped the same way.
- **An HB result past P(1 dB) is not converged at nine harmonics.** On the detector nine harmonics overstated the conversion by 8.4 dB at +4 dBm of LO, and the noise figure came out falling where it rises. Check it with `pss` plus `pac` or `pnoise`, or sweep the harmonic count, see [the harmonic count](#nine-harmonics-are-not-enough-above-compression).
- **The default `gmin` of 1e-12 S makes the noise of a pumped pA junction too low**, by 1 dB on this detector, and no warning appears. Repeat a noise run once with a much smaller `gmin`, see [gmin](#the-simulators-gmin-has-to-be-far-below-its-default). Two analyses of one simulator do not show it, a second simulator does.
- **Transient noise has a floor that comes from the Newton tolerance** and does not scale with `noisescale`. At VACASK's default tolerances the smallest rung read 5 dB too high at +0.3 dBm of LO. Two rungs that agree after normalisation exclude it, `reltol=1e-4 vntol=1e-9 abstol=1e-15` removes it.
- **Compare a band mean only with a band mean.** On a falling spectrum the mean over plus and minus 20 percent lies above the value at the center, 0.8 dB at 2 GHz on this detector. Take the reference over the same bins, a continuous band gives another value where few bins fall into it.
- **A transient or shooting PSS on the full-core fit aborts if its first steps are a few femtoseconds.** From rest, step control cuts the step below 1 fs within the first 5 fs, Newton then stops passing its residual check while the solution no longer moves, and the run ends in "Timestep too small" with a worst delta of zero. A PSS starts at T/1000 = 6.3 fs, so it fails by default, and with `stabstep=10f` it still fails at -6 dBm of LO. The receiver benches use `step=10f` and more for transients and `stabstep=50f` for the PSS, see [the receiver noise figure](#42-receiver-noise-figure-from-four-noise-estimates).
- **A transient after HB analyses in the same deck can need an operating point of its own.** The post-layout receiver transient aborted with "Timestep too small" until `op2` solved a fresh one right before it, and neither `tran_itl=50` nor a `nodeset` from an earlier operating point helped.
- **Check the technology line in a PEX header before believing it.** Running the extraction under the container's default PDK produces a netlist that is missing Metal5, TopMetal2, the MIM capacitors and both diodes, and it exits cleanly.
- **Magic announces an invented ground net in its own log.** `Orphaned node "vss" arbitrarily attached` means every resistance on that net is meaningless.
- The extraction's `.tN` terminal labels are not stable between runs. Compare two extractions by per-net totals, never label by label.

## File map

```
testbenches/xschem/
  *.sch                                   the 26 testbenches
  netlists/                               exported VACASK netlists of the five notebook benches, for use without Xschem
  sim_range.{inc,spice}                   the frequency band the passive benches sweep
  xschemrc                                library paths for this folder
  plot_simulations/
    plot_n_port_tb_acsp_{ngspice,vacask}.py   S-parameters, any port count
    plot_n_port_tb_tran_ngspice.py            passive transients
    plot_sparx_powdet_sbd_tb_*.py             detector: hb, pss, nf, tn, tn_lo, tn_ngspice
    plot_sparx_top_le_tb_{rx,nf,tn}_vacask.py receiver: characterisation, noise figure, transient noise
    check_sparx_powdet_sbd_tb_acsp_ngspice.py detector input match, checked against the PSS bench
    sparam_plot.py, ngspice2python.py         shared helpers
    data/                                     CSV and JSON results
    figures/                                  PNG overview figures
  simulations/                            raw simulator output, git-ignored
```

Related material lives in `netlist/spice/` and `netlist/spectre/` for the fitted passive models, `netlist/pex/` for the extractions, `verification/em/s-parameter/` for the Touchstone files the fits come from, and `scripts/powdet_variant.py` for the variant rewriter.
