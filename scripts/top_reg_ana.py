#!/usr/bin/env python3
"""Summarize tb_efx_pll96_top_reg runs: LOCK line, vc ripple, PFD up/down widths, vc settling.

usage (from sim/):  python3 ../scripts/top_reg_ana.py top_reg_16_4b_ff_ll [top_reg_8 ...]

Each argument is a run's base name or path: <base>.out and <base>.raw (the names top_reg.sh
writes), or a directory holding top_reg.out and tb_efx_pll96_top_reg.raw. Needs numpy only.

All measurements use the last 2 us of the transient, like the testbench's .meas lines:
  ripple   peak-to-peak of xpll.vc within each divided-reference period (xpll.clk_ref rising edges)
  up, dn   mean high width of the PFD outputs at VDD/2; K_vco < 0, so up = xpll.qclk, dn = xpll.qref
  vc-vc2   mean difference across the loop-filter resistor
  settle   last time |vc - final| exceeds 10 mV and 2 mV, in us and in T_REF
           (T_REF = N/(R*f_tgt) from the LOCK line); includes the start-up slew
"""
import os
import re
import sys

import numpy as np


def read_raw(fn):
    """Read an ngspice binary raw file (real data) into {name: array}."""
    with open(fn, 'rb') as f:
        data = f.read()
    i = data.index(b'Binary:\n') + len(b'Binary:\n')
    hdr = data[:i].decode('latin-1').splitlines()
    nv = int(next(l for l in hdr if l.startswith('No. Variables')).split(':')[1])
    npnt = int(next(l for l in hdr if l.startswith('No. Points')).split(':')[1])
    k = hdr.index('Variables:')
    names = [hdr[k + 1 + j].split()[1].lower() for j in range(nv)]
    arr = np.frombuffer(data[i:i + 8 * nv * npnt], dtype='<f8').reshape(npnt, nv)
    return {n: arr[:, j] for j, n in enumerate(names)}


def get(d, name):
    for k in (name, f'v({name})'):
        if k in d:
            return d[k]
    raise KeyError(name)


def pulses(t, v, th):
    """(rise time, width) of each high pulse of v, with linearly interpolated crossings."""
    hi = v > th
    e = np.flatnonzero(hi[1:] != hi[:-1])
    x = t[e] + (th - v[e]) * (t[e + 1] - t[e]) / (v[e + 1] - v[e])
    rising = ~hi[e]
    rises, falls = x[rising], x[~rising]
    out = []
    for r in rises:
        j = np.searchsorted(falls, r)
        if j < len(falls):
            out.append((r, falls[j] - r))
    return np.array(out).reshape(-1, 2)


def files(arg):
    if os.path.isdir(arg):
        return os.path.join(arg, 'top_reg.out'), os.path.join(arg, 'tb_efx_pll96_top_reg.raw')
    base = re.sub(r'\.(out|raw)$', '', arg)
    return base + '.out', base + '.raw'


def analyze(arg):
    fout, fraw = files(arg)
    lock = next((l.strip() for l in open(fout) if l.startswith('LOCK')), None)
    if lock is None:
        raise ValueError(f'no LOCK line in {fout}')
    kv = dict(re.findall(r'(\w+)=\s*(\S+)', lock))
    t_ref = float(kv['N']) / (float(kv['R']) * float(kv['f_tgt']))

    d = read_raw(fraw)
    t = d['time']
    t0 = t[-1] - 2e-6
    m = t > t0
    vc, vc2 = get(d, 'xpll.vc'), get(d, 'xpll.vc2')
    th = np.max(get(d, 'clk')) / 2

    ref = pulses(t, get(d, 'xpll.clk_ref'), th)[:, 0]
    ref = ref[ref > t0]
    rip = np.array([np.ptp(vc[(t >= a) & (t < b)]) for a, b in zip(ref[:-1], ref[1:])])

    up = pulses(t, get(d, 'xpll.qclk'), th)
    dn = pulses(t, get(d, 'xpll.qref'), th)
    up = up[up[:, 0] > t0, 1].mean()
    dn = dn[dn[:, 0] > t0, 1].mean()

    vfin = vc[m].mean()
    settle = []
    for tol in (10e-3, 2e-3):
        bad = np.flatnonzero(np.abs(vc - vfin) > tol)
        ts = t[bad[-1] + 1] if len(bad) else t[0]
        settle.append(f'{1e6 * ts:.2f} us = {ts / t_ref:.0f} T_REF')

    print(f'{arg}: {lock}')
    print(f'  vc={vfin:.5f} V  vc-vc2={1e3 * (vc[m] - vc2[m]).mean():+.3f} mV  '
          f'ripple/cycle={1e3 * rip.mean():.3f} mV (max {1e3 * rip.max():.3f})')
    print(f'  up={1e12 * up:.0f} ps  dn={1e12 * dn:.0f} ps  up-dn={1e12 * (up - dn):+.0f} ps  '
          f'settle 10 mV: {settle[0]}  2 mV: {settle[1]}')


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    status = 0
    for arg in sys.argv[1:]:
        try:
            analyze(arg)
        except Exception as e:  # keep going over the other runs
            print(f'{arg}: ERROR {e!r}')
            status = 1
    sys.exit(status)


if __name__ == '__main__':
    main()
