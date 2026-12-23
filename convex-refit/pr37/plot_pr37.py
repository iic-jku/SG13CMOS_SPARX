# SPDX-FileCopyrightText: 2026 The SPARX Team
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Plots of the convex refit issue, redrawn for the fits of PR 37.
"""The plots of issue 34, redrawn for PR 37: old fits (next_release b4307b6) against the PR 37 fits.

usage: python plot_pr37.py <worktree> <old ref> <new ref> <out dir>
Each block fit is compared with the EM data it was fitted to: for the WPD that is the old solve
(ports before 914c021) for the old fit and the re-solve for the new one. The bench tables are
taken onto the EM grid by a cubic spline of the complex S.
"""
import io
import subprocess
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from scipy.interpolate import CubicSpline

W, OLD, NEW, OUT = sys.argv[1], sys.argv[2], sys.argv[3], Path(sys.argv[4])
OUT.mkdir(parents=True, exist_ok=True)
DATA = "testbenches/xschem/plot_simulations/data"
EMD = "verification/em/s-parameter"
C_OLD, C_NEW, C_EM = "#1f77b4", "#d95f02", "#555555"
PATH_COLORS = ["#257de0", "#f47230", "#00b894", "#f2a600"]
plt.rcParams.update({"font.size": 8, "axes.edgecolor": "#999999", "axes.linewidth": 0.6,
                     "grid.color": "#dddddd", "grid.linewidth": 0.5})


def show(ref, rel):
    return subprocess.run(["git", "-C", W, "show", f"{ref}:{rel}"], capture_output=True, check=True).stdout.decode()


def touchstone(ref, rel):
    n = int(rel.rsplit(".s", 1)[1][:-1])
    nums = [float(x) for l in show(ref, rel).splitlines() if l.strip() and not l.startswith(("!", "#")) for x in l.split()]
    a = np.array(nums).reshape(-1, 1 + 2 * n * n)
    s = (10 ** (a[:, 1::2] / 20) * np.exp(1j * np.deg2rad(a[:, 2::2]))).reshape(-1, n, n)
    if n == 2:
        s = s.transpose(0, 2, 1)
    return a[:, 0] * 1e9, s


def table(ref, name, n):
    lines = show(ref, f"{DATA}/{name}.txt").strip().splitlines()
    cols = lines[0].split()
    d = np.loadtxt(io.StringIO("\n".join(lines[1:])))
    c = {k: d[:, i] for i, k in enumerate(cols)}
    s = np.zeros((len(d), n, n), complex)
    for i in range(n):
        for j in range(n):
            s[:, i, j] = 10 ** (c[f"s{i + 1}{j + 1}_db"] / 20) * np.exp(1j * np.deg2rad(c[f"s{i + 1}{j + 1}_deg"]))
    return d[:, 0], s


def at(f, s, fq):
    return CubicSpline(f, s.real, axis=0)(fq) + 1j * CubicSpline(f, s.imag, axis=0)(fq)


db = lambda x: 20 * np.log10(np.abs(x))


def block(name, n, ts, title):
    fe_o, em_o = touchstone(OLD, f"{EMD}/{ts}")
    fe_n, em_n = touchstone(NEW, f"{EMD}/{ts}")
    new_em = not np.allclose(em_o, em_n)
    fo, so = table(OLD, f"sparx_{name}_le_tb_acsp_vacask", n)
    fn, sn = table(NEW, f"sparx_{name}_le_tb_acsp_vacask", n)
    mo, mn = at(fo, so, fe_o), at(fn, sn, fe_n)
    pairs = [(i, j) for i in range(n) for j in range(n) if j <= i]
    cols = 5 if len(pairs) > 6 else 3
    rows = 2 * int(np.ceil(len(pairs) / cols))
    fig, axes = plt.subplots(rows, cols, figsize=(3.2 * cols, 2.3 * rows), squeeze=False)
    print(f"\n{name.upper()}: max |model - EM| in dB over the points with EM above -30 dB, old / PR 37")
    for k, (i, j) in enumerate(pairs):
        p = f"S{i + 1}{j + 1}"
        ax = axes[2 * (k // cols)][k % cols]
        ax_e = axes[2 * (k // cols) + 1][k % cols]
        ax.plot(fe_n / 1e9, db(em_n[:, i, j]), color=C_EM, lw=2.6, alpha=0.35, label="EM, re-solved" if new_em else "EM (raw)")
        if new_em:
            ax.plot(fe_o / 1e9, db(em_o[:, i, j]), color=C_EM, lw=0.9, ls=":", label="EM, old ports")
        ax.plot(fo / 1e9, db(so[:, i, j]), color=C_OLD, lw=1.2, label="old fit (b4307b6)")
        ax.plot(fn / 1e9, db(sn[:, i, j]), color=C_NEW, lw=1.2, ls="--", label="PR 37 fit")
        ax.set_title(f"|{p}| (dB)", fontsize=9)
        ax.grid(True)
        eo = db(mo[:, i, j]) - db(em_o[:, i, j])
        en = db(mn[:, i, j]) - db(em_n[:, i, j])
        ax_e.plot(fe_o / 1e9, eo, color=C_OLD, lw=1.2)
        ax_e.plot(fe_n / 1e9, en, color=C_NEW, lw=1.2, ls="--")
        ax_e.axhline(0, color="#999999", lw=0.6)
        ax_e.grid(True)
        lim = max(0.05, min(3.0, 1.2 * max(np.abs(eo).max(), np.abs(en).max())))
        ax_e.set_ylim(-lim, lim)
        res = []
        for band, lo, hi in (("80-240", 80e9, 240e9), ("150-170", 150e9, 170e9)):
            sel_o = (fe_o >= lo) & (fe_o <= hi) & (db(em_o[:, i, j]) > -30)
            sel_n = (fe_n >= lo) & (fe_n <= hi) & (db(em_n[:, i, j]) > -30)
            if sel_o.any() and sel_n.any():
                a, b = np.abs(eo[sel_o]).max(), np.abs(en[sel_n]).max()
                res.append((band, a, b))
                print(f"  {p} {band:7s} GHz: {a:.3f} / {b:.3f} dB")
        if res:
            _, a, b = res[0]
            ax_e.set_title(f"{p} error (dB): max {a:.3f} old, {b:.3f} new", fontsize=7.5)
        else:
            ax_e.set_title(f"{p} error vs EM (dB), EM below -30 dB", fontsize=7.5)
    for k in range(len(pairs), (rows // 2) * cols):
        axes[2 * (k // cols)][k % cols].axis("off")
        axes[2 * (k // cols) + 1][k % cols].axis("off")
    for ax in axes[-1]:
        ax.set_xlabel("frequency (GHz)")
    h, l = axes[0][0].get_legend_handles_labels()
    fig.legend(h, l, loc="upper center", bbox_to_anchor=(0.5, 0.955), ncol=len(l), fontsize=8, frameon=False)
    fig.suptitle(title + "\nerror rows: model minus EM in dB, max over 80 to 240 GHz where the EM is above -30 dB", fontsize=9.5, y=0.998)
    fig.tight_layout(rect=(0, 0, 1, 0.93))
    fig.savefig(OUT / f"pr37_{name}.png", dpi=110)
    plt.close(fig)


def core():
    fo, so = table(OLD, "sparx_core_tb_acsp_vacask", 7)
    fn, sn = table(NEW, "sparx_core_tb_acsp_vacask", 7)
    fe, se = touchstone(NEW, f"{EMD}/sparx160_core.s7p")
    paths = [(2, 0), (3, 0), (4, 0), (5, 0), (2, 1), (3, 1), (4, 1), (5, 1)]
    fig, axes = plt.subplots(2, 2, figsize=(12, 7))
    for k, (i, j) in enumerate(paths):
        c = PATH_COLORS[k % 4]
        lab = f"S{i + 1}{j + 1}"
        ax_m, ax_p = axes[0][k // 4], axes[1][k // 4]
        ax_m.plot(fe / 1e9, db(se[:, i, j]), color=c, lw=2.6, alpha=0.25)
        ax_m.plot(fo / 1e9, db(so[:, i, j]), color=c, lw=1.2, label=f"{lab} old")
        ax_m.plot(fn / 1e9, db(sn[:, i, j]), color=c, lw=1.2, ls="--", label=f"{lab} PR 37")
        dph = np.angle(sn[:, i, j] / at(fo, so, fn)[:, i, j], deg=True)
        ax_p.plot(fn / 1e9, dph, color=c, lw=1.2, label=lab)
    for col, src in ((0, "LO port P1"), (1, "RF port P2")):
        axes[0][col].set_title(f"composed core, |S| from the {src} to the detectors (wide light lines: full-core EM)", fontsize=9)
        axes[1][col].set_title(f"phase change, PR 37 minus old, from the {src}", fontsize=9)
        axes[0][col].set_ylabel("dB")
        axes[1][col].set_ylabel("degrees")
        axes[1][col].set_xlabel("frequency (GHz)")
        for r in (0, 1):
            axes[r][col].grid(True)
            axes[r][col].axvspan(150, 170, color="#bbbbbb", alpha=0.15, lw=0)
            axes[r][col].legend(fontsize=7, ncol=2, frameon=False)
    fig.suptitle("sparx_core_tb (BPF, WPD and BLC fits wired together): old fits (solid) and PR 37 fits (dashed)", fontsize=10)
    fig.tight_layout()
    fig.savefig(OUT / "pr37_core_composed.png", dpi=110)
    plt.close(fig)
    k = int(np.argmin(abs(fe - 160e9)))

    def pv(x):
        out = []
        for a, b, p in ((4, 3, 1), (5, 6, 1), (3, 4, 2), (6, 5, 2)):
            out.append((db(x[a - 1, p - 1]) - db(x[b - 1, p - 1]), np.angle(x[a - 1, p - 1] / x[b - 1, p - 1], deg=True)))
        return out
    print("\nComposed core at 160 GHz: amplitude imbalance (dB) and phase difference (deg), old / PR 37 / full-core EM")
    vo, vn, ve = pv(at(fo, so, np.array([160e9]))[0]), pv(at(fn, sn, np.array([160e9]))[0]), pv(se[k])
    for (lab, o, n_, e) in zip(("LO |S41|-|S31|", "LO |S51|-|S61|", "RF |S32|-|S42|", "RF |S62|-|S52|"), vo, vn, ve):
        print(f"  {lab}: {o[0]:.2f} / {n_[0]:.2f} / {e[0]:.2f} dB, {o[1]:.1f} / {n_[1]:.1f} / {e[1]:.1f} deg")


block("bpf", 2, "sparx160_bpf.s2p", "sparx_bpf_le: old fit (order 13) and PR 37 fit (order 17) against the raw EM data")
block("wpd", 3, "sparx160_wpd.s3p", "sparx_wpd_le: old fit on the old ports and PR 37 fit on the re-solved WPD, each against its own raw EM data")
block("blc", 4, "sparx160_blc.s4p", "sparx_blc_le: old fit (order 6) and PR 37 fit (order 8) against the raw EM data")
core()
