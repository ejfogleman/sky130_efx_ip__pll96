# Fresh-context pickup -- lock bench toggle start; 10 ps step cap; end-of-sim phase wander 0.4–0.6 ps in all modes

**Written**: 2026-11-30, superseding `pickup-2026-11-29-lock-toggle-start-tmax10p-spur.md`.
- That pickup was never committed, so it lands in `superseded/` as a new file.
- Its own predecessor, `pickup-2026-11-25-supply-temp-corners-regression-chp.md`, is also in `superseded/`. Its open items are carried in section 3.

**Repo**: sky130_efx_ip__pll96, branch `main`
**HEAD**: `301e33b` -- "Updates to loop filter and mode programming".

Commit only when the user asks, and end commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Nothing from this work is committed. The pickup moves are staged.

**Background:** `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md`.
- Tools come from `nix develop ~/nix-efx`.
- Python with numpy: `/home/ejf/Projects/sky130_efx_ip__pll96/.venv/bin/python`. System python3 has no numpy. Use `np.trapezoid`; `np.trapz` is gone.

**Terms**
- **e(n):** clk_out rising-edge times (0.9 V crossing, linearly interpolated) minus a straight-line fit t(n) = m·n + b.
- **"Phase wander":** rms of e(n) over the **last 2 µs** of the sim. This is the figure the user cares about (user, 2026-11-30).
- **Per-T_ref average:** e(n) averaged over the N edges in each reference period.
- **Periodic part:** the part of e(n) that repeats every T_ref; this is the reference spur.
- **Per-edge residual:** what remains after removing both.

## 0. Decisions settled (user) -- don't re-litigate

**Lock testbench start-up uses the toggle method** (`xschem/tb_efx_pll96_top_reg.sch`).
- VDD (all three domains), IBIAS and `chp_en` are present at t = 0.
- `divr_en` and `vco_en` switch on at `T_EN` = 50 ns, with a `T_EN_RF` = 100 ps edge.
- Every `config_<F>.inc` T_SIM was raised by 1 µs; the user accepted the cost.

**Rejected start-up variants, and why:**
- Ramping VDD and IBIAS: vc follows VDD to 1.8 V and the VCO stalls.
- Toggling chp too: the bias nodes charge slowly.
- Everything on at t = 0: the ring parks at its symmetric point (x0p/x0n ≈ 0.171 V) and starts very slowly.
- `.ic` on vc: works, but was superseded by the toggle method.
- The old bench's fast settling was an artifact. An ideal 1 µA source driving an unpowered circuit put mp1g at about −10.7 V at the operating point.

**MPCAP1 (vdd–vc_repl) in `efx_pll96_chp` is the replica-loop compensation capacitor.** Never remove it. Remove only the caps the user names (memory `chp-mpcap1-compensation.md`).

## 1. What landed (uncommitted)

**`xschem/tb_efx_pll96_top_reg.sch`:**
- `.param T_RAMP=50n` is replaced by `T_EN=50n` and `T_EN_RF=100p`.
- V_VDD_REF, V_VDD_VCO and V_VDD_DIV are DC `{VDD}`.
- V10 (divr_en) and V4 (vco_en) are `PWL(0 0 {T_EN} 0 {T_EN+T_EN_RF} {V*_EN})`.
- A start-state comment follows `.include config.inc`.
- Backups:
  - `<scratch>/sch_bak/tb_efx_pll96_top_reg.sch.2026-11-29`: the original.
  - `<scratch>/sch_bak/tb_efx_pll96_top_reg.sch.optic`: the `.ic` variant.

**`sim/tb_efx_pll96_top_reg.spice`:** re-netlisted, and both checks pass. Its `tran` line is still `tran 1n $&t_sim`, without the step cap (item 3.1).

**`sim/config_{4,5,6,8,10,12,16}.inc` and `config.inc`:** T_SIM is now 26 / 21 / 18 / 14 / 11 / 10 / 8 µs.

**`sim/top_reg_16_toggle.{raw,out}`:** the 16 MHz toggle run at base settings (git-ignored).

**Other uncommitted edits in the tree are the user's design work.** I simulated them but did not review them line by line.
- chp:
  - higher error-amp gm/Id;
  - systematic-offset fix;
  - caps on mn1g, mn1cg, mp1g and ibnp_1u;
  - Icp is 5.06 µA at b0 = 1.8 and 7.36 µA at b0 = 0.
- lpf / lpf_unit, mag, efx.tcl, the pll-filter notebook and xlsx, and the lvdig submodule pointer.

## 2. Results (tt, 27 °C, 1.8 V)

### 2.1 Numerical settings, 16 MHz, T_SIM 8 µs

All three runs use the same netlist and `.options reltol=1e-4 vntol=1e-7 abstol=1e-13`, with the default trtol (7) and default method (trap).

| | base `tran 1n $&t_sim` | tmax `tran 1n $&t_sim 0 10p` | reltol 1e-5 |
|---|---|---|---|
| wall time (threads) | 2324 s (2) | 6228 s (3) | 4348 s (3) |
| timepoints per T_ref | 1022 | 6276 | 2439 |
| step, median / max, PFD pulse on | 26 / 118 ps | 10 / 10 ps | 9.5 / 47.5 ps |
| step, median / max, rest of cycle | 43 / 301 ps | 10 / 10 ps | 13.8 / 160 ps |
| **phase wander, last 2 µs (rms)** | **22.9 ps** | **0.43 ps** | **1.17 ps** |
| per-T_ref average rms / peak-to-peak, last 2 µs | 20.7 / 107 ps | 0.38 / 1.7 ps | 0.53 / 5.5 ps |
| periodic part, k1/k2/k3 (old long window) | 3.06 / 3.32 / 3.30 ps | 0.25 / 0.19 / 0.15 ps (unresolved) | 1.09 / 0.99 / 0.15 ps |
| vc, mean of per-T_ref averages, last 32 T_ref | 876.965 mV | 875.798 mV | 876.135 mV |
| per-T_ref vc spread (std) / trend | 62 µV / +3.2 µV per T_ref | 3.9 µV / −0.03 µV per T_ref | 3.9 µV / +0.06 µV per T_ref |
| SPE, last 2 µs | 25.8 ± 4.8 ps | 24.7 ± 0.8 ps | 24.0 ± 0.7 ps |

The PFD pulse is on for 2.7 % of each cycle.

- **The 10 ps cap was chosen.** Tightening reltol refines the steps during the PFD pulse about as much as the cap does, but still allows steps up to 160 ps in the rest of the cycle.
- **Settled vc shifts with step size:** +1.17 mV in base and +0.34 mV in reltol 1e-5, relative to tmax 10 ps. Both tightened runs are flat to a few µV, so the 0.34 mV difference is a real offset.
- **My explanation, not instrumented:** the free-running VCO's phase error builds up over long steps that the local truncation-error control accepts. The loop corrects it through vc, and the step pattern repeats every T_ref, so the error shows up as a coherent reference spur.
- **Wander results are insensitive to the analysis choices.** Windows of 1 / 2 / 3 µs give tmax 0.43 / 0.43 / 0.59 ps, reltol 1.15 / 1.17 / 1.30 ps and base 26 / 23 / 25 ps. A quadratic fit gives about the same values as a linear one.

### 2.2 All seven modes with the 10 ps cap -- all LOCK pass

| F (MHz) | N | f_err | vc (V) | repl−vc (mV) | settle 1 % / 0.1 % VDD (T_ref) | SPE (ps) | **wander, last 2 µs (ps rms)** | per-T_ref average / periodic / per-edge (ps) | old base-setting run (ps rms) | wall (h) |
|---|---|---|---|---|---|---|---|---|---|---|
| 4 | 24 | −8.0e-6 | 0.8758 | −3.20 | 26 / 35 | 16.8 ± 1.6 | **0.62** | 0.48 / 0.06 / 0.39 | 19.9 | 8.3 |
| 5 | 20 | −6.0e-6 | 0.8595 | −3.01 | 35 / 47 | 12.5 ± 1.4 | **0.50** | 0.40 / 0.08 / 0.28 | 32.2 | 7.1 |
| 6 | 16 | 4.6e-6 | 0.8758 | −3.19 | 36 / 52 | 18.5 ± 1.3 | **0.64** | 0.59 / 0.07 / 0.26 | 29.6 | 7.6 |
| 8 | 12 | −9.9e-6 | 0.8758 | −3.19 | 26 / 29 | 18.5 ± 1.1 | **0.56** | 0.49 / 0.09 / 0.27 | 36.2 | 6.1 |
| 10 | 10 | −8.0e-6 | 0.8595 | −2.99 | 35 / 47 | 14.7 ± 0.9 | **0.53** | 0.49 / 0.09 / 0.18 | 28.6 | 5.2 |
| 12 | 8 | −8.2e-6 | 0.8758 | −3.18 | 40 / 55 | 19.0 ± 0.9 | **0.55** | 0.51 / 0.10 / 0.16 | 32.3 | 4.6 |
| 16 | 6 | −9.9e-6 | 0.8758 | −4.83 | 33 / 47 | 24.7 ± 0.8 | **0.43** | 0.38 / 0.07 / 0.19 | 27.9 | 1.7 |

- **Threads:** 2, 2, 1, 1, 1, 1 for the six modes run in parallel; 16 MHz was a separate run on 3 threads.
- **vc_pp** is 0.24–0.25 mV in every mode.
- **2 µs is short at low reference frequency:** only 8–12 T_ref at 4–6 MHz. The last-1 µs values agree within about 0.2 ps.
- **Spur:** the periodic part is under 0.1 ps in every mode. The old long-window k1 upper bounds were −66 to −82 dBc, with no harmonic resolved.
- **Retracted conclusions from the earlier long-window analysis (settled window chosen by a ±0.4 mV vc bound):**
  - "18–33 ps wander" and "per-edge residual rising to 3.75 ps at low F" were both the loop's settling tail.
  - The ±0.4 mV bound is about 100× the per-T_ref vc spread of a settled run.
  - Use fixed end windows, or a trend criterion on per-T_ref averages.
- **The old base-setting runs** (`lock_c1606`, old start-up) had 20–36 ps of wander. That was numerical.

### 2.3 Other findings

**SPE drop** (from about 53–114 ps to 6–38 ps): it came with the chp offset fix.
- The proposed mechanism is charge sharing of about 6 fF; unverified.
- Current mismatch accounts for under 1 ps.

**Decap ablation:** 10 MHz without the four bias caps (MPCAP1 kept) had no steady-state effect.

**VCO disable does not stop the ring.**
- Disable only drives XM6 (net3 → vdd_vco), which pulls vc to vdd through R9/R8/R7/R6.
- The ring keeps running in weak inversion, with vhi ≈ 0.93 V.

**Replica:**
- It can start in a low state (vc_repl ≈ 0) and recovers in about 1 µs.
- At vc 1.35 V, repl−vc is −27 / −38 mV because the error-amp tail is in triode.

## 3. What's still to do

1. **Ask the user:**
   - Make the 10 ps cap permanent (the `tran` line in the `s2` block of `tb_efx_pll96_top_reg.sch`, then re-netlist). The full regression takes about 8.3 h with threads split 2,2,1,1,1,1.
   - Copy the `lock_t10p` results into `sim/top_reg_<F>.{out,raw}`.
   - Commit.
2. **Convergence and cost test, offered and not run.** Is 0.43–0.64 ps the circuit or the floor left by the 10 ps step?
   - Run four 16 MHz cases for 8 µs, in parallel at 2 threads each (about 2 h): tmax 5 ps; tmax 20 ps; `.options trtol=1` alone; tmax 10 ps with reltol 1e-5.
   - Compare phase wander over the last 2 µs (`endw.py`) and settled vc (`vcavg.py`).
   - A cheaper setting that matches tmax 10 ps would shorten the regression.
3. **Design concerns for the user:**
   - VCO disable does not stop the ring.
   - The replica's low-state operating point.
   - Replica tracking at high vc.
4. **Testbench and doc follow-ups:**
   - CLAUDE.md T_SIM and start-up description (+1 µs, toggle start), and the lock-check note that the analysis window matters. Offered, not done.
   - `tb_efx_pll96_top` and `top_template` still ramp their supplies.
5. **Carried from the 11-25 pickup:**
   - ±5 % / 0–125 °C corner set: extracted VCO at ss_hh 0 °C 1.71 V and ff_ll 125 °C 1.89 V, then chp at those vc values.
   - Slow-corner VCO margin of 83 mV.
   - Loop stability at both Kvco extremes.
   - lpf TG Ron across corners.
   - One locking regression at a corner.
   - The lvdig-include gap in `netlist_check.py`.
   - Stale `sdiv_mm_reg`.
   - efx.tcl template sync.
   - capm.10 DRC.

## 4. Scratch (session-specific; may be cleared)

Root `<scratch>` = `/tmp/nix-shell.nHadnI/claude-1000/-home-ejf-Projects-sky130-efx-ip--pll96/1950bf6b-c8f0-4d1c-8c0d-d1fb988acbad/scratchpad/`

**Run directories:**
- `lock_t10p/<F>/`: 10 ps-cap runs. Each has its netlist, `config.inc`, `top_reg_<F>.out`, `tb_efx_pll96_top_reg.raw` and `time.txt`. `16/` symlinks to `numtest/tmax10p`.
  - `numcmp_<F>.txt`: the long-window tables, which include the settling tail.
- `lock_c1606/<F>/`: earlier base-setting runs with the old start-up.
- `numtest/{base,tmax10p,reltol1e5}`: the 16 MHz numerical test.
- `startup16/{ramp,toggle}`, `decap/nobias`, `en_check`.

**Analysis scripts:**
- `endw.py F N dir`: phase wander over the last 2 µs and the last 1 µs. Prints e rms, per-T_ref average rms and peak-to-peak for each window, then the periodic and per-edge rms for the 2 µs window.
  - N = edges per T_ref: 4:24, 5:20, 6:16, 8:12, 10:10, 12:8, 16:6.
- `endwander.py dirs...`: 16 MHz only; 1 / 2 / 3 µs windows, linear and quadratic fits.
- `vcavg.py dirs...`: 16 MHz only; per-T_ref vc averages over the last 32 T_ref.
- `dtwhere.py dirs...`: step-size distribution with the PFD pulse on and off.
- `numcmp.py F N dirs...`: old long-window analysis with k1–k3 harmonics and SPE. Its window criterion is too loose.
- `settle.py dir`: settling times in T_ref.
- `spe.py`, `dyn.py`, `dcap.py`, `su16.py`, `spur/`.

## 5. References

- **Prior pickups** (both in `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/`):
  - `pickup-2026-11-29-lock-toggle-start-tmax10p-spur.md`
  - `pickup-2026-11-25-supply-temp-corners-regression-chp.md`
- **Memory:** `top-reg-tmax-numerical-spur.md`, `chp-mpcap1-compensation.md`, `renetlist-before-sim.md`, `ngspice-threads-parallel.md`, `verify-process-before-claiming.md`, `no-not-x-but-y.md`.
- **Testbench:** `/home/ejf/Projects/sky130_efx_ip__pll96/xschem/tb_efx_pll96_top_reg.sch`

## 6. Recommended next-session opening move

From `/home/ejf/Projects/sky130_efx_ip__pll96`:
1. Run `git status --short`, then `pgrep -a '[n]gspice'; pgrep -xa xschem; pgrep -af '[m]agic'`.
2. Ask the user about item 1 (make the cap permanent, copy the results, commit) and item 2 (the 2 h convergence test).
3. If the convergence test runs, re-netlist first (memory `renetlist-before-sim.md`) and keep the total ngspice threads at 8 or fewer.
