# SPDX-FileCopyrightText: 2026 The SPARX Team
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Noise figure of the SBD detector from ngspice transient noise, checked against hbnoise and compared with the VACASK transient noise.

# NGSPICE TRANSIENT NOISE OF THE SBD POWER DETECTOR.
#
# The testbench runs one LO-pumped transient with device noise per noiseseed,
# at noisescale 0.1, and one at noisescale 0.01 with the first seed. This
# script averages the output PSDs over the seeds, divides them by noisescale^2
# and compares the result with hbnoise of the VACASK NF testbench. Two
# simulators, two integrators and two noise implementations share only the
# model cards, so the script exits with an error if their mean over 1 GHz to
# 5 GHz differs by more than TOL_DB.
#
# The noise figure follows from hbnoise and the ratio of the two output noises,
#
#   F_tn = 1 + (F_hbnoise - 1) * S_tn / S_hbnoise,
#
# so both use the hbac conversion of the NF testbench. The ratio at an IF is
# taken between the means over the same band of +-20 %, because the PSD falls
# steeply. Reads data/sparx_powdet_sbd_nf<suffix>.json and, if it is there,
# the VACASK transient noise in data/sparx_powdet_sbd_tn<suffix>.json.

from rawfile import rawread
import numpy as np
import os
import re
import sys
import json
import matplotlib
# Agg unless SHOW_PLOTS=1, as in the other plot scripts.
SHOW_PLOTS = os.environ.get('SHOW_PLOTS', '0') == '1'
if not SHOW_PLOTS:
    matplotlib.use('Agg')
import matplotlib.pyplot as plt

TB = 'sparx_powdet_sbd_tb_tn_ngspice'
VARIANT = os.environ.get('POWDET_VARIANT', '').strip()
SUFFIX = f'_{VARIANT}' if VARIANT else ''
PLOT_DIR = os.path.dirname(os.path.abspath(__file__))
SIM_DIR = os.path.join(os.path.dirname(PLOT_DIR), 'simulations', VARIANT)
FIG_DIR = os.path.join(PLOT_DIR, 'figures')
DATA_DIR = os.path.join(PLOT_DIR, 'data')
NF_FILE = os.path.join(DATA_DIR, f'sparx_powdet_sbd_nf{SUFFIX}.json')
TN_FILE = os.path.join(DATA_DIR, f'sparx_powdet_sbd_tn{SUFFIX}.json')
DISCARD_FRAC = 0.1       # drop this fraction of the record (op to tran settling)
DF_TARGET = 100e6        # Welch frequency resolution, sets the segment length
BAND = 0.2               # relative half width of the band around a reported IF
REPORT_F = (5e8, 1e9, 2e9, 3e9)
CHECK_F = (1e9, 5e9)
# The mean of four seeds scatters by about 0.15 dB. At the default gmin of
# 1e-12 hbnoise reads 1 dB low and ngspice 0.24 dB high, and the check fails.
TOL_DB = 0.5


def db(x):
    return 10.0 * np.log10(x)


def welch(t, v):
    """One-sided PSD of an unevenly sampled transient, Hann window, as in the VACASK TN script."""
    keep = t >= t[0] + DISCARD_FRAC * (t[-1] - t[0])
    t, v = t[keep], v[keep]
    t_u = np.linspace(t[0], t[-1], t.size)
    v_u = np.interp(t_u, t, v)
    fs = (t.size - 1) / (t_u[-1] - t_u[0])
    nper = 1 << int(round(np.log2(fs / DF_TARGET)))
    win = np.hanning(nper)
    acc, n = np.zeros(nper // 2 + 1), 0
    for s in range(0, v_u.size - nper + 1, nper // 2):
        seg = v_u[s:s + nper]
        acc += np.abs(np.fft.rfft((seg - seg.mean()) * win)) ** 2
        n += 1
    psd = acc / n / (fs * np.sum(win ** 2))
    psd[1:-1] *= 2.0
    return np.fft.rfftfreq(nper, 1.0 / fs), psd


# --- transients, one rawfile per run ------------------------------------------
netlist_file = os.path.join(SIM_DIR, TB + '.spice')
with open(netlist_file, encoding='utf-8') as fh:
    netlist = fh.read()
trans = re.findall(r'^\s*tran\b[^\n]*?noiseseed=(\S+)\s+noisescale=([\d.eE+\-]+)', netlist, re.M)
seeds = re.search(r'^\s*foreach\s+seed\s+([^\n]+)', netlist, re.M).group(1).split()
NS = next(float(ns) for seed, ns in trans if seed == '$seed')
SEED_LIN, NS_LIN = next((seed, float(ns)) for seed, ns in trans if seed != '$seed')
if SEED_LIN not in seeds:
    sys.exit(f'The run at noisescale {NS_LIN:g} uses seed {SEED_LIN}, it needs a seed of the foreach loop.')
if not os.path.isfile(NF_FILE):
    sys.exit(f'{NF_FILE} is missing. Run the NF testbench first: make sim-xschem TB=sparx_powdet_sbd_tb_nf_vacask'
             + (f' VARIANT={VARIANT}' if VARIANT else ''))


def load(name):
    path = os.path.join(SIM_DIR, f'powdet_tn_ngspice_{name}.raw')
    if not os.path.isfile(path) or os.path.getmtime(path) < os.path.getmtime(netlist_file):
        sys.exit(f'{path} was not written by this run. The testbench needs ngspice 48 or later, older '
                 'versions stop with "unknown parameter on .tran".')
    r = rawread(path).get()
    return welch(np.real(r['time']), np.real(r['v(out)' if 'v(out)' in r.names else 'out']))


f, _ = first = load(f'seed{seeds[0]}')
runs = np.vstack([np.interp(f, *(first if s == seeds[0] else load(f'seed{s}'))) for s in seeds]) / NS ** 2
s_lin = np.interp(f, *load('lin')) / NS_LIN ** 2
s_tn = runs.mean(axis=0)

# --- references from the VACASK testbenches -----------------------------------
with open(NF_FILE, encoding='utf-8') as fh:
    nf = json.load(fh)
f_nf = np.asarray(nf['f_Hz'])
nf_hb, nf_q = np.asarray(nf['nf_dsb_dB']), np.asarray(nf['nf_dsb_quiescent_dB'])
g_sum = np.asarray(nf['g_usb_V2_per_W']) + np.asarray(nf['g_lsb_V2_per_W'])
shooting = nf.get('shooting_check')
nf_pn = (db(1.0 + np.asarray(shooting['s_out_pnoise_V2_per_Hz']) / (g_sum * 1.380649e-23 * nf['t0_K']))
         if shooting else None)
s_hb = np.exp(np.interp(np.log(np.maximum(f, f[1])), np.log(f_nf), np.log(nf['s_out_pumped_V2_per_Hz'])))
vacask_tn = {}
if os.path.isfile(TN_FILE):
    with open(TN_FILE, encoding='utf-8') as fh:
        vacask_tn = {r['f_Hz']: r['nf_dsb_transient_dB'] for r in json.load(fh)['rows']
                     if 'nf_dsb_transient_dB' in r}


def nf_from_ratio(ratio, f0):
    return db(1.0 + (10 ** (np.interp(f0, f_nf, nf_hb) / 10) - 1.0) * ratio)


def std_err(x):
    """Standard error of the mean over the seeds, in dB."""
    return float(10 / np.log(10) * np.std(x, ddof=1) / np.sqrt(len(x)) / np.mean(x))


rows = []
for f0 in REPORT_F:
    m = (f > (1 - BAND) * f0) & (f < (1 + BAND) * f0)
    ratio = runs[:, m].mean(axis=1) / s_hb[m].mean()
    rows.append({'f_Hz': f0, 'nf_dsb_ngspice_dB': float(nf_from_ratio(ratio.mean(), f0)),
                 'nf_dsb_seeds_dB': [float(nf_from_ratio(r, f0)) for r in ratio],
                 'nf_dsb_hbnoise_dB': float(np.interp(f0, f_nf, nf_hb)),
                 'nf_dsb_pnoise_dB': float(np.interp(f0, f_nf, nf_pn)) if shooting else None,
                 'nf_dsb_quiescent_dB': float(np.interp(f0, f_nf, nf_q)),
                 'nf_dsb_vacask_transient_dB': vacask_tn.get(f0)})
m = (f >= CHECK_F[0]) & (f <= CHECK_F[1])
ratio = (runs[:, m] / s_hb[m]).mean(axis=1)
offset, offset_err = float(db(ratio.mean())), std_err(ratio)
linearity = float(db(np.mean(s_lin[m] / runs[seeds.index(SEED_LIN)][m])))

print(f'Variant    : {VARIANT or "as fabricated"}, {len(seeds)} seeds at noisescale {NS:g}')
print(f'\n{"f [GHz]":>8} {"ngspice TN":>10} {"single seeds":>16} {"hbnoise":>8} {"pnoise":>7} {"dc op.":>7} {"VACASK TN":>10}   NF_DSB in dB')
for r in rows:
    print(f'{r["f_Hz"]/1e9:8.1f} {r["nf_dsb_ngspice_dB"]:10.2f} {min(r["nf_dsb_seeds_dB"]):7.2f} to {max(r["nf_dsb_seeds_dB"]):5.2f} '
          f'{r["nf_dsb_hbnoise_dB"]:8.2f} '
          + ' '.join(f'{r[k]:{w}.2f}' if r[k] is not None else ' ' * (w - 1) + '-' for k, w in
                     (('nf_dsb_pnoise_dB', 7), ('nf_dsb_quiescent_dB', 7), ('nf_dsb_vacask_transient_dB', 10))))
print(f'\nOutput noise, ngspice transient over hbnoise, mean from {CHECK_F[0]/1e9:g} to {CHECK_F[1]/1e9:g} GHz: '
      f'{offset:+.2f} +- {offset_err:.2f} dB')
print(f'noisescale {NS_LIN:g} over {NS:g}, same seed: {linearity:+.3f} dB (0 dB if linear)')

# --- figure ---------------------------------------------------------------------
fig, (ax, ax_d) = plt.subplots(2, 1, figsize=(8, 8), sharex=True, constrained_layout=True,
                               gridspec_kw={'height_ratios': [2, 1]})
fig.suptitle(f'SBD Power Detector {VARIANT} - Noise Figure from ngspice Transient Noise '
             f'(LO {db(nf["p_lo_avail_W"]/1e-3):.1f} dBm)')
c = (f >= 2 * f[1]) & (f <= f_nf[-1])
f_r = np.array(REPORT_F)
hb_r = np.array([r['nf_dsb_hbnoise_dB'] for r in rows])
ng_r = np.array([r['nf_dsb_ngspice_dB'] for r in rows])
f_va = np.array(sorted(vacask_tn))
va = np.array([vacask_tn[x] for x in f_va])
ax.semilogx(f_nf, nf_hb, 'k', lw=2, label='hbnoise (VACASK), LO on')
if shooting:
    ax.semilogx(f_nf, nf_pn, 'o', color='k', mfc='none', ms=4, label='pnoise (VACASK), LO on')
ax.semilogx(f_nf, nf_q, 'k--', lw=1.5, label='small-signal noise at the dc operating point (VACASK), LO off')
ax.semilogx(f[c], nf_from_ratio(s_tn[c] / s_hb[c], f[c]), color='tab:orange', lw=1, alpha=0.7,
            label=f'transient noise (ngspice), mean of {len(seeds)} seeds, LO on')
ax.semilogx(f_r, ng_r, 's', color='tab:orange', label='transient noise (ngspice), band mean')
if vacask_tn:
    ax.semilogx(f_va, va, 'o', color='tab:blue', label='transient noise (VACASK), band mean, one seed')
in_x = f_nf >= f[c][0]
ax.set_ylim(nf_q[in_x].min() - 2, nf_hb[in_x].max() + 2)
ax.set_xlim(f[c][0], f_nf[-1])
ax.set_ylabel('NF$_{DSB}$ (dB)')
ax.legend(fontsize=8)
ax.grid(True, which='both')
ax_d.axhline(0, color='k', lw=2)
ax_d.semilogx(f_r, ng_r - hb_r, 's', color='tab:orange', label=f'ngspice, mean of {len(seeds)} seeds')
for k in range(len(seeds)):
    ax_d.semilogx(f_r, [r['nf_dsb_seeds_dB'][k] for r in rows] - hb_r, '.', color='tab:orange', alpha=0.5,
                  label='ngspice, single seeds' if k == 0 else None)
if vacask_tn:
    ax_d.semilogx(f_va, va - np.interp(f_va, f_nf, nf_hb), 'o', color='tab:blue', label='VACASK, one seed')
ax_d.set_xlabel('IF frequency (Hz)')
ax_d.set_ylabel('NF $-$ NF$_{hbnoise}$ (dB)')
ax_d.legend(fontsize=8)
ax_d.grid(True, which='both')
os.makedirs(FIG_DIR, exist_ok=True)
fig_file = os.path.join(FIG_DIR, f'sparx_powdet_sbd_tn_ngspice{SUFFIX}.png')
fig.savefig(fig_file, dpi=150)

# --- data -------------------------------------------------------------------------
os.makedirs(DATA_DIR, exist_ok=True)
json_file = os.path.join(DATA_DIR, f'sparx_powdet_sbd_tn_ngspice{SUFFIX}.json')
with open(json_file, 'w', encoding='utf-8') as fh:
    json.dump({'variant': VARIANT or 'm1', 'noisescale': NS, 'seeds': len(seeds), 'rows': rows,
               'over_hbnoise_1_to_5_GHz_dB': offset, 'over_hbnoise_std_err_dB': offset_err,
               'noisescale_linearity_dB': linearity, 'source': TB}, fh, indent=2)
csv_file = os.path.join(DATA_DIR, f'sparx_powdet_sbd_tn_ngspice{SUFFIX}.csv')
np.savetxt(csv_file, np.column_stack((f[c], np.sqrt(s_tn[c]), nf_from_ratio(s_tn[c] / s_hb[c], f[c]))),
           delimiter=',', comments='', fmt='%.6e', header='f_hz,asd_v,nf_dsb_db')
print(f'\nWrote {fig_file}\nWrote {json_file}\nWrote {csv_file}')
if SHOW_PLOTS:
    plt.show()
if abs(offset) > TOL_DB:
    sys.exit(f'ngspice transient noise differs from hbnoise by {offset:+.2f} dB, more than {TOL_DB} dB')
