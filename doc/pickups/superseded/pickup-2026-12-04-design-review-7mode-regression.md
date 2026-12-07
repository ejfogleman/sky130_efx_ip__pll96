# Fresh-context pickup -- design review of the PLL; README now describes the five-stage ring; 7-mode schematic regression on the inv8 VCO passes in every mode (vc 0.50 VDD, 267–295 µW); ls4 level shifter fixed (M1/2/7/8 mult 4 → 8) and verified over 16 PVT conditions plus 32-sample Monte Carlo

**Written**: 2026-12-04 00:25, updated 03:10 with the regression results (§2) and 20:55 with the ls4 robustness results (§2a), superseding `pickup-2026-12-03-vco-inv8-layout-pex.md` (now in `superseded/`; its open items are carried into §3).
**Repo**: sky130_efx_ip__pll96, branch `main`, level with `origin/main`.
**HEAD**: `48ebedd` -- "README update" (user, 12-04 00:23). It holds the 00:25 version of this pickup and the README VCO text. Uncommitted: the README power numbers from §2, this pickup's later updates, the user's ls4 `mult=8` change and the VCO layout work.

Commit only when the user asks; end commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

**Background:** `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md` covers tools, `make` and the regression flow. Tools come from `nix develop ~/nix-efx`. The user makes schematic and layout edits; I do netlists, sims and docs.

## 0. Decisions settled (user) -- don't re-litigate

- Everything in §0 of the superseded pickup still holds:
  - 5-stage single-ended ring, each stage one `efx_pll96_vco_inv8`, with no dummy devices;
  - `vhi` comes from the PMOS `MP1` controlled by `vc`;
  - level shifter `efx_pll96_vco_ls4` with single cross-coupled `special_nfet_01v8` holders.
- **Closed concerns.** Also in memory `settled-design-concerns.md`.
  - **Start-up lock time is not critical.** The 60 T_REF spec can be extended. The ss_hh dead zone at `vc` = VDD, which gives 48 T_REF, is not a concern.
  - **A 40 % duty on the 96 MHz output (`clk_out`) is expected** from a 5-stage single-ended ring. Only `clk_out_div2` has a duty spec; for div1 the user will report whatever the design produces.
  - **`div_f` Fmax was already simulated.**
    - C-extracted lvdig cells: tt 811 MHz; ss/1.62 V/85 °C 487–525 MHz.
    - The VCO's highest frequency is about 170 MHz at tt, so the divider can't stop the loop.
    - Source: `doc/pickups/superseded/pickup-2026-11-13-chipalooza-readme-proposal-ready.md`.

## 1. What landed this session (uncommitted)

- **Design review (chat only, no file).** The remaining risks, most serious first:
  1. Post-layout VCO frequency loss. At ss_hh, `vc` could be pushed toward 0.30 VDD, against a 0.25 VDD lock limit and in the region where Kvco flattens.
  2. Jitter and supply pushing are unmeasured. The deterministic coupling paths are the shared harness `vdd_div`, and the ring PMOS bodies, which are on `vdd`.
  3. The regression baseline was stale. Re-run this session; all modes pass (§2).

  Suggested improvements:
  - a 2-bit `vhi` current trim using two of the three spare digital controls (21 of 24 used);
  - re-centring tt 96 MHz to about 0.5 VDD after PEX;
  - optionally, ring PMOS bodies tied to `vhi`;
  - a supply-pushing run and one jitter run.

  None of these were decided by the user.
- **`README.md` (me, at the user's request):**
  - The VCO paragraph now describes a five-stage single-ended ring: a PMOS current source controlled by `vc` feeds the ring supply node, and a level shifter goes into the divider domain.
  - Power row comment, updated from the §2 regression: "Pre-layout sim, tt, 27 °C, 4-16 MHz input: 267-295 uW (148-164 uA: vdd_ref 16-29, vdd_vco 71-74, vdd_div 62-66)".
  - `vdd_vco` pin: "110 uA (pre-layout sim: 71 uA at 96 MHz, 74 uA at 100 MHz)".
  - Spec values unchanged (378 µW, 210 µA; pin budgets).
  - `doc/pll96_diagram.png` was not checked and may still show the old VCO.
- **`sim/tb_efx_pll96_top_reg.spice` re-netlisted** 12-04 00:15 and passed both checks. Schematics were last saved 12-03 23:24 (`efx_pll96_vco_inv8.sch`); the user confirmed xschem was saved. The deck contains 5 × `efx_pll96_vco_inv8` with 2 transistors each (dummies removed).
- **ls4 level-shifter robustness test and fix:** §2a.
  - **User's fix:** in `xschem/efx_pll96_vco_ls4.sch` (saved 12-04 09:46), the NAND pulldown NMOS M1/M2/M7/M8 (`nfet_01v8`, W 0.54, L 0.15) went from `mult=4` to `mult=8`, i.e. 2.16 → 4.32 µm effective width.
  - `sim/tb_efx_pll96_vco.spice` re-netlisted 12-04 09:48 and again before the 17:10 runs (identical; `mult=8`).
- **Not mine:**
  - `mag/efx_pll96_vco.mag` modified (user, 12-04 00:14);
  - new untracked `mag/efx_pll96_vco_ls4.mag` and `mag/tapvpwrvgnd_1.mag`;
  - the lvdig submodule is dirty (`mag/nmos_n3_f1_l150.mag` modified, plus untracked device mags); per memory `edit-deps-in-own-repo.md`, check with the user before touching it.

## 2. Current state -- 7-mode schematic regression: all modes pass

**What ran:**
- 12-04 00:15–02:58, as 7 parallel single-thread `ngspice` runs (2 h 43 min; the 4 MHz mode was last).
- **Design under test:** the schematic as of 12-03 23:24 (five-stage ring of `efx_pll96_vco_inv8`, no dummy devices), netlisted 12-04 00:15. No schematic was saved during the run.
- tt, 27 °C, all supplies 1.8 V, default `tran 1n` (no tmax cap).
- It's the first full regression with the inv8 ring. Results are in `sim/top_reg_<F>.{out,raw}` (git-ignored), replacing the 12-01 results (12-03 for 16 MHz). No `.out` file contains error or singular-matrix messages.

| F_ref | N | f_err | vc (V) | vc/VDD | vc_pp (mV) | I ref / vco / div (µA) | Total |
|---|---|---|---|---|---|---|---|
| 4 MHz | 24 | +1.3e-4 | 0.912 | 0.507 | 0.28 | 16.0 / 70.8 / 61.6 | 148 µA |
| 5 MHz | 20 | +1.6e-4 | 0.894 | 0.497 | 0.29 | 16.6 / 74.4 / 64.5 | 156 µA |
| 6 MHz | 16 | +2.3e-5 | 0.912 | 0.507 | 0.38 | 17.2 / 70.8 / 61.7 | 150 µA |
| 8 MHz | 12 | +2.1e-4 | 0.912 | 0.507 | 0.35 | 18.4 / 70.9 / 62.4 | 152 µA |
| 10 MHz | 10 | −1.9e-4 | 0.894 | 0.497 | 0.36 | 19.6 / 74.4 / 65.7 | 160 µA |
| 12 MHz | 8 | +1.1e-4 | 0.912 | 0.507 | 0.38 | 20.8 / 70.9 / 62.8 | 155 µA |
| 16 MHz | 6 | −1.8e-4 | 0.912 | 0.507 | 0.38 | 28.9 / 70.8 / 64.3 | 164 µA |

**Ran on the ls4 `mult=4` design.** The `mult=8` fix (§2a) came after; it adds four NMOS gate loads on the ring and a little `vdd_div` current, so these numbers, and the README power numbers taken from them, need a rerun (§3 item 0).

**All 7 modes pass LOCK.**
- `|f_err|` ≤ 2.1e-4, against the 2.5e-3 limit.
- `vc_drift` ≤ 4e-5 V.
- `vc_repl_avg` tracks `vc` (0.91 / 0.89 V).
- Total 148–164 µA, which is 267–295 µW.

**Compared with earlier runs:**
- 12-03 (16 MHz, inv4 × 2 ring with dummies): `vc` rose from 0.884 to 0.912 V and `vdd_vco` current fell from 76.3 to 70.8 µA. This fits removing the dummies, which makes the ring faster, so it needs less `vhi` drive for 96 MHz.
- 12-01 (old 3-stage differential VCO): `vc` was 0.861–0.877 V and `vc_pp` 0.37–0.69 mV; it is now 0.28–0.38 mV.

**Not extracted:** settling or lock time per mode (the raw files have `v(xpll.vc)` for it).

**Scratch** (a reboot clears it): `/tmp/nix-shell.sejvHP/claude-1000/s/743986255387/scratchpad/reg_1204/` holds:
- `frozen_tb.spice`;
- the `m<F>/` run directories;
- `run1.sh <F>`, which runs one mode in `m<F>/` and copies `top_reg_<F>.{out,raw}` into `sim/`. Relaunch with `nix develop ~/nix-efx -c bash -c 'printf "%s\n" 4 5 6 8 10 12 16 | xargs -P 7 -I{} ./run1.sh {}'`, after re-netlisting and copying the fresh deck into each `m<F>/`.

### Verify

```
grep -h LOCK /home/ejf/Projects/sky130_efx_ip__pll96/sim/top_reg_{4,5,6,8,10,12,16}.out   # 7 x "LOCK pass", vc/vdd 0.497-0.507
grep -hE '^idd_(ref|vco|div) ' /home/ejf/Projects/sky130_efx_ip__pll96/sim/top_reg_{4,5,6,8,10,12,16}.out
ls -lt /home/ejf/Projects/sky130_efx_ip__pll96/xschem/*.sch | head -3   # newer than 12-03 23:24 => results no longer current
```

## 2a. ls4 level-shifter robustness: fixed with M1/2/7/8 mult=8, passes corners and Monte Carlo

**Why the direction of failure matters:** if the level shifter misses edges, the divider sees a slower clock and the loop drives `vc` down (faster). A miss at the low-frequency end therefore self-recovers. A miss at the high-frequency end would run the VCO away to its fast rail. So the test looks for any miss, and checks where it happens.

**Bench (scratch decks, not a tracked testbench):**
- `efx_pll96_vco` (with `ls4`) from the `tb_efx_pll96_vco` netlist, loaded as in `efx_pll96`: `efx_pll96_outbuf` and `efx_pll96_div_f` (N=6) on `vcop`, subckts copied from the top netlist, lvdig `_c` cells.
- `vc` is ramped slowly from fast to slow (0.855 V/µs). Per ring period (`x0` rising edges), `ana.py` counts `vcop` rising edges, which must be exactly 1. It also measures the delay from ring edge (x4↑ / x3↑) to `vcop` edge (↑ / ↓) against frequency.
- **16 conditions:** corners sf_hh, fs_ll, ss_hh, ff_ll × 0 / 125 °C × supply split "divhi" (`vdd_div` 1.89, `vdd_vco` 1.71) or "divlo" (1.71 / 1.89).
- `.options reltol=1e-6 vntol=1e-9 abstol=1e-15`, `sim/.spiceinit` (hsa) copied into each run dir, 1 thread per run, 8 in parallel; 12–20 min per run.

**Stage 1, `mult=4` (12-04 morning), full `vc` ramp 0 → `vdd_vco`:**
- **fs_ll / 125 °C / divhi failed inside the operating range:** no output edges at ≤ 89.5 MHz (`vhi` ≤ 1.008 V). The latch stuck with `y1` high (dipping only to 1.19 V) and `y2` low. Delay at 96 MHz was 2.35 / 2.57 ns.
- Three other conditions missed edges at the low-frequency end only (harmless): ff_ll/125/divhi ≤ 23 MHz, fs_ll/125/divlo ≤ 26 MHz, ss_hh/125/divhi ≤ 17 MHz.
- No miss at the high-frequency end in any condition (up to 250 MHz). Delay at 96 MHz in the passing conditions: 0.37–1.33 ns.
- Likely cause, consistent with the `mult=8` fix working (not separately proven): weak NAND pulldowns. With slow NMOS, hot, and low `vhi` swing on the inputs against a high `vdd_div` PMOS header, the pulldown no longer overcomes the latch.

**`mult=8`, worst condition (fs_ll / 125 °C / divhi), `vc` 0.9 → 1.71 V:** misses only at ≤ 33.7 MHz (`vhi` ≤ 0.930). Delay at 96 MHz 1.44 / 1.61 ns, at 86 MHz 1.72 / 1.92 ns.

**`mult=8`, other 15 conditions (12-04 17:10–17:42):** each ramp started where `mult=4` gave about 150 MHz (the high-frequency end was already clean). **No missed edge in any of them**, down to the end of the ramp (6–14 MHz); the three low-end misses from `mult=4` are gone too. Delay at 96 MHz:

| Condition | Rise (ps) | Fall (ps) |
|---|---|---|
| sf_hh / 0 °C / divlo (fastest) | 289 | 531 |
| other 13 | 337–699 | 527–909 |
| fs_ll / 125 °C / divlo | 796 | 1052 |
| fs_ll / 125 °C / divhi (worst) | 1440 | 1610 |

With `mult=8`, `vc` at a given frequency is about 5 mV lower than with `mult=4` (more ring loading); negligible.

**Monte Carlo (12-04 17:42–about 18:45):** 32 samples, `fs_ll_mm` (fs, low R and C, with per-device mismatch from `AGAUSS` in the FET subckts, including lvdig cells), `.options seed=1…32` (checked: different seeds give different draws, same seed repeats), worst condition, `vc` 0.9 → 1.71 V.

| Metric | Mean | σ | Min | Max | Nominal |
|---|---|---|---|---|---|
| Highest frequency with a missed edge | 35.2 MHz | 4.4 | 25.6 | 42.5 | 33.7 |
| Delay at 96 MHz, rise / fall (ns) | 1.40 / 1.63 | 0.11 / 0.10 | 1.11 / 1.37 | 1.56 / 1.82 | 1.44 / 1.61 |
| Delay at 86 MHz, rise / fall (ns) | 1.69 / 1.92 | 0.11 / 0.11 | 1.39 / 1.65 | 1.86 / 2.12 | 1.72 / 1.92 |

- Every sample is clean at 86 MHz; the worst sample stops at 42.5 MHz. Mean to 86 MHz is about 11.6 σ (Gaussian estimate from 32 samples).
- All misses are at the low-frequency end. Worst delay 1.82 ns is about 17 % of the 10.4 ns period; it only shifts output phase, inside the loop.

**Not done:** stage 3, the same corner test on the PEX of `ls4` (and the full VCO) once its layout is done (`mag/efx_pll96_vco_ls4.mag` exists, untracked).

**Scratch** (a reboot clears it), all under `/tmp/nix-shell.sejvHP/claude-1000/s/743986255387/scratchpad/`:
- `ls4_s1/`: the `mult=4` runs, `mkdeck.sh <name> <corner> <temp> <VDIV> <VVCO>`, `run1.sh`, `ana.py <dir> <vdiv>` (run with `/home/ejf/Projects/sky130_efx_ip__pll96/.venv/bin/python -I`), `wav.py`.
- `ls4_s2/fs_ll_125C_divhi/`: the `mult=8` worst-condition run.
- `ls4_s3/`: the 15 `mult=8` runs; `list.txt` holds name, corner, temp, VDIV, VVCO, `vc` start; `mkdeck.sh` takes the start as a 6th argument.
- `ls4_mc/`: `s1…s32/` and `mc_summary.txt` (per-sample `ana.py` output).

## 3. What's still to do

0. **Rerun the 7-mode regression with the `mult=8` ls4** (about 2¾ h, 7 parallel single-thread runs; recipe in §2 scratch notes). Re-netlist `tb_efx_pll96_top_reg` first and check open editors. Then update the README power numbers if they move. Ask first.
1. **Lock/settling time per mode** from the §2 raw files (no new sim; `vc` within ±1 % VDD of its final value, in T_REF units). Optional; the user said lock time is not critical.
2. **Post-layout VCO frequency** (carried):
   - The inv8 layout alone costs −14.6 % (110.05 → 93.93 MHz at tt, `vc` 0.85 V).
   - The ring5/full-VCO layout is in progress (`mag/efx_pll96_vco_ring5.mag`, `mag/efx_pll96_vco.mag`).
   - Then LVS/PEX of the whole VCO and a `vc` sweep on PEX, including ss_hh headroom against the 0.25 VDD lock limit.
   - Recipes are in the superseded pickup §5.
3. **Review suggestions awaiting the user's decision:**
   - `vhi` band trim;
   - re-centring with more `vhi` current or lower inv8 loading (`a–gnd` 3.6 fF, `a–y` 2.7 fF);
   - ring PMOS body to `vhi`;
   - supply pushing (MHz/V on `vdd_vco` and `vdd_div`) and one jitter run.

   Ask before any sim (memory `run-only-what-asked.md`).
4. **ls4 level shifter:** schematic-level robustness done (§2a). Remaining:
   - stage 3, the corner test on PEX once the ls4/VCO layout is extracted;
   - minor, not decided by the user: the output inverters M23/M12 return the load current to `gnd_vco`; they could go to `gnd_div`.
   - **How it works** (for reference): each side is a NAND of two same-polarity taps (`y1` = NAND(`x4`,`x2`), `y2` = NAND(`x3`,`x1`)), with a cross-coupled PMOS header (M3/M5) in series with input-gated PMOS (M4∥M11, M6∥M13), plus NMOS holders M15/M17. It acts as an SR latch with non-overlapping windows of about 0.3 T, between `vdd_div` and `gnd_vco`. The weak point was the ratioed flip (pulldown against header) at fs / hot / high `vdd_div`, now fixed. My earlier guess that `sf` would be worst was wrong.
5. **Carried from the superseded pickup, unchanged:**
   - VCO corner `vc` sweeps;
   - no-dummy inv8 tuning curve on the schematic;
   - cleanup of the unused cells `_inv1`, `_inv2`, `_inv4`, `_ls`, `_dlycell`, `tb_efx_pll96_vco_ls`;
   - PEX regression items from 12-02;
   - the `make lvs CELL=efx_pll96_lpf` pin-matching failure;
   - CLAUDE.md docs for the layout builders;
   - lvdig submodule dirty files (12-03 pickup §3 item 6).

## 4. Gotchas

- At 20:55 an interactive xschem was open (`xschem -b` = detach, pid 2562011); magic was closed. Per memory `renetlist-before-sim.md`, ask the user to confirm saves before netlisting or extracting.
- The stage-1 runs took 18–53 min each (I had estimated 3 min): the 2.2 µs ramp with `div_f` and `outbuf` loads is slow. Short ramps starting near 150 MHz take 10–16 min at 1 thread.
- The background task's log prints a mode's `start` line only once `xargs` flushes it; check `pgrep` for the actual process list.

## 5. References

- Prior pickup: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-03-vco-inv8-layout-pex.md` (inv8 PEX numbers, PEX deck recipe in §5)
- Before that: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-03-vco-5stage-ring-ls4-16mhz-lock.md` (tuning curve, worst-PVT locks, Kvco across corners, ls4 iterations)
- Loop-filter design: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pll-filter/pll-filter.ipynb` (fug about f_ref/15–20, phase margin about 55°, C1 4 pF, C2 36 pF, R2 40 kΩ at Kvco 226 MHz/V)
- Memory: `settled-design-concerns.md`, `renetlist-before-sim.md`, `run-only-what-asked.md`, `ngspice-threads-parallel.md`, `spec-margin.md`

## 6. Recommended next-session opening move

Run `git status --short` and check the open editors (`pgrep -a '[x]schem'; pgrep -af '[m]agic.tcl'`). Compare `ls -lt xschem/*.sch mag/*.mag | head` against 12-04 09:46, the schematic revision behind the §2a results (§2 ran on the older 12-03 23:24 revision). Ask the user whether to commit the README, pickup and ls4 changes, and which comes next: the 7-mode rerun with `mult=8` (§3 item 0), VCO layout and PEX (§3 item 2), or a review suggestion (§3 item 3). Ask before launching any simulation.
