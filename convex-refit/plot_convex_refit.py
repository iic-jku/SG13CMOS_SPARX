# SPDX-FileCopyrightText: 2026 The SPARX Team
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Before/after plots of the snp2le 0.2.2 convex refit of the SPARX block models.
"""Before/after plots of the snp2le 0.2.2 convex passive refit for the SPARX block models.

usage: python plot_convex_refit.py <repo> <refit tree> <out dir>
<repo>: checkout with the committed models and bench tables (snp2le 0.1.12 fits)
<refit tree>: tree with the bench tables of the refit models (snp2le 0.2.2 defaults)
Writes one PNG per block (|S| and the error against the raw EM data), one for the composed
core, and prints the numbers used in the issue.
"""
import io
import subprocess
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

repo, tree, out = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
out.mkdir(parents=True, exist_ok=True)
DATA = "testbenches/xschem/plot_simulations/data"


def touchstone(path, n):
    txt = path.read_text(encoding="utf-8")
    nums = [float(x) for line in txt.splitlines() if not line.startswith(("#", "!")) for x in line.split()]
    rows = np.array(nums).reshape(-1, 1 + 2 * n * n)
    s = {}
    for k in range(n * n):
        i, j = divmod(k, n)
        if n == 2:
            i, j = [(0, 0), (1, 0), (0, 1), (1, 1)][k]
        s[f"s{i + 1}{j + 1}"] = (rows[:, 1 + 2 * k], rows[:, 2 + 2 * k])
    return rows[:, 0], s


def table(text):
    lines = text.strip().splitlines()
    cols = lines[0].split()
    d = np.loadtxt(io.StringIO("\n".join(lines[1:])))
    return d[:, 0] / 1e9, {c: d[:, i] for i, c in enumerate(cols)}


def committed(rel):
    return subprocess.run(["git", "-C", str(repo), "show", f"HEAD:{rel}"], capture_output=True, check=True).stdout.decode()


def tables(name):
    rel = f"{DATA}/{name}.txt"
    return table(committed(rel)), table((tree / rel).read_text(encoding="utf-8"))


def block(name, n, ts):
    f_em, em = touchstone(repo / ts, n)
    (fo, old), (fn, new) = tables(f"sparx_{name}_le_tb_acsp_vacask")
    pairs = [f"s{i}{j}" for i in range(1, n + 1) for j in range(1, n + 1) if j <= i]
    cols = min(len(pairs), 5)
    rows = 2 * int(np.ceil(len(pairs) / cols))
    fig, axes = plt.subplots(rows, cols, figsize=(3.2 * cols, 2.4 * rows), squeeze=False)
    print(f"\n{name.upper()}: max |model - EM| in dB (parameters above -30 dB), committed / refit")
    for k, p in enumerate(pairs):
        ax = axes[2 * (k // cols)][k % cols]
        ax_err = axes[2 * (k // cols) + 1][k % cols]
        ax.plot(f_em, em[p][0], color="black", lw=2.5, alpha=0.35, label="EM (raw)")
        ax.plot(fo, old[f"{p}_db"], color="tab:blue", lw=1.2, label="committed fit")
        ax.plot(fn, new[f"{p}_db"], color="tab:orange", lw=1.2, ls="--", label="snp2le 0.2.2 default")
        ax.set_title(p.upper(), fontsize=9)
        ax.grid(alpha=0.3)
        eo = np.interp(f_em, fo, old[f"{p}_db"]) - em[p][0]
        en = np.interp(f_em, fn, new[f"{p}_db"]) - em[p][0]
        ax_err.plot(f_em, eo, color="tab:blue", lw=1.2)
        ax_err.plot(f_em, en, color="tab:orange", lw=1.2, ls="--")
        ax_err.axhline(0, color="black", lw=0.6)
        ax_err.set_title(f"{p.upper()} error vs EM (dB)", fontsize=8)
        ax_err.grid(alpha=0.3)
        lim = max(0.05, min(3.0, 1.2 * max(np.abs(eo).max(), np.abs(en).max())))
        ax_err.set_ylim(-lim, lim)
        for band, lo, hi in (("80-240", 80, 240), ("150-170", 150, 170)):
            m = (f_em >= lo) & (f_em <= hi) & (em[p][0] > -30)
            if m.any():
                print(f"  {p.upper()} {band:7s} GHz: {np.abs(eo[m]).max():.3f} / {np.abs(en[m]).max():.3f} dB")
    for k in range(len(pairs), (rows // 2) * cols):
        axes[2 * (k // cols)][k % cols].axis("off")
        axes[2 * (k // cols) + 1][k % cols].axis("off")
    for ax in axes[-1]:
        ax.set_xlabel("frequency (GHz)", fontsize=8)
    axes[0][0].legend(fontsize=7)
    fig.suptitle(f"sparx_{name}_le: committed fit (snp2le 0.1.12) and snp2le 0.2.2 default (convex refit) against the raw EM data", fontsize=10)
    fig.tight_layout()
    fig.savefig(out / f"convex_refit_{name}.png", dpi=110)
    plt.close(fig)


def core():
    (fo, old), (fn, new) = tables("sparx_core_tb_acsp_vacask")
    paths = ["s31", "s41", "s51", "s61", "s32", "s42", "s52", "s62"]
    fig, axes = plt.subplots(2, 2, figsize=(12, 7))
    for k, p in enumerate(paths):
        c = plt.cm.tab10(k % 4)
        ax_m = axes[0][k // 4]
        ax_p = axes[1][k // 4]
        ax_m.plot(fo, old[f"{p}_db"], color=c, lw=1.2, label=f"{p.upper()} committed")
        ax_m.plot(fn, new[f"{p}_db"], color=c, lw=1.2, ls="--", label=f"{p.upper()} 0.2.2")
        dph = (new[f"{p}_deg"] - np.interp(fn, fo, old[f"{p}_deg"]) + 180) % 360 - 180
        ax_p.plot(fn, dph, color=c, lw=1.2, label=p.upper())
    for col, src in ((0, "LO port P1"), (1, "RF port P2")):
        axes[0][col].set_title(f"composed core, |S| from the {src} to the detectors", fontsize=9)
        axes[1][col].set_title(f"phase change, 0.2.2 refit minus committed, from the {src}", fontsize=9)
        axes[0][col].set_ylabel("dB")
        axes[1][col].set_ylabel("degrees")
        axes[1][col].set_xlabel("frequency (GHz)")
        for r in (0, 1):
            axes[r][col].grid(alpha=0.3)
            axes[r][col].axvspan(150, 170, color="gray", alpha=0.1)
            axes[r][col].legend(fontsize=7, ncol=2)
    fig.suptitle("sparx_core_tb (BPF, WPD and BLC fits wired together): committed fits (solid) and snp2le 0.2.2 default refits (dashed)", fontsize=10)
    fig.tight_layout()
    fig.savefig(out / "convex_refit_core_composed.png", dpi=110)
    plt.close(fig)

    def at(t, f, p, kind):
        return np.interp(160.0, f, t[f"{p}_{kind}"])

    print("\nComposed core at 160 GHz: amplitude imbalance (dB) and phase difference (deg), committed / refit")
    for a, b, src in (("s41", "s31", "LO"), ("s51", "s61", "LO"), ("s32", "s42", "RF"), ("s62", "s52", "RF")):
        r = []
        for t, f in ((old, fo), (new, fn)):
            amp = at(t, f, a, "db") - at(t, f, b, "db")
            ph = (at(t, f, a, "deg") - at(t, f, b, "deg") + 180) % 360 - 180
            r.append((amp, ph))
        print(f"  {src} |{a.upper()}| - |{b.upper()}|: {r[0][0]:.2f} / {r[1][0]:.2f} dB, {r[0][1]:.1f} / {r[1][1]:.1f} deg")
    print("Composed core, largest change in 150 to 170 GHz over all parameters:")
    m = (fn >= 150) & (fn <= 170)
    worst = max(((abs(new[c][m] - np.interp(fn[m], fo, old[c])).max(), c) for c in old if c.endswith("_db")))
    print(f"  {worst[0]:.2f} dB on {worst[1]}")
    for p in paths:
        d_db = np.abs(new[f"{p}_db"][m] - np.interp(fn[m], fo, old[f"{p}_db"])).max()
        d_ph = np.abs((new[f"{p}_deg"][m] - np.interp(fn[m], fo, old[f"{p}_deg"]) + 180) % 360 - 180).max()
        print(f"  {p.upper()} in 150-170 GHz: {d_db:.2f} dB, {d_ph:.2f} deg, level {np.interp(160, fo, old[p + '_db']):.1f} dB at 160 GHz")


block("bpf", 2, "verification/em/s-parameter/sparx160_bpf.s2p")
block("wpd", 3, "verification/em/s-parameter/sparx160_wpd.s3p")
block("blc", 4, "verification/em/s-parameter/sparx160_blc.s4p")
core()
