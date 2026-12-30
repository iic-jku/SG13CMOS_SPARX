# Palace Against mom25d

`make em-verify` solves the BPF, the WPD, the BLC and the six-port core with the method-of-moments solver [mom25d](https://github.com/erdarnel/mom25d) and compares the S-parameters with the raw Palace results in `verification/em/s-parameter/`.
This folder holds the figures `make compare-em` draws, one per structure, with Palace as solid lines, mom25d as dashed lines and the difference below.
The numbers are of the 160 GHz structures unless a line says otherwise, checked on 2026-12-30 with mom25d `3785e95`.
The later `5a7102e`, which IIC-OSIC-TOOLS installs since 2026-12-30, changes no S-parameter by more than 5e-5. Its new copper loss is part of the board solver, not of the chip solver used here.

## Result

|ΔS| is the magnitude of the complex difference of one S-parameter, so it counts magnitude and phase. The table gives its maximum over all S-parameters.

| Structure | 140 to 180 GHz | 80 to 240 GHz |
| --- | ---: | ---: |
| WPD | 0.043 | 0.043 |
| BLC | 0.018 | 0.024 |
| BPF | 0.042 | 0.042 |
| Core | 0.043 | 0.059 |

A difference of 0.04 changes a path of -3 dB by at most 0.5 dB, but it hides a match below about -28 dB: the WPD input match is -26 dB with mom25d and -43 dB with Palace. Paths below about -50 dB, such as the stopband of the BPF, differ by several dB, since the accuracy of 0.001 of the mom25d sweep is -60 dB.

Each column of a figure excites one port. The line at 0.08 marks the limit of `compare-em` and the band it covers.

<p align="center">
    <img src="sparx160_wpd.png" alt="S-parameters of the 160 GHz WPD from Palace and mom25d, and the magnitude of their difference" width=70%>
</p>

<p align="center">
    <img src="sparx160_blc.png" alt="S-parameters of the 160 GHz BLC from Palace and mom25d, and the magnitude of their difference" width=90%>
</p>

<p align="center">
    <img src="sparx160_bpf.png" alt="S-parameters of the 160 GHz BPF from Palace and mom25d, and the magnitude of their difference" width=50%>
</p>

<p align="center">
    <img src="sparx160_core.png" alt="S-parameters of the 160 GHz six-port core from Palace and mom25d, and the magnitude of their difference" width=100%>
</p>

## What the two solvers share

They share the GDS, the port markers, the stackup `SG13G2_nosub.xml` of the PDK, the port impedance and the 101 frequencies. An error in one of these shows in neither.

They differ in the rest:

- Palace meshes the volume of a box with absorbing walls and puts a surface impedance on the faces of the metal.
- mom25d meshes only the metal. Its dielectric layers have no side walls, with open air above and, as this stackup has no substrate, below. A metal is a stack of current sheets.

## Settings of mom25d

[`mom25d_sim.py`](../scripts/mom25d_sim.py) sets them, the mesh is the default of mom25d.

- **Four sheets for TopMetal1 and TopMetal2.** The documentation of mom25d recommends four for metal of 2 to 3 µm with gaps of about the same size. The table below shows that the result still depends on this number.
- **Two sheets for Metal5 where metal lies below it**, which is only the core, with the via stack down to R4. One sheet on its upper face puts the 0.49 µm thick Metal5 too far from Metal4, and mom25d warns about it. It raised the difference of the core from 0.043 to 0.052 in the band and from 0.059 to 0.098 over the whole sweep, most of it in S77.
- **Solver tolerance 0.001**, and 0.0003 or 0.0001 if the sweep takes the scatter of its solutions for noise and stops early. The default of 0.003 stopped the 160 GHz BPF at an estimated error of 0.043, 0.001 stopped the 300 GHz BLC at 0.003.
- **Accuracy 0.001** of the sweep. `mom25d_sim.py` writes no file if the estimated error is larger. It is an estimate of mom25d for the given mesh, no bound.

The BPF, with its coupled resonators the most sensitive structure, shows how much the mesh of mom25d matters. The fine mesh halves the edge and cell size.

| Sheets | Mesh | \|S21\| at 160 GHz | Largest \|ΔS\| to Palace, 140 to 180 GHz |
| ---: | --- | ---: | ---: |
| 2 | default | -11.59 dB | 0.072 |
| 4 | default | -10.06 dB | 0.042 |
| 4 | fine | -10.31 dB | 0.063 |
| 6 | default | -10.59 dB | 0.106 |
| 6 | fine | -11.09 dB | 0.071 |
| Palace | | -10.02 dB | |

So the BPF result of mom25d is uncertain by about 0.1 in |ΔS| and 1 dB in the passband loss, and the 0.042 of the setting in use is partly luck. The WPD and the BLC moved by at most 0.006 with the fine mesh.

Two runs with another number of threads differ by up to 0.0005 (BPF, 4 against 6 threads), so a rerun changes the last digits of the `_mom` files.

## What the limit catches

`EM_TOL` is 0.08, about twice the largest difference above. Solving a scaled copy of a structure and comparing it with the Palace result of the original shows what that means:

| Structure | Scaled by | Largest \|ΔS\|, 140 to 180 GHz |
| --- | ---: | ---: |
| BPF | 0.99 | 0.164 |
| BPF | 0.98 | 0.287 |
| Core | 0.98 | 0.238 |
| BLC | 0.98 | 0.064 |
| BLC | 0.95 | 0.157 |
| WPD | 0.95 | 0.084 |
| WPD | 0.90 | 0.148 |

A changed filter is caught at 1 %, a changed core at 2 % (the only scaling tried), a changed coupler only at about 3 % and a changed divider at 5 %.

## What the comparison does not show

- **Which solver is right.** A difference below the limit is no proof of accuracy, and one above it does not name the culprit.
- **The metal loss.** Palace's surface metal reads the BPF about 0.5 dB too lossy ([metal model](../metal_model/README.md)). mom25d cannot confirm that. On straight lines its loss at 160 GHz is 1.06, 0.79 and 0.86 times the 2D volume reference for the 2.5 µm line and 1.08, 0.94 and 0.96 times for the 7.2 µm line, with 2, 4 and 6 sheets, so it does not converge with the number of sheets.
- **Other frequencies.** Only the WPD was compared with a Palace solve away from 160 GHz: |ΔS| is at most 0.046 at 77 GHz and 0.031 at 300 GHz, each from 0.875 to 1.125 times the frequency. The BPF, WPD and BLC of all 13 frequencies from 60 to 300 GHz solve with an estimated error below 0.001, which says nothing about their agreement with Palace. The core solved at 80, 100, 160 and 300 GHz with a peak of 6.4, 5.4, 4.0 and 2.9 GB of memory on 4 threads. At 60 GHz it was killed at a limit of 8 GB.
