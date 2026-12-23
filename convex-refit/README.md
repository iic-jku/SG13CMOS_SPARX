# snp2le 0.2.2 convex refit of the SPARX block models

Evidence for the issue on the convex refit of snp2le 0.2.2. This branch holds only these files and is not meant to be merged.

- `models/`: `sparx_bpf_le`, `sparx_wpd_le` and `sparx_blc_le` as `make snp2le` writes them with the snp2le 0.2.2 defaults (convex refit on), from the committed raw Touchstone files of `next_release` `4896130`, with the fit orders of `make all` (13, 10, 6), SPICE and Spectre.
- `data/`: the tables of `sparx_{bpf,wpd,blc}_le_tb_acsp_*` and `sparx_core_tb_acsp_*` simulated with those models (VACASK `74d7d6d`, ngspice-47). The committed tables on `next_release` are the "before".
- `snp2le_reports.txt`: the reports of both fits of each block, `def_*` with the defaults and `nocvx_*` with `--convex-max-states 0`, which reproduces the committed models to 5e-10.
- `convex_refit_*.png`: |S| of the raw EM data, the committed fit and the default refit, and the error of both fits against the EM data. `convex_refit_core_composed.png` shows the composed core.
- `plot_convex_refit.py`: writes the plots and prints the numbers of the issue, `python plot_convex_refit.py <checkout of next_release> <tree with the refit tables> <out dir>`.
- `pr37/`: the same plots for the fits #37 merged (BPF order 17, WPD 10 on the re-solved WPD, BLC 8) against the fits before it (`b4307b6`), each fit against the raw EM data it was made from. `numbers.txt` holds the printed numbers, `python plot_pr37.py <worktree> b4307b6 939004b <out dir>` redraws them from the committed tables.

All runs used IIC-OSIC-TOOLS `2026.12` (image `2a21dd4f866d`, PDK `141fa84d`).
