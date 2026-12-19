#!/usr/bin/env python3
# Copyright (c) Eric Fogleman 2026
# SPDX-License-Identifier: Apache-2.0
"""Rank ngspice .noise contributions printed to an ngspice -o log.

The testbench prints the integrated-noise plot ("noise ... <ptspersum>"
followed by "print all") between two marker lines containing
"<plot> contributions begin" / "<plot> contributions end", e.g.
tb_efx_pll96_biasgen_noise. Each device's total (onoise_total.<dev>) is
ranked, and summed by block (first two levels of the instance path); the 1/f
share comes from the .1overf / _1overf entries.

Usage: noise_rank.py LOG PLOT... [-n TOP]    e.g. noise_rank.py biasgen_noise.out noise6 noise8
"""
import argparse
import collections
import math
import re

# per-mechanism entries (BSIM4 ".id", ".1overf", ...; bjt/resistor "_ic", "_thermal", ...)
SUFFIX = re.compile(r"(\.(1overf|id|igb|igd|igs|rbdb|rbpb|rbpd|rbps|rbsb|rd|rg|rs)"
                    r"|_(ic|ib|ibc|rb|rc|re|1overf|thermal|flicker|shot|id|rs))$")
FLICKER = (".1overf", "_1overf", "_flicker")


def rank(log, plot, top):
    text = open(log, errors="replace").read()
    m = re.search(rf"{plot} contributions begin\n(.*?)\n[^\n]*{plot} contributions end", text, re.S)
    if not m:
        raise SystemExit(f"{log}: no '{plot} contributions begin/end' block")
    block = m.group(1)
    total = float(re.search(r"^onoise_total = (\S+)", block, re.M).group(1))
    dev, flick = {}, collections.Counter()
    for m in re.finditer(r"^onoise_total[._][a-z]\.(\S+)\s*=\s*(\S+)", block, re.M):
        name, v = m.group(1), float(m.group(2))
        if not math.isfinite(v):
            continue
        if SUFFIX.search(name):
            if name.endswith(FLICKER):
                flick[SUFFIX.sub("", name)] += v * v
            continue
        dev[name] = v
    s2 = sum(v * v for v in dev.values()) or 1.0
    print(f"== {plot}: onoise_total {total:.3e} A rms (1 V/A sense: A rms); "
          f"{len(dev)} devices, 1/f {100 * sum(flick.values()) / s2:.0f}% of power")
    blocks, bflick = collections.Counter(), collections.Counter()
    for k, v in dev.items():
        key = ".".join(k.split(".")[:2])
        blocks[key] += v * v
        bflick[key] += flick.get(k, 0)
    print("  by block (rms, % of power, 1/f share):")
    for k, p in blocks.most_common(top):
        print(f"    {k:28s} {math.sqrt(p):.3e}  {100 * p / s2:5.1f}%  1/f {100 * bflick[k] / p:3.0f}%")
    print("  by device:")
    for k, v in sorted(dev.items(), key=lambda x: -x[1])[:top]:
        print(f"    {k:60s} {v:.3e}  {100 * v * v / s2:5.1f}%  1/f {100 * flick.get(k, 0) / (v * v):3.0f}%")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("log")
    ap.add_argument("plots", nargs="+")
    ap.add_argument("-n", "--top", type=int, default=12)
    a = ap.parse_args()
    for p in a.plots:
        rank(a.log, p, a.top)
