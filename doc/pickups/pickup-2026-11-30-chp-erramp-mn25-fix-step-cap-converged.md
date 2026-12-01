# Fresh-context pickup -- chp error amp doubled + MN25 bias fix; 7-mode regression running; 10 ps step cap converged

**Written**: 2026-11-30, superseding `pickup-2026-11-30-lock-tmax10p-end-phase-wander.md`.
- That pickup was never committed. It and its predecessors are in `superseded/`. Its open items are carried in section 3.

**Repo**: sky130_efx_ip__pll96, branch `main`
**HEAD**: `301e33b` -- "Updates to loop filter and mode programming".

Commit only when the user asks, and end commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Nothing from this work is committed. The pickup moves are staged.

**Background:** `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md`.
- Tools come from `nix develop ~/nix-efx`.
- Python with numpy: `/home/ejf/Projects/sky130_efx_ip__pll96/.venv/bin/python`.

**Terms**
- **Phase wander:** rms of e(n) over the **last 2 µs** of the sim. e(n) is the clk_out rising-edge times (0.9 V crossing) minus a straight-line fit. This is the jitter figure the user cares about.
- **Periodic part:** the part of e(n) that repeats every T_ref, i.e. the reference spur.
- **SPE:** UP minus DN pulse width at the PFD, averaged per T_ref.
- **repl−vc:** settled `vc_repl − vc` in the charge pump (chp).
- **Replica state:** p = 0, p_b = VDD, n = 0, n_b = VDD, so the chp's current goes to `vc_repl` and its error amp is active. "Both on to vc" is the opposite state.
- **Error amp:** in `efx_pll96_chp`, it compares `vc_repl` with `vc2`.
  - PMOS pair MP21P/MP21N, cascoded by MP21PC/MP21NC with gate bias mp21cg.
  - Tail node mp20d, fed by MP20 and MP26.
  - Load mirror: MN24 diode (gate net2) mirrored by MN23 into mn1d.
  - mp21cg comes from a 5-PMOS diode stack MP1–MP5 hanging from mp20d, pulled down by MN25/MN25C.

## 0. Decisions settled (user) -- don't re-litigate

**Simulation step (2026-11-30):**
- The `top_reg` lock regression stays at the default `tran 1n $&t_sim`, with no step cap.
- The cap `tran 1n $&t_sim 0 10p` is only for phase wander, spur, or sub-mV vc measurements. It is not made permanent in the bench.
- Memory: `top-reg-tmax-numerical-spur.md`.

**MN25's gate goes on `mn1g`, not net2.** The user fixed the schematic at 22:39.
- With the gate on net2, the cascode bias mp21cg was modulated by the mirror gate voltage. That moved the diff pair's bias point (its V_DS) with the signal, by about 1.6× the differential input.
- The same connection also caused a self-biased zero-current state at start-up, and a collapsing stack current at high vc.

**Lock testbench start-up uses the toggle method.**
- VDD, IBIAS and chp_en are on at t = 0.
- divr_en and vco_en switch on at T_EN = 50 ns.
- T_SIM is +1 µs in every config.

**MPCAP1 (vdd–vc_repl) is the replica-loop compensation.** Never remove it.

## 1. What landed (uncommitted)

**`xschem/efx_pll96_chp.sch`, user's edits:**
- 13:03:
  - error-amp current doubled: MP20[11:0] (was [5:0]);
  - MN23, MN24 and MN24C made 2-wide;
  - MN25, MN25C, MP26 and MP21P/N unchanged.
- 22:39: MN25 gate moved from net2 to `mn1g`.

**Re-netlisted at 22:46 with `make -B`; both checks pass:**
- `sim/tb_efx_pll96_top_reg.spice`
- `sim/tb_efx_pll96_chp.spice`
- Neither `tran` line has a cap.

**`sim/top_reg_16_newchp.{out,raw}`:** 16 MHz run with the doubled current but MN25 still on net2 (pre-fix), default step.

**Also uncommitted, from earlier sessions:**
- toggle start-up in `tb_efx_pll96_top_reg.sch`;
- T_SIM +1 µs in `config_*.inc`;
- the user's lpf, mag, notebook and xlsx work;
- the lvdig submodule pointer.

## 2. Results (tt, 27 °C, 1.8 V)

### 2.1 Step-size convergence, 16 MHz, old chp, last 2 µs

| Setting | Points per T_ref | Max step | Wander rms | Periodic (k1/k2/k3) | vc | SPE |
|---|---|---|---|---|---|---|
| default `tran 1n` | 1022 | 301 ps | 22.9 ps | about 3 ps | 876.965 mV | 25.8 ± 4.8 ps |
| `.options trtol=1` | 2142 | 166 ps | 1.83 ps | 1.49/1.55/0.46 ps | 876.247 mV | 24.1 ± 0.8 ps |
| reltol 1e-5 | 2439 | 160 ps | 1.17 ps | about 1 ps | 876.135 mV | 24.0 ± 0.7 ps |
| tmax 15 ps | 4236 | 15 ps | 0.52 ps | 0.08/0.11/0.06 ps | 875.801 mV | 25.5 ± 0.7 ps |
| tmax 10 ps | 6276 | 10 ps | 0.43 ps | under 0.1 ps | 875.798 mV | 24.7 ± 0.8 ps |
| tmax 10 ps + reltol 1e-5 | 6607 | 10 ps | 0.43 ps | 0.07/0.04/0.06 ps | 875.799 mV | 24.0 ± 0.7 ps |
| tmax 5 ps | 12512 | 5 ps | 0.43 ps | 0.07/0.04/0.06 ps | 875.797 mV | 23.8 ± 0.7 ps |

- **10 ps is converged.** 0.43 ps is the circuit's floor.
- **Tolerance alone isn't enough.** reltol 1e-5 and trtol=1 both still allow steps of about 160 ps between PFD pulses.
- **tmax 20 ps aborted** with "timestep too small" at 112.5 ns (the V1 PULSE edge): the fixed time grid landed 0.6 fs short of the breakpoint. Use caps that divide the source timing evenly (12.5, 10, 6.25 ps).
- **repl−vc is −4.83 mV under every setting.**
- The earlier 7-mode table with the 10 ps cap (wander 0.43–0.64 ps, all LOCK pass, old chp) is in the superseded pickup, section 2.2.

### 2.2 chp bench, standalone transient

The deck is mine, in scratch at `chp2x/tr_*.spice`.
- It holds replica state for 3 µs, steps vc by 10 mV at 2 µs, then switches to both-on at 3 µs.
- Offset is averaged over 1.5–2 µs; mismatch is i(v_vcp) averaged over 3.02–3.1 µs.
- The repo bench `tb_efx_pll96_chp` ties both-on to vc, which leaves vc_repl floating, so it isn't useful for the replica.

**Offset, vc_repl − vc (mV): old / doubled current / doubled + MN25 fix**

| Code | vc = 0.45 V | 0.85 V | 1.1 V | 1.25 V | 1.35 V |
|---|---|---|---|---|---|
| 101 | 4.2 / 6.1 / 6.6 | −2.9 / +0.1 / +0.3 | −7.7 / −2.6 / −2.7 | −14.8 / −6.4 / −6.8 | −26.9 / −13.2 / −14.0 |
| 100 | 6.3 / 8.6 / 9.1 | −4.5 / −0.7 / −0.5 | −10.3 / −3.9 / −4.1 | −20.3 / −9.4 / −9.9 | −37.9 / −19.7 / −20.5 |
| 010 | 10.4 / 12.9 / 13.6 | −6.3 / −1.6 / −1.4 | −13.5 / −5.6 / −5.8 | −27.2 / −13.3 / −13.8 | −51.7 / −28.4 / −28.9 |

- **t90 after the 10 mV step, at 0.85 V:** 222 / 113 / 114 ns (code 101); 170 / 86 / 87 ns (100); 139 / 70 / 71 ns (010).
- **Overshoot at 1.35 V:** fix 0.07 / 0.12 / 0.17 %, against 0.12 / 0.22 / 0.31 % before the fix.
- **Mismatch at 0.85 V:** 3.3–3.9 nA (old), 7.1–9.6 nA (doubled), 7.0–9.5 nA (fix). That is about 0.14 % of Icp. **The cause of the doubling is unexplained;** the averaging window includes the switch-over transient.
- **Bias with the fix, at 0.85 V:**
  - pair 2.31 / 2.23 µA; MN25 1.03 µA;
  - MN25 stays constant across vc, where on net2 it fell to 0.49 µA at 1.35 V and 0.21 µA at 1.45 V;
  - vdd_ref current is up about 3.2 µA from the doubling.
- **Noise bench (unrepresentative operating point):** onoise_total 62.2 / 67.6 / 68.4 nV.

**Large-signal tests, where the fix matters:**
- **Start-up** with mp21cg forced to 1.8 V and net2 to 0 for the operating point: on net2 the amp stayed dead for about 7 µs (repl −590 mV) and escaped only by leakage; on `mn1g` it recovered in 0.5 µs.
- **vc step 0.85 → 1.35 V:** on net2, MN25 fell to 0.05 µA and mp21cg jumped to 1.02 V; the error at 200 ns was −47.6 mV against −23.8 mV with the fix.

### 2.3 top_reg 16 MHz, doubled current, pre-fix (MN25 on net2), default step

| | old chp | doubled, pre-fix |
|---|---|---|
| LOCK | pass | pass |
| vc | 876.965 mV | 876.909 mV |
| **repl−vc** | **−4.80 mV** | **−0.97 mV** |
| vc_repl peak-to-peak | 0.43 mV | 1.02 mV |
| SPE | 26.7 ± 4.3 ps | 23.9 ± 4.3 ps (within noise) |
| vdd_ref current | 25.8 µA | 29.0 µA |

"Dynamic gmin stepping failed" then "true gmin stepping completed" at the operating point. The old chp printed the same warning.

## 3. What's still to do

1. **7-mode regression with the MN25 fix is RUNNING** (started about 22:47 on 2026-11-30).
   - Dirs: `<scratch>/fixreg/f{4,5,6,8,10,12,16}/`, 1 thread each, default step.
   - Background task `b0gl01il1`; 4 MHz (26 µs) is the longest, a few hours.
   - When done:
     - copy each `top_reg_<F>.out` and `tb_efx_pll96_top_reg.raw` to `sim/top_reg_<F>.{out,raw}` (the user was told this overwrites the old results);
     - report LOCK, f_err, vc, repl−vc, vc_repl peak-to-peak, idd_ref and SPE per mode;
     - compare repl−vc with the old-chp table: −3.0 to −3.2 mV, −4.83 at 16 MHz.
   - Analyse with `<scratch>/endan.py F Nd dir` (Nd: 4:24 5:20 6:16 8:12 10:10 12:8 16:6). At the default step its wander and SPE are dominated by numerical error (about 20 ps).
   - If any scratch dir is gone (reboot), re-run with `./top_reg.sh` from `sim/` after re-netlisting.
2. **Open offers:**
   - per-pulse charge-mismatch metric (1–2 ns both-on pulses at T_REF) to explain the 7–10 nA mismatch;
   - an open-loop differential bench to quantify the pair V_DS swing.
3. **Ask the user:** commit (pickups, chp, toggle start-up, configs); update CLAUDE.md for T_SIM + 1 µs, the toggle start and the step-cap guidance.
4. **Design concerns:**
   - VCO disable does not stop the ring.
   - Replica tracking at high vc: −14 to −29 mV at 1.35 V, with the tail in triode.
   - Mismatch doubling.
5. **Carried from earlier pickups:**
   - ±5 % / 0–125 °C corners: extracted VCO at ss_hh 0 °C 1.71 V and ff_ll 125 °C 1.89 V, then chp at those vc values;
   - slow-corner VCO margin of 83 mV;
   - loop stability at both Kvco extremes;
   - lpf TG Ron across corners;
   - one locking regression at a corner;
   - lvdig-include gap in `netlist_check.py`;
   - stale `sdiv_mm_reg`;
   - efx.tcl template sync;
   - capm.10 DRC;
   - `tb_efx_pll96_top` and `top_template` still ramp their supplies.

## 4. Scratch (session-specific; a reboot clears it)

Root `<scratch>` = `/tmp/nix-shell.sejvHP/claude-1000/-home-ejf-Projects-sky130-efx-ip--pll96/1950bf6b-c8f0-4d1c-8c0d-d1fb988acbad/scratchpad/`.

The earlier `/tmp/nix-shell.nHadnI/...` scratch named in superseded pickups was lost in a reboot.

- `endan.py`: end-of-sim analysis. It prints wander, periodic part and k1–k3, per-T_ref vc statistics, repl−vc and SPE. It reads binary raw files.
- `conv/{tmax5p,tmax15p,tmax20p,trtol1,tmax10p_rel5}/`: the convergence runs.
- `newchp16/`: 16 MHz, doubled current, pre-fix.
- `fixreg/f<F>/`: the running regression.
- `chp2x/`:
  - `old.sub`, `new.sub` (pre-fix), `fix.sub`;
  - `tr_{old,new,fix}.{spice,out}`: transient sweep;
  - `bench_*`, `noise_*`: noise bench;
  - `ic_*`: start-up test;
  - `st_*`: large step;
  - `sw_*`: DC sweep;
  - `ac_*`: common-mode AC, uninformative.

## 5. References

- **Prior pickup:** `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-11-30-lock-tmax10p-end-phase-wander.md`. Its section 2.2 has the 7-mode 10 ps-cap table and the start-up decisions.
- **Memory:** `top-reg-tmax-numerical-spur.md`, `chp-mpcap1-compensation.md`, `renetlist-before-sim.md`, `ngspice-threads-parallel.md`, `verify-process-before-claiming.md`.
- **Schematic:** `/home/ejf/Projects/sky130_efx_ip__pll96/xschem/efx_pll96_chp.sch`

## 6. Recommended next-session opening move

From `/home/ejf/Projects/sky130_efx_ip__pll96`:
1. Run `pgrep -a '[n]gspice'` and `ls <scratch>/fixreg/f*/top_reg_*.out`.
2. If the 7 runs finished, grep `LOCK|VC_REPL|idd_` from each `.out`, copy the results to `sim/top_reg_<F>.{out,raw}`, and report against section 2.3 and the old-chp table.
3. If the scratch is gone, check that the xschem schematics are not newer than `sim/tb_efx_pll96_top_reg.spice`, re-netlist, and re-run `sim/top_reg.sh`. That runs serially at the default thread count; for parallel runs, set num_threads in each run dir's .spiceinit, with 8 threads total at most.
