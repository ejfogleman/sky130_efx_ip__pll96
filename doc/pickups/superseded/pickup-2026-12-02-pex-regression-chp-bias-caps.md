# Fresh-context pickup -- 7-mode top_reg regression with PEX blocks, chp bias-cap study, chp mirror noise (closed loop), pfd decap fix

**Written**: 2026-12-02, updated the same day after the chp mirror-array study (§0, §2.3) and the 1×1 revert, which is verified (§3 item 1); superseding `pickup-2026-12-01-div-r-div-f-layout-lvdig-pin-access.md`, now in `superseded/`.

**Repo**: sky130_efx_ip__pll96, branch `main`, level with `origin/main`.
**HEAD**: `92b5ad3` -- "pfd, outbuf layout". The user committed and pushed it.
**lvdig submodule**: at `6807d30` -- "Correct pin blockages", with no local changes.

Commit only when the user asks, and end commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

**Background:** `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md`. Tools come from `nix develop ~/nix-efx`. The prior pickup (references, §6) has the layout rules, the div_r/div_f build details and the DRC recipe; they still apply.

## 0. Decisions settled (user) -- don't re-litigate

**chp bias caps** (memory `chp-bias-cap-study.md`):
- No caps on the NMOS gate biases: MNCAP1 (mn1g) and MNCAP2 (mn1cg) are removed.
- Keep the PMOS gate-bias caps: MPCAP2 on mp1g and MPCAP3 on ibnp_1u.
- Never remove MPCAP1, which compensates the replica loop.
- Why: mp1g and ibnp_1u feed both the UP and DN currents, so a cap there filters both equally and their bias noise still cancels. mn1g feeds DN only, so MNCAP1 delayed DN relative to UP: the ibnp_1u→out transfer in the both-on state peaked at 1.53 with it and 0.27 without it. MNCAP2 had no measurable effect.

**mn1g mirror stays 1×1 (decided 2026-12-02, after the user had built and tested a 2×2 version).** MN3, MN1[4:0] and MN25 stay single unit devices (0.72/1.44).
- The user made the 2×2 edit (saved 10:37) and I verified it. The user then decided to **revert to 1×1** and did so; it was saved at 11:39 and verified (§3 item 1). Schematic edits are the user's (memory `user-does-it-themselves.md`).
- Why: the 12-01 study measured DN noise **open-loop**, with UP/DN both on and `vc_repl` floating or held, so the replica loop was open. In the PLL the chp sits in the replica state about 97% of each cycle with that loop closed. There the amp moves MN23, which is in parallel with MN1 at mn1d, so that DN tracks UP, and that cancels in-band NMOS mirror noise. Details in §2.3.
- If the mirror is ever changed, change every mn1g-gated device together. Changing MN3 alone shifted the DN current by +8%.

**Rule: judge chp in-band noise with the replica loop closed.** `tb_efx_pll96_chp`'s `noise v(cp)` run is open-loop: it reproduces g_out·v(vc_repl) with the loop opened, and overstates in-band noise about 300× at 1 kHz. See memories `chp-bias-cap-study.md` and `chp-bench-replica-floating.md`.

**pfd decaps:** the schematic now matches the layout, with 5× decap10 as `xdcap[4:0]` (committed in `92b5ad3`). The general rule of decap20 before decap10 (memory `decap-fill-largest.md`) still holds; the pfd layout uses only decap10.

## 1. What landed

**Committed by the user (2026-12-02):**
- `92b5ad3`:
  - layouts: pfd and outbuf (new), div_f (new), diff_buf, div_r, the top `efx_pll96.mag`;
  - builders: `scripts/mag_build_{pfd,outbuf,diff_buf}.tcl` and `scripts/mag_build_div_f.py`;
  - chp with MNCAP1/MNCAP2 removed;
  - the pfd decap fix;
  - re-netlisted `sim/` testbenches.
- `beb9307`: the 12-01 pickup and the move of the 11-30 pickup to `superseded/`.

**Done this session (not commits):**
- **chp bias-cap noise/transient study:** findings in §0 and memory `chp-bias-cap-study.md`.
- **pfd decap fix:** `make lvs CELL=efx_pll96_pfd` gave "match" with no property errors.
- **PEX netlists:** `lvs/pex_c/efx_pll96_{div_r,div_f,vco,pfd,outbuf}.spice` (PEX=c, flat, ports in schematic order). `lvs/` is git-ignored, so regenerate with `make pex CELL=…`. LVS matched for all five.
- **PEX top_reg regression:** §2.

## 2. Current state

### 2.1 top_reg with PEX blocks, tt, default step: all 7 modes LOCK pass

How the deck was built:
- Start from the schematic netlist `sim/tb_efx_pll96_top_reg.spice`, netlisted 12-01 22:31. It already had the chp without MNCAP1/MNCAP2 and the lvdig `6807d30` netlists.
- Delete the `.subckt` blocks for div_r, div_f, vco, pfd and outbuf.
- `.include` the five `lvs/pex_c` files after the lvdig include.
- Add `set num_threads=1` and run the 7 modes in parallel. The runs took 3 h 13 min.

The baseline is the schematic run of 12-01 01:22 (`sim/top_reg_<F>.out`). That run predates the chp cap removal and the lvdig bump, so it differs in more than the layout.

| F (MHz) | f_err sch / pex | vc sch / pex (V) | vc_pp sch / pex (mV) | vc_repl−vc sch / pex (mV) | Iref (µA) | Ivco (µA) | Idiv (µA) |
|---|---|---|---|---|---|---|---|
| 4 | −2.4e-4 / −1.8e-4 | 0.8770 / 0.8442 | 0.39 / 0.62 | 0.08 / 0.32 | 16.1 → 16.5 | 77.5 → 84.0 | 60.8 → 70.9 |
| 5 | −3.6e-4 / −7.6e-5 | 0.8608 / 0.8268 | 0.37 / 0.69 | 0.16 / 0.58 | 16.7 → 17.2 | 80.7 → 87.4 | 63.6 → 74.2 |
| 6 | −2.7e-4 / +5.8e-5 | 0.8769 / 0.8442 | 0.43 / 0.73 | 0.06 / 0.42 | 17.3 → 17.9 | 77.5 → 84.0 | 60.9 → 71.1 |
| 8 | −8.0e-6 / +1.2e-4 | 0.8769 / 0.8444 | 0.54 / 0.73 | 0.04 / 0.32 | 18.5 → 19.4 | 77.5 → 83.9 | 61.5 → 71.8 |
| 10 | −4.3e-4 / +3.4e-4 | 0.8608 / 0.8269 | 0.53 / 0.75 | 0.25 / 0.53 | 19.7 → 20.8 | 80.7 → 87.4 | 64.9 → 75.8 |
| 12 | +1.8e-4 / −4.2e-4 | 0.8768 / 0.8442 | 0.50 / 0.86 | 0.06 / 0.37 | 20.9 → 22.2 | 77.5 → 84.0 | 62.0 → 72.3 |
| 16 | +2.7e-4 / −1.2e-4 | 0.8769 / 0.8441 | 0.57 / 0.82 | −0.80 / −0.36 | 29.0 → 30.8 | 77.5 → 84.0 | 63.5 → 74.2 |

What changed:
- **vc** is 33–34 mV lower in every mode, at 0.46–0.47 × VDD. A uniform shift like this points to the extracted VCO moving the tuning curve; that is unverified (no VCO-only PEX run).
- **Supply currents:** Ivco +8% and Idiv +17% (div_f has 1404 extracted caps); Iref +3–6%.
- **Replica offset:** +0.3–0.4 mV in modes 4–12, and smaller at 16 MHz. Because of the baseline mismatch, this and the ripple change can't be attributed to layout alone.
- **Warnings:** 4 MHz printed "Dynamic gmin stepping failed" at the OP, then true gmin stepping completed. Five baseline runs show the same warning.

The outputs are in the scratch folder only (§5); a reboot can clear them.

### 2.2 Working tree (at the update)

```
git status --short
A  doc/pickups/pickup-2026-12-02-pex-regression-chp-bias-caps.md
R  doc/pickups/pickup-2026-12-01-... -> doc/pickups/superseded/...
 M sim/tb_efx_pll96_chp.spice   # 1x1, netlisted from the 11:39 save
 M xschem/efx_pll96_chp.sch     # 1x1 (reverted), MNCAPs removed, MP26 folded into MP20[14:0], MN4 stack moved
```

Besides the arrays, the user's 10:37 chp edit made two other changes:
- **MP26[2:0] folded into MP20[14:0].** The nets are identical (drain mp20d, gate mp1g), so 12 + 3 = 15 and nothing changes electrically.
- **Text labels:** "4 uA" became "5 uA" over MP20, plus label and wire moves.

The 11:39 revert kept both, and moved the MN4 stack (mirrored, shifted).

xschem sessions: pid 1429113 (10:18) during the 2×2 work; pid 1466112 was open at the last update.

### 2.3 chp NMOS mirror arrays: 1×1 vs 2×2 vs 3×3, open vs closed replica loop (tt, 27 °C, code 101)

All three variants come from the 10:40 netlist, with MNCAP1/MNCAP2 already removed.
- 2×2 was the user's 10:37 schematic, since reverted.
- 1×1 and 3×3 are scratch netlist edits of it (`mkx1.py`, `mkx3.py`). 3×3 means MN3 3∥×3s, MN1 15∥×3s, MN25 3∥×3s.

**DC (held-replica method):**
- **UP/DN currents:** identical across the variants to within 0.01%, at codes 101/100/010/111 and vc 0.45–1.35 V. Code 101 at 0.9 V gives 5.048 µA.
- **Replica offset:** within 0.4 mV.
- **Both-on mismatch:** within 0.4 nA.
- **Method:** UP-only and DN-only DC states with `vc_repl` free are invalid, because `vc_repl` runs away and the amp rails. Hold `vc_repl` at its settled replica-state value instead.

**Transient (PFD-like pulses):** 2×2 and 3×3 agree to within 0.1% in charge per cycle and lock residue. 1×1 without the MNCAPs (today's design) was never run in transient: every 12-01 transient variant (`a4*`) used the 2×2 arrays.

**Noise:**

| f | open loop (tb `noise v(cp)`), 1×1 / 2×2 / 3×3 | closed-loop i_err, 1×1 / 2×2 / 3×3 | shared I_UP = I_DN, all three |
|---|---|---|---|
| 10 Hz | 476 / 288 / 242 | 1.62 / 0.87 / 0.70 | 51.2 |
| 1 kHz | 68.7 / 41.6 / 34.9 | 0.24 / 0.13 / 0.10 | 7.00 |
| 100 kHz | 10.8 / 7.0 / 6.1 | 0.34 / 0.21 / 0.18 | 2.06 |
| 1 MHz | 5.8 / 4.4 / 4.0 | 1.72 / 1.28 / 1.16 | 1.42 |
| 10 MHz | 4.6 / 3.3 / 2.6 | 4.34 / 3.13 / 2.41 | 0.84 |

All values in pA/√Hz.

What the columns are:
- **Closed-loop i_err:** the UP−DN error at the moment the switches move to vc, = |g_out + jωC|·v_n(vc_repl), in the replica state with the loop closed.
  - g_out is the output conductance at vc_repl with the amp input held: 80.8, 73.8 and 71.4 nS for 1×1, 2×2 and 3×3.
  - The C term is the UP−DN current through 0 V sense sources (Vsu/Vsd) in series with MP11/MN11.
- **Open-loop check:** opening the loop for AC only (amp input fed through 1e12 H with a 1 kF cap to ground) gives g_out·v_n = 39.5 pA/√Hz at 1 kHz. That matches the testbench's 41.6, so the testbench number is the loop opened.
- **Shared I_UP = I_DN:** the replica loop makes DN track UP, so both carry the same noise. All of it is from the PMOS side: the mp1g reference (MP2*/R) gives 6.4 and MP1 2.8 pA/√Hz at 1 kHz.

What this means:
- **In-band:** 2×2 halves i_err, but the 1×1 i_err is already about 0.1% of the shared noise power, so the arrays buy nothing.
- **Above about 1 MHz:** the replica loop runs out of gain, and 2×2 is 25–30% lower than 1×1. This only matters through noise folded down by the sampling, which isn't modelled.
- **Open-loop leaders at 1 kHz (2×2):** MN3 27.7, MN23/MN24 (the amp's output mirror, where MN23 drives mn1d) 26.4, MN1 11.9 pA/√Hz. With the loop closed, these are divided down by about 300×.
- **Lever:** if in-band chp noise ever matters, it is the PMOS reference feeding mp1g, plus MP1.
- **Caveats:** small-signal results in a static state; switching noise folding not modelled; I0 is ideal and noiseless, so the noise of the external `ibnp_1u` is missing; tt only.

## 3. What's still to do

1. **Done 12-02 11:39: the chp mirror is back to 1×1, and verified.**
   - The first revert left MN4[0]'s source 10 units off its ground wire. The netlist check caught it (floating `net12`) and the user fixed it.
   - `sim/tb_efx_pll96_chp.spice` was re-netlisted from the 11:39 save. Its devices match the committed netlist except for MNCAP1/MNCAP2 removed and MP26 folded into MP20[14:0].
   - **Held-replica DC:** identical to the committed netlist (0.0000% UP/DN, 0 pA both-on, 0 µV replica) at codes 101/100/010/111 and vc 0.45–1.35 V. At code 101 and 0.9 V, UP = DN = 5.048 µA.
   - **Testbench noise:** 68.72 pA/√Hz at 1 kHz. It is higher at 1 MHz (5.80) and 10 MHz (4.57) only because the MNCAPs are gone; that was expected.
2. **Fresh schematic regression with today's netlist** (`make sim`, then `cd sim && ./top_reg.sh`). This separates the layout effects in §2.1 from the chp and lvdig changes. The revert is done, so this run becomes the new baseline. It takes about 3 h at 7 parallel 1-thread runs (memory `ngspice-threads-parallel.md`).
3. **Re-run the PEX regression** against that baseline, with chp also extracted if it has layout by then. Check whether the −33 mV vc shift comes from the VCO, for example by swapping in only the vco PEX at one mode.
4. **Not started:**
   - `tb_efx_pll96_div_f` code sweep on the div_f PEX netlist;
   - PEX corners (ss/ff, ±V, temperature);
   - chp `ibnp_1u` reference noise (I0 is noiseless in every deck);
   - noise folding from switching (needs a transient-noise approach).
5. **Carried from the prior pickup:**
   - `make lvs CELL=efx_pll96_lpf` fails pin matching;
   - CLAUDE.md should document the layout builders;
   - the design-item list in its §3.6.

## 4. Gotchas hit this session (with causes)

**Magic leaves changes in the lvdig submodule:**
- Opening the pll96 top layout made Magic save edits into 11 cell `.mag` files in `dependencies/sky130_efx_ip__lvdig`: new timestamps, shifted rects, and `use` lines with absolute `~/Projects/sky130_efx_ip__pll96/...` paths.
- The user cleaned them before committing.
- After any Magic work, check `git -C dependencies/sky130_efx_ip__lvdig status -s` and don't commit such changes into the submodule.

**chp noise deck:**
- `noise` gave "Too many iterations" because the AC source had no AC value. Fix: `ac 1` on V_VDD, then `alter` its acmag to 0 for the separate I0 run.
- The chp bench ties UP/DN both-on, so `vc_repl` floats. Hold or measure the replica in a replica-state deck (memory `chp-bench-replica-floating.md`).

**Open-loop noise misled the 2×2 decision:**
- The 12-01 study and `tb_efx_pll96_chp` measure chp noise with the replica loop open.
- Measuring UP−DN through the switches in the replica state is not proof on its own. vc_repl has only capacitance to ground, so that difference equals C·dv/dt with or without the loop.
- Use |g_out + jωC|·v_n(vc_repl), with g_out measured with the amp input held.

**ngspice per-device noise names:**
- Each device appears as `onoise.m.xchp.<dev>.msky130_fd_pr__nfet_01v8` plus sub-terms (`.1overf`, `.id`, `.rd`, …).
- Sum only the device totals, or the result double-counts.
- An `i(vsrc)` inside a subckt can't be printed by name. Sense it with an H source.

## 5. Scratch (session-specific; a reboot clears it)

**12-01 study:** root `/tmp/nix-shell.sejvHP/claude-1000/-home-ejf-Projects-sky130-efx-ip--pll96/645f0674-2031-4087-95d9-1808ea52e0fc/scratchpad/`.
- `pexreg/`:
  - `tb_top_reg_pex.spice`, the PEX deck;
  - `f{4,5,6,8,10,12,16}/top_reg_<F>.{out,raw}`, the run outputs;
  - `table.py`, which prints the §2.1 comparison.
- `chpnoise/`:
  - `gen.py` makes the open-loop noise and AC decks;
  - `analyze.py` holds `read_ascii_raw` and does the analysis;
  - `an_tran.py`, `gen_tran.py` and `gen_repl.py` make and analyse the switching-transient and replica decks.

**12-02 mirror study:** ``/tmp/nix-shell.sejvHP/claude-1000/-home-ejf-Projects-sky130-efx-ip--pll96/90b04e2e-7898-427a-9424-6b5765a9ba0d/scratchpad/dc/``.
- Netlists:
  - `{old,new,x1,x3,r1}_frozen.spice`: old = the committed 12-01 netlist, new = 2×2, x1/x3 = scratch variants, r1 = the reverted 11:39 schematic (`h_r1_*`, `r1_repl_*`, `n_r1*` are its verification);
  - `mkx1.py` and `mkx3.py` build the variants.
- DC:
  - `gen.py`, then `gen2.py` makes the held-replica decks;
  - `tab.py` tabulates them.
- Noise:
  - `gen_nt.py` makes the open-loop noise (`nz_*`) and transient (`tr_*`) decks;
  - `nzb.py` prints the per-device breakdown.
- Closed-loop decks:
  - `nzr_*`: UP−DN through the Vsu/Vsd sense sources;
  - `nzu_*`: I_UP;
  - `nzd_*`: I_DN;
  - `vr_*_cl` / `vr_*_ol`: vc_repl noise with the loop closed / opened;
  - `g_*`: g_out with the amp input held.
- Analysis: run with `/home/ejf/Projects/sky130_efx_ip__pll96/.venv/bin/python`, which has numpy; the system python3 doesn't.

## 6. References

- Prior pickup: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-01-div-r-div-f-layout-lvdig-pin-access.md`
- PEX netlists: `/home/ejf/Projects/sky130_efx_ip__pll96/lvs/pex_c/`
- Schematic baseline outputs: `/home/ejf/Projects/sky130_efx_ip__pll96/sim/top_reg_<F>.out`
- Memory: `chp-bias-cap-study.md`, `chp-mpcap1-compensation.md`, `chp-bench-replica-floating.md`, `renetlist-before-sim.md`, `ngspice-threads-parallel.md`, `user-does-it-themselves.md`.

## 7. Recommended next-session opening move

From `/home/ejf/Projects/sky130_efx_ip__pll96`:
1. Run `git status --short` and `pgrep -a '[m]agic|[x]schem'`.
2. The chp is reverted to 1×1 and verified (§3 item 1). If `xschem/efx_pll96_chp.sch` is newer than 11:39, re-netlist and re-check.
3. Run `make sim`, and check `sim/tb_efx_pll96_chp.spice` and `sim/tb_efx_pll96_top_reg.spice` for the 1×1 devices.
4. Propose the fresh schematic 7-mode regression (§3 item 2) as the new baseline for the PEX comparison. Re-check for open editors and newer schematics right before launching (memory `renetlist-before-sim.md`).
