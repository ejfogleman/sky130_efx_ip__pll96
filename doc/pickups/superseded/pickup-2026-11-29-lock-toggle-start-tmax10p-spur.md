# Fresh-context pickup -- lock testbench toggle start, 10 ps step cap, reference-spur analysis

**Written**: 2026-11-29, superseding `pickup-2026-11-25-supply-temp-corners-regression-chp.md` (moved to `superseded/`; its open items are carried into section 3).
**Repo**: sky130_efx_ip__pll96, branch `main`
**HEAD**: `301e33b` -- "Updates to loop filter and mode programming".

Commit only when the user asks; end messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Nothing from this session is committed.

Background: `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md`. Tools come from `nix develop ~/nix-efx`. Python with numpy: `/home/ejf/Projects/sky130_efx_ip__pll96/.venv/bin/python` (system python3 has no numpy; numpy here has no `np.trapz`, use `np.trapezoid`).

## 0. Decisions settled (user) -- don't re-litigate

- **Lock testbench start-up = toggle method** (`xschem/tb_efx_pll96_top_reg.sch`).
  - VDD (all three domains), IBIAS and `chp_en` are present at t = 0.
  - `divr_en` and `vco_en` switch on at `T_EN` = 50 ns with a `T_EN_RF` = 100 ps edge.
  - The user accepted the extra start-up time: every `config_<F>.inc` T_SIM was raised by 1 µs.
- **Rejected start-up variants, and why:**
  - Ramping VDD/IBIAS: vc follows VDD to 1.8 V and the VCO stalls.
  - Toggling every block including chp: the bias nodes charge slowly.
  - Everything enabled at t = 0: the ring sits at its symmetric point (x0p/x0n ≈ 0.171 V) and starts very slowly.
  - `.ic` on vc worked, but was superseded by the toggle method.
  - The old testbench's fast settling was an artifact: an ideal 1 µA source into an unpowered circuit gave mp1g ≈ −10.7 V at the operating point.
- **MPCAP1 (vdd–vc_repl) in `efx_pll96_chp` is the replica-loop compensation cap.** Never remove it in decap tests; remove only caps the user names (memory `chp-mpcap1-compensation.md`).

## 1. What landed this session (uncommitted)

- **`xschem/tb_efx_pll96_top_reg.sch`:**
  - `.param T_RAMP=50n` replaced by `T_EN=50n` and `T_EN_RF=100p`.
  - V_VDD_REF, V_VDD_VCO and V_VDD_DIV are DC `{VDD}`.
  - V10 (divr_en) and V4 (vco_en) are `PWL(0 0 {T_EN} 0 {T_EN+T_EN_RF} {V*_EN})`.
  - A comment line after `.include config.inc` describes the start state.
  - Backups: `<scratch>/sch_bak/tb_efx_pll96_top_reg.sch.2026-11-29` (the original) and `.optic` (the `.ic` variant).
- **`sim/tb_efx_pll96_top_reg.spice`:** re-netlisted; both checks pass. Its `tran` line is still `tran 1n $&t_sim`, with no step cap (see 3.1).
- **`sim/config_{4,5,6,8,10,12,16}.inc` and `config.inc`:** T_SIM + 1 µs, giving 26 / 21 / 18 / 14 / 11 / 10 / 8 µs.
- **`sim/top_reg_16_toggle.{raw,out}`:** the 16 MHz toggle run at base settings (git-ignored).
- **Other uncommitted edits in the tree are the user's own design work.** I ran them but did not review them line by line:
  - `efx_pll96_chp`:
    - error-amp gm/Id increased;
    - systematic-offset fix;
    - caps added on mn1g, mn1cg, mp1g and ibnp_1u;
    - Icp is 5.06 µA at b0 = 1.8 and 7.36 µA at b0 = 0.
  - Edits to lpf / lpf_unit, mag, efx.tcl, the pll-filter notebook and xlsx, and the lvdig submodule pointer.

## 2. Results (tt, 27 °C, 1.8 V)

### 2.1 Numerical settings test, 16 MHz, T_SIM 8 µs

Same netlist each time; settled window 3.8–8.0 µs.

| | base `tran 1n $&t_sim` | tmax 10 ps `tran 1n $&t_sim 0 10p` | reltol 1e-5 |
|---|---|---|---|
| wall time (threads) | 2324 s (2) | 6228 s (3) | 4348 s (3) |
| per-edge residual rms | 8.53 ps | **1.04 ps** | 1.22 ps |
| periodic (repeats every T_ref) rms | 3.60 ps | **0.23 ps** | 1.04 ps |
| k1/k2/k3 (± split-half) | 3.06(0.59)/3.32(0.29)/3.30(0.67) | 0.25(0.23)/0.19(0.19)/0.15(0.16) | 1.09(0.40)/0.99(0.14)/0.15(0.15) |
| SPE last 2 µs | 25.8 ± 4.8 ps | 24.7 ± 0.8 ps | 24.0 ± 0.7 ps |
| f_err | 3.4e-4 | −9.9e-6 | 1.3e-5 |

`.options` are reltol=1e-4 vntol=1e-7 abstol=1e-13 in all three runs. **The 10 ps step cap was chosen.** The reference spurs seen with the base settings were numerical.

### 2.2 All 7 modes with the 10 ps cap -- all LOCK pass

| F (MHz) | N | f_err | vc (V) | vc_pp (mV) | repl−vc (mV) | settle 1% / 0.1% VDD (T_ref) | SPE (ps) | wall (h) |
|---|---|---|---|---|---|---|---|---|
| 4 | 24 | −8.0e-6 | 0.8758 | 0.24 | −3.20 | 26 / 35 | 16.8±1.6 | 8.3 |
| 5 | 20 | −6.0e-6 | 0.8595 | 0.24 | −3.01 | 35 / 47 | 12.5±1.4 | 7.1 |
| 6 | 16 | 4.6e-6 | 0.8758 | 0.24 | −3.19 | 36 / 52 | 18.5±1.3 | 7.6 |
| 8 | 12 | −9.9e-6 | 0.8758 | 0.24 | −3.19 | 26 / 29 | 18.5±1.1 | 6.1 |
| 10 | 10 | −8.0e-6 | 0.8595 | 0.25 | −2.99 | 35 / 47 | 14.7±0.9 | 5.2 |
| 12 | 8 | −8.2e-6 | 0.8758 | 0.24 | −3.18 | 40 / 55 | 19.0±0.9 | 4.6 |
| 16 | 6 | −9.9e-6 | 0.8758 | 0.24 | −4.83 | 33 / 47 | 24.7±0.8 | 1.7 |

Threads: 2, 2, 1, 1, 1, 1 for the six modes running in parallel; 16 MHz was run separately on 3 threads.

**Edge-timing (e(n)) analysis:**

| F | wander rms (ps) | per-edge resid (ps) | periodic (ps) | k1 (±) ps | spur upper bound (dBc) |
|---|---|---|---|---|---|
| 4 | 21.5 | 3.75 | 0.86 | 1.03(1.05) | −70 |
| 5 | 31.4 | 3.55 | 1.09 | 1.41(1.46) | −67 |
| 6 | 33.3 | 3.49 | 1.22 | 1.64(1.64) | −66 |
| 8 | 13.8 | 2.42 | 0.49 | 0.57(0.53) | −75 |
| 10 | 30.6 | 2.41 | 0.58 | 0.56(0.56) | −75 |
| 12 | 26.6 | 1.74 | 0.40 | 0.36(0.31) | −79 |
| 16 | 18.5 | 1.04 | 0.23 | 0.25(0.23) | −82 |

- No harmonic is resolved above its split-half error, so the dBc figures are upper bounds: 20·log10(π·f_out·E_k).
- **The wander is a settling tail:**
  - lag-1 autocorrelation 0.95–0.99;
  - 2–6× larger in the first half of the window;
  - a cubic fit reduces it to 5–15 ps.
  - The ±0.4 mV vc bound used to pick the settled window is too loose.
- The per-edge residual rises at low F (1 → 3.75 ps). The cause has not been investigated.
- Settling is slower than in the earlier 11-28 runs (`lock_c1606`) because vc now starts at 1.8 V. It stays within the README's 60·T_ref lock-time budget.

### 2.3 Other findings this session

- **The SPE drop** (from about 53–114 ps to 6–38 ps) came with the chp offset fix.
  - The proposed mechanism is charge sharing, estimated at about 6 fF; unverified.
  - The current-mismatch effect is under 1 ps.
  - A fixed charge per comparison gives a time error that does not depend on frequency.
- **Decap ablation, 10 MHz, without the four bias caps (MPCAP1 kept):** no effect on steady state.
- **VCO disable** only drives XM6, which pulls net3 to vdd_vco. Through the R9/R8/R7/R6 ladder that pulls vc to vdd.
  - The ring keeps running in weak inversion, with vhi ≈ 0.93 V from leakage. Disable does not stop it.
  - This is a design concern; nothing was changed.
- **The replica op point can land in a low state** (vc_repl ≈ 0). It recovers in about 1 µs.
- **Replica tracking at vc 1.35 V:** repl−vc is −27 / −38 mV, because the error-amp tail is in triode.

## 3. What's still to do

1. **Ask the user:**
   - Make the 10 ps cap permanent, which means editing the `tran` line in the `s2` control block of `tb_efx_pll96_top_reg.sch` and re-netlisting. A full regression then takes about 8.3 h with the 2,2,1,1,1,1 thread split.
   - Copy the `lock_t10p` results to `sim/top_reg_<F>.{out,raw}`.
   - Commit.
2. **Tighten the settled-window criterion** (or lengthen T_SIM), to measure wander after settling rather than the settling tail. About 30 min of analysis on the existing raw files.
3. **Find out why the per-edge residual grows at low F.** Try a tmax of 5 ps on one low-F mode, or check whether it is real VCO/divider behavior.
4. **Design concerns for the user:**
   - the VCO disable does not stop the ring;
   - the replica's low-state op solution;
   - replica tracking at high vc.
5. **Testbench and docs follow-ups:**
   - Update the CLAUDE.md T_SIM description (+1 µs, toggle start); offered, not done.
   - `tb_efx_pll96_top` and `top_template` still ramp their supplies.
6. **Carried from the 11-25 pickup:**
   - The ±5 % / 0–125 °C corner set: extracted VCO at ss_hh 0 °C 1.71 V and ff_ll 125 °C 1.89 V, then the chp at those VCs.
   - Slow-corner VCO margin (83 mV).
   - Loop stability at both Kvco extremes.
   - lpf TG Ron across corners.
   - A locking regression at one corner.
   - Smaller items: lvdig-include gap in `netlist_check.py`, stale `sdiv_mm_reg`, efx.tcl template sync, capm.10 DRC.

## 4. Scratch (session-specific; may be cleared)

Root `<scratch>` = `/tmp/nix-shell.nHadnI/claude-1000/-home-ejf-Projects-sky130-efx-ip--pll96/1950bf6b-c8f0-4d1c-8c0d-d1fb988acbad/scratchpad/`

- **`lock_t10p/<F>/`:** the 10 ps-cap runs. Each has the netlist, `config.inc`, `top_reg_<F>.out`, `tb_efx_pll96_top_reg.raw` and `time.txt`. The edge-analysis tables are `lock_t10p/numcmp_<F>.txt`. `16/` symlinks to `numtest/tmax10p`.
- **`lock_c1606/<F>/`:** the earlier base-setting runs, with the old start-up, plus `numcmp_<F>.txt`.
- **`numtest/{base,tmax10p,reltol1e5}`:** the 16 MHz numerical test.
- **Analysis scripts:**
  - `numcmp.py F N dir...`: settled-window e(n) analysis.
    - N = edges per T_ref: 4:24, 5:20, 6:16, 8:12, 10:10, 12:8, 16:6.
    - Prints wander, residual, periodic, k1–k3 with split-half error, SPE over the last 2 µs, and repl−vc.
  - `settle.py <dir>`: per-T_ref vc averages and settling times for all seven modes.
  - `wshape.py`: wander shape (polynomial fits, autocorrelation).
  - `spur/edges_fit.py`, `spur/fold.py`.
  - `spe.py`, `dyn.py`, `dcap.py`, `su16.py`.
- **Other run dirs:** `startup16/{ramp,toggle}`, `decap/nobias`, `en_check`.

## 5. References

- Prior pickup: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-11-25-supply-temp-corners-regression-chp.md`
- Memory: `chp-mpcap1-compensation.md`, `renetlist-before-sim.md`, `ngspice-threads-parallel.md`, `verify-process-before-claiming.md`, `no-not-x-but-y.md`
- Testbench: `/home/ejf/Projects/sky130_efx_ip__pll96/xschem/tb_efx_pll96_top_reg.sch`

## 6. Recommended next-session opening move

From `/home/ejf/Projects/sky130_efx_ip__pll96`:
1. Run `git status --short` and `pgrep -a '[n]gspice'; pgrep -xa xschem; pgrep -af '[m]agic'`.
2. Ask the user the three item-1 questions: make the 10 ps cap permanent, copy the `lock_t10p` results into `sim/`, and commit.
3. If the scratch dir still exists, rerun `numcmp.py` on `lock_t10p` with a tighter settled bound (item 2) to see how much wander remains after settling.
