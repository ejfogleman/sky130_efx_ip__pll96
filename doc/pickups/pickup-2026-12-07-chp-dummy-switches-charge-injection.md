# Fresh-context pickup -- charge-pump switch charge injection found to dominate the 16 MHz reference spur; user added half-size dummy switches (chp schematic, uncommitted); bench and 16 MHz tt lock pass; loop stability re-checked with the PEX Kvco (R2 ×~1.17 proposed, notebook cell added)

**Written**: 2026-12-07 19:20, updated 19:55 (§2.6 loop stability, notebook cell), superseding `pickup-2026-12-07-pex-lock-regression-supply-budgets.md` (now in `superseded/`; its §2 PEX lock-regression and VCO corner tables still hold for everything except `chp`, and its §3 open items are carried into §3 below).
**Repo**: sky130_efx_ip__pll96, branch `main`.
**HEAD**: `e8d13ac` -- "VCO layout and extraction w/ 5-stg ring and new ls4". Everything below is uncommitted.

Commit only when the user asks; end commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

**Background:** `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md` covers tools, `make`, LVS/PEX and the regression flow. Tools come from `nix develop ~/nix-efx`. The user makes schematic and layout edits; I do netlists, sims, analysis and docs.

**Terms:** `chp` = charge pump (`xschem/efx_pll96_chp.sch`). Main switches MP10 (gate `p_b`, up) and MN10 (gate `n`, down) connect the cascoded sources (nodes `mp1cd`, `mn1cd`) to `vc`; replica switches MP11 (gate `p`) and MN11 (gate `n_b`) steer the same currents to `vc_repl` when idle. A replica amplifier (MP21P gate `vc_repl`, MP21N gate `vc2`) servos `vc_repl` to `vc2`. In the top cell `p/p_b` = `qclk/qclk_b`, `n/n_b` = `qref/qref_b` (PFD outputs). `lpf`: `vc` has the small cap C1 (~2 pF, estimate), `vc2` the large cap; total 20.2 pF at tt with `lpf_csc=0`, `lpf_rsc=01` (16 MHz setting).

## 0. Decisions settled (user) -- don't re-litigate

- Everything in §0 of the superseded 12-07 pickup still holds.
- **Dummy switches: half-size, unit-matched.** One W=0.54/L=0.15 dummy per switch, drain=source tied to the switch's output node, gate driven by the complementary signal: XMP10D (vc, gate p), XMN10D (vc, gate n_b), XMP11D (vc_repl, gate p_b), XMN11D (vc_repl, gate n). Switches changed to nf=2 (W=1.08 total, 0.54 per finger) so each dummy is the same unit device as a switch finger.
- **Do not fine-tune the dummy width to the model optimum** (sims put zero step at 0.58 µm tt, 0.63 µm ss_hh). The user's point: that relies on model accuracy. sky130 FET models use `xpart = 0` (fixed 40/60 quasi-static channel-charge split) and constant `cgdo/cgso`, so the split of switch charge is a model assumption. Unit-device matching is the robust choice.
- **Floating-diffusion full-size dummy rejected** (my analysis, user didn't pursue): same overlap edge as the half-size tied dummy, but takes ~all channel charge from vc, over-cancelling; plus a floating node that drifts with leakage and a `netlist_check.py` single-terminal flag.

## 1. What changed this session (uncommitted)

- **`xschem/efx_pll96_chp.sch` (user, saved 16:29):** the four dummies above; MP10/MN10/MP11/MN11 nf 1 → 2.
- **`sim/tb_efx_pll96_chp.spice`, `sim/tb_efx_pll96_top_reg.spice` (me):** re-netlisted after that edit (top_reg at ~18:50). The `git diff` of each is only the chp changes (20 lines). Other top-level netlists (`tb_efx_pll96_top`, `top_template`) were NOT re-netlisted.
- **`sim/top_reg_16_dum.{out,raw}`, `sim/lpft_tt.raw`** (git-ignored): §2.4 lock run; copy of the tt loop-filter bench run for the user to view.
- `sim/config.inc` is again an exact copy of `config_16.inc` (its committed state).
- **`doc/pll-filter/pll-filter.ipynb` (me, at the user's request):** two cells added after the Bode-plot cell: markdown "Post-layout check: R2 sweep with the extracted Kvco" and a self-contained numpy/matplotlib cell (inputs `kvco_Hz_per_V`, `modes`, `r_scales`; prints f_ug/PM per mode × corner × R2 scale, worst PM per scale, PM-vs-R2 plot). Saved unexecuted; existing cells and outputs untouched. A full `jupyter nbconvert --execute` of a copy ran clean.

## 2. Current state / results

All bench work used scratch decks derived from `sim/tb_efx_pll96_chp.spice`, single-threaded ngspice with `sim/.spiceinit` copied in. Corner set: tt/27 °C/1.8 V, `ss_hh`/0 °C/1.71 V, `ff_ll`/125 °C/1.89 V, with `vc` at the PEX lock value for each (0.803 / 0.519 / 1.182 V, from `top_reg_pex_16*`).

### 2.1 Operating points (DC, bench defaults)

- **Bench gotcha:** `tb_efx_pll96_chp` defaults `chp_b = 101` (VB2=VB0=1.8); the 16 MHz config uses `chp_b = 100`. The OP results below are at 101; the transients in §2.2–2.3 use 100.
- Idle state (p=0, p_b=1.8, n=0, n_b=1.8; replica on), VDS − vdsat margin of the current sources: tt MP1 +51 mV, MN1 +85 mV; ss_hh +53 / +75 mV; **ff_ll MP1 +17 mV** (tightest), MN1 +105 mV. Cascodes have 0.23–0.68 V to spare.
- **ff_ll: MN11/MN10 (NMOS switches) only 33 mV above Vth** (source at mn1cd ≈ 1.05 V, body effect). Sets the upper vc limit.
- Replica offset vc_repl − vc in idle: +0.3 mV tt, +2.2 mV ss_hh, −5.5 mV ff_ll.
- ngspice gotcha: `@m.xchp.xmp1[0]...[vds]` fails (brackets in instance names); use `show m : vds vdsat vgs vth id`.

### 2.2 Net charge per zero-phase-error cycle (charge pump into the real loop filter)

Method (user's suggestion, works): charge pump drives the schematic `lpf` (16 MHz settings), pre-biased to vc through 10 MΩ (1 GΩ let 8–103 mV of lpf leakage offset the bias); zero-phase up/down pulses with PEX PFD timing (tt 1.785 ns, ss_hh 2.511 ns, ff_ll 1.376 ns; q_b lags q by 20–32 ps); Q per period = C_lpf (AC at 1 kHz: 20.2 / 21.5 / 18.8 pF) × ramp of vc2 per period, minus the 10 MΩ bias-current change. vc_repl converges within ~5 periods.

- **Integrating i(vc source) directly is not usable:** edge spikes of ±20 µA make gross charge 5–12 fC per period vs ~0.05 fC net; left/right/trapezoid rules disagreed by ±70–125 aC and ngspice `meas integ` gave a different answer again.

| corner | no dummies | half-size dummies on vc only | **new chp (user schematic)** |
|---|---|---|---|
| tt | 104 aC | 105 | **105** |
| ss_hh | 68 | 69 | **44** |
| ff_ll | 32 | 32 | **25** |

Positive = net charge into vc (up exceeds down). Dummies don't change net charge on vc (their charge returns at the opposite edge); the ss/ff reduction in the new chp likely comes from the replica-side dummies (inference).

### 2.3 Charge-injection step on vc and spur estimate

- During each overlap, vc steps at turn-on by **+219 µV (tt), +283 µV (ss_hh), −79 µV (ff_ll)**, stays flat (up/down DC currents match), and returns at turn-off. That step, held for the 1.4–2.5 ns pulse, dominated the 16 MHz ripple. It is the up/down mismatch of switch transients (feedthrough + channel charge + the 21 ps p/p_b skew); runs can't separate them.
- **The unlocked bench has a tail artifact:** the net charge left after each pulse decays from vc into vc2 over ~50 ns and gives 13–16 µV of 16 MHz ripple in every variant. In lock the static-phase-offset pulse cancels it, so the 16 MHz content of the pulse window is the better spur estimate.

Pulse-window 16 MHz ripple on vc → spur (Kvco 226 MHz/V from the notebook; **the PEX Kvco at 96 MHz is −179 MHz/V tt, −115 ss_hh, −191 ff_ll, superseded pickup §2.2: tt spurs ~2 dB lower than listed**):

| corner | no dummies | half (vc only) | full (vc only) | **new chp** |
|---|---|---|---|---|
| tt plateau step | +219 µV | +24 | −190 | **+20** |
| tt ripple / spur | 11.9 µV / −81.5 dBc | 1.7 / −98.5 | 9.7 / −83.3 | **1.6 / −99** |
| ss_hh step | +283 | +42 | −205 | **+36** |
| ss_hh ripple / spur | 20.1 / −76.9 | 2.1 / −96.8 | 16.5 / −78.7 | **2.0 / −97** |
| ff_ll step | −79 | −62 | −74 | **−79** |
| ff_ll ripple / spur | 2.2 / −96.1 | 1.2 / −101.2 | 1.4 / −100.2 | **2.0 / −97** |

- At ff_ll the step doesn't respond to dummies: a different mechanism, plausibly the weakly-on MN11 replica switch letting mn1cd move at changeover (unverified).
- Estimated loop-filter leakage at ff_ll / 125 °C is ~100 pA (from the 1 GΩ bias offset): ~6 fC per period, a sawtooth that may give a spur near −68 dBc, far above the charge-pump contributions. The PEX ff_ll lock run's 673 ps static phase offset fits this. Inference, not simulated.

### 2.4 16 MHz lock, tt, schematic, new chp

`sim/top_reg_16_dum.{out,raw}`, default `tran 1n`, 28 min. Baseline `sim/top_reg_16.{out,raw}` is the 12-04 run (before the 12-07 VCO commit, so supply currents differ for that reason).

| | 12-04 baseline | new chp |
|---|---|---|
| LOCK | pass | **pass** (f_err +1.7e-4) |
| vc | 0.9040 V | 0.9041 V (0.502 VDD) |
| static phase offset (qref leads qclk) | 29.7 ± 13.0 ps | 28.3 ± 13.6 ps |
| PFD pulse widths qclk/qref | 1.655 / 1.686 ns | same |

- vc_pp / vc_repl_pp (343→397 / 735→904 µV) are not meaningful at default tmax: it creates numerical reference-spur wander (memory `top-reg-tmax-numerical-spur.md`).

```
grep LOCK /home/ejf/Projects/sky130_efx_ip__pll96/sim/top_reg_16_dum.out   # LOCK pass N= 6 R= 1 ... vc= 0.904064
git -C /home/ejf/Projects/sky130_efx_ip__pll96 diff --stat                  # chp.sch + the two re-netlisted sim/*.spice
```

### 2.6 Loop bandwidth and phase margin with the PEX Kvco (analysis, no sim)

Continuous-time loop model as in the notebook: H·G = (Icp/2π)·Zf·(2π·Kvco/s)/N, Zf = C1 ∥ (R2 + C2). Per-mode settings (README table, `config_<F>.inc`, `pll-filter.xlsx` sheet `Sheet1_2`): 4–6 MHz Icp 5 µA (chp_b 101), C1/C2 4/36 pF (csc 1), R2 41 kΩ (rsc 00); 8–12 MHz 5 µA, 2/18 pF, 41 kΩ; 16 MHz 7.5 µA (chp_b 100), 2/18 pF, 27.3 kΩ (rsc 01, 4 of 6 units). Icp from the bias mirror: 15 output units over input units b0=1, b1=1.5, b2=2 (×1 µA).

- **As built (R2 ×1.0):** f_ug drops 18 % at tt (179 MHz/V), 13 % at ff_ll (191), ~30 % at ss_hh (115) vs the notebook (226); f_ug/F_ref 1/16–1/26. PM 53–55° at tt/ff_ll; **worst 48.2° at ss_hh in the 4 and 8 MHz modes** (highest N per cap setting).
- **Option A, full re-centre on tt** (notebook equations, k = 179/226): C1, C2 ×0.792 (3.17/28.5 pF, 1.58/14.3 pF), R2 ×1.263 (51.8 kΩ; 34.5 kΩ at 16 MHz). Restores design f_ug at tt; worst PM 51.1° (ss_hh). Smaller C1 raises the injection step ~2 dB.
- **Option B, Icp only:** chp_b 101→011 (6 µA) for 4–12 MHz, 100→010 (10 µA) for 16 MHz; within ~5 % of target. Codes derived from the mirror units, not simulated. Costs: MP1 vdsat +10–15 % (ff_ll MP1 margin was 17 mV: likely triode), supply +1–2.5 µA.
- **Option C, R2 only (user's idea: move the lead peak down to the new crossover):** above the zero loop gain ∝ R2, so raising R2 lifts f_ug and lowers the peak (√10 × f_z). 4/8 MHz want ×1.26, 6/12 MHz are centred at ×1.0, so one scale is a compromise. Worst PM over all modes/corners by R2 scale: ×1.0 48.2°, ×1.1 50.6°, **×7/6 51.9°**, ×1.2 52.4°, ×1.26 52.7°, ×1.3 52.1°, ×1.4 50.5°. **Proposed: add a 7th identical resistor unit** (47.8 kΩ for rsc 00) and move the 16 MHz tap to 5 of 7 (34.2 kΩ, ×1.25); keeps caps, Icp and unit matching; tt f_ug within ~7 % of design. Not decided by the user yet.
- Not included: high-poly R and cap corner spread (`_hh` raises R, helps ss_hh PM), parasitic C on vc (VCO tail gates, chp) adding to the 2 pF C1, Kvco at 100 MHz for the 5/10 MHz modes, csc=1 capacitance not measured (csc=0 measured 20.2 pF tt, matches 2+18 pF nominal).

### 2.5 Scratch (a reboot clears it)

`/tmp/nix-shell.sejvHP/claude-1000/s/538979134768/scratchpad/`:
- `chp_op/op5.spice` (idle OP, tt), `op_ss_hh.spice`, `op_ff_ll.spice`.
- `chp_op/lpft_<corner>.spice` (no dummies), `lpft_dh_*` (half), `lpft_df_*` (full), `lpft_new_*` (user's new chp), each with `.raw`; `lpfc_<corner>.spice` (lpf capacitance by AC); `lpf.sub` (lpf subckt from the top_reg netlist).
- `chp_op/tran_<corner>.spice`: the superseded ideal-vc-source runs (chp_b = 101, unreliable post-processed charge).
- `scripts/`: `qper.py` (raw reader), `pfdw.py` (PFD pulse widths/edges from a top_reg raw), `mktran.py`, `mklpf.py` (deck generators), `cmp.py` (net charge, step, ripple, spur table), `prof.py` (vc deviation profile per variant), `spo.py` (static phase offset). Run with `/home/ejf/Projects/sky130_efx_ip__pll96/.venv/bin/python`.

## 3. What's still to do

1. **Spur in lock with tmax 10p**, new chp vs no-dummy chp, both on the current VCO, 16 MHz tt: the real measurement of §2.3 including PFD skew and leakage. Two long runs; ask first.
2. **Full 7-mode lock regression** with the new chp (`./top_reg.sh`): the chp change affects every mode. Re-netlist right before; ask first.
3. **chp layout:** add the four dummies and nf=2 switches; then LVS/PEX, and a PEX lock regression including chp (superseded pickup §3 item 2).
4. **ff_ll mechanisms** (optional): isolate the down-side replica (MN11 at 33 mV overdrive) as the source of the −79 µV step; check MP1's 17 mV saturation margin; lpf leakage at 125 °C as a spur source.
5. **Loop filter re-centre decision (§2.6):** user to choose R2-only (7-unit string, preferred by my analysis), full R/C resize, or Icp change; then update the README programming table/`config_<F>.inc` if bits change, the lpf schematic, and check with a lock transient at ss_hh in the 4 MHz mode (worst PM today). Also redo the §2.3 spur numbers with Kvco 179 MHz/V (~2 dB lower at tt).
6. **Carried from the superseded pickup §3:** total-current margin (199 vs 210 µA), slow-corner VCO headroom, metal2 DRC in the VCO area, ls4 stage-3 robustness on PEX, corner PEX regression, supply pushing/jitter, lock time, unused-cell cleanup, `lpf` LVS pins, dirty lvdig submodule, `doc/pll96_diagram.png`, `mag/tapvpwrvgnd_1.mag`.

Ask before any simulation (memory `run-only-what-asked.md`); re-netlist and check open editors right before any regression (memory `renetlist-before-sim.md`).

## 4. Gotchas

- xschem has been open on `tb_efx_pll96_chp.sch` (pid 357005) all session; netlists were made from the saved files.
- Running 6 ngspice decks at once took ~42 min each vs ~19 min for 3.
- The first corner transients with `tmax 10p` over 5 µs ran ~28 steps/s and would have taken hours; `tran 10p <tstop> 0 100p` with PULSE breakpoints is adequate (~19 min for 3 µs).

## 5. References

- Prior pickup: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-07-pex-lock-regression-supply-budgets.md` (PEX 7-mode regression, VCO corner and Kvco tables)
- Loop-filter design: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pll-filter/pll-filter.ipynb` (Kvco 226 MHz/V, Icp 5 µA, C2/C1 = 9; last two cells: post-layout R2 sweep) and `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pll-filter/pll-filter.xlsx` (per-mode values, sheet `Sheet1_2`)
- Memory: `chp-bench-replica-floating.md`, `chp-mpcap1-compensation.md`, `top-reg-tmax-numerical-spur.md`, `vco-corner-choice.md`, `run-only-what-asked.md`, `renetlist-before-sim.md`, `chp-charge-measurement.md`, `model-accuracy-no-fine-tuning.md`

## 6. Recommended next-session opening move

Run `git status --short`, `pgrep -a '[x]schem'; pgrep -a '[m]agic'`, and `ls -lt xschem/*.sch | head -3`; if `efx_pll96_chp.sch` is newer than 16:29 on 12-07, §2 no longer matches the design. Then ask the user whether to commit the chp schematic, the two re-netlisted testbenches, the notebook and the pickups, and which comes next: the loop-filter re-centre choice (§3 item 5), the tmax-10p lock spur A/B (§3 item 1), the 7-mode regression (§3 item 2), or chp layout (§3 item 3). Ask before launching any simulation.
