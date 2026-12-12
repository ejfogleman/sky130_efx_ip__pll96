# Fresh-context pickup -- 7-mode lock regression with extracted vco/div_f/div_r/pfd passes (vc 0.43–0.45 VDD, 182–199 µA vs 210 µA total); README budgets updated for the level shifter's move to vdd_vco

**Written**: 2026-12-07 07:20, superseding `pickup-2026-12-06-vco-layout-lvs-pex-corner-sweeps.md` (now in `superseded/`; its VCO LVS/PEX results and corner sweeps are summarised in §0–§2 and its open items carried into §3).
**Repo**: sky130_efx_ip__pll96, branch `main`.
**HEAD**: `48ebedd` -- "README update". Everything below is uncommitted.

Commit only when the user asks; end commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

**Background:** `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md` covers tools, `make`, LVS/PEX and the regression flow. Tools come from `nix develop ~/nix-efx`. The user makes schematic and layout edits; I do netlists, LVS/PEX, sims and docs.

## 0. Decisions settled (user) -- don't re-litigate

- Everything in §0 of the 12-06 and 12-04 pickups still holds (5-stage inv8 ring, vc-controlled PMOS tail units with high-poly resistors, `ls4` level shifter with M1/2/7/8 `mult=8`; closed concerns in memory `settled-design-concerns.md`).
- **The level shifter (VCO `vdd` pin) now runs from `vdd_vco`**, no longer `vdd_div`. This is the user's intentional 12-05 edit in `xschem/efx_pll96.sch` (`xvco vdd_vco vc vdd_vco …`). Its ~13–18 µA moved from `vdd_div` to `vdd_vco`.
- **Only the total PLL current/power is normative** (210 µA / 378 µW typical). The per-domain pin currents in the README pinout are bookkeeping, informative only. Memory `spec-margin.md`.
- **Lower `vc` = higher frequency.** Post-layout the loop settles at lower `vc`.
- **VCO sign-off corners:** slow `ss_hh` / 0 °C / 1.71 V, fast `ff_ll` / 125 °C / 1.89 V (memory `vco-corner-choice.md`).

## 1. What landed this session (all uncommitted)

Most recent first.

- **`README.md` (me, at the user's request):**
  - VCO paragraph: "A level shifter, also on `vdd_vco`, converts the ring's reduced swing to full-rail logic levels for the divider."
  - Power row: spec unchanged (378 µW / 210 µA); comment now "Sim with extracted vco, div_f, div_r, pfd, tt, 27 °C, 4-16 MHz input: 327-359 uW (182-199 uA: vdd_ref 17-31, vdd_vco 107-112, vdd_div 58-63)".
  - Pinout: `vdd_vco` 110 → 125 µA "(ring oscillator and level shifter)", extracted sim 107 / 112 µA at 96 / 100 MHz; `vdd_div` 75 → 60 µA, extracted sim 58–63 µA. 15 µA moved between them; the user said these are informative only, so the `vdd_div` sim being above 60 µA in some modes is fine.
  - I briefly raised the total to 432 µW / 240 µA; the user rejected that and it was reverted (line 5 and the power row are back to 378 / 210).
- **7-mode lock regression with PEX blocks (§2.1)**, 12-06 23:30 → 12-07 02:57.
- **PEX refreshed** for `div_r`, `div_f`, `pfd` (12-06 23:2x; previous ones were 12-01). `make pex` LVS matched all three; a script check found no cap-only (floating) nodes. Their `#` node names are magic's internal device nodes, not islands.
- **`sim/tb_efx_pll96_top_reg.spice` re-netlisted** 12-06 23:23:03 after the user confirmed xschem was saved (includes ls4 decaps and the `vdd_vco` level-shifter supply).
- Earlier the same session (12-06 pickup §1): VCO layout LVS clean, `ls4` schematic gained `x3[8:0]` decap20, `make pex CELL=efx_pll96_vco`, VCO PEX vs schematic and corner sweeps (§2.2).

## 2. Current state

### 2.1 Lock regression, extracted vco + div_f + div_r + pfd: all 7 modes LOCK pass

**Deck:** `sim/tb_efx_pll96_top_reg.spice` (23:23) with the `.subckt` blocks of `efx_pll96_{vco,pfd,div_r,div_f}` removed and the four `lvs/pex_c` files `.include`d right after the lvdig include. `chp`, `lpf`, `outbuf`, `diff_buf` stay schematic. In the scratch copy of the VCO PEX the tail node `efx_pll96_vco_tailunit_4/pmos_n33_f4_l2380_tl_tr_lvt_11.D0` is renamed `vhi` and `efx_pll96_vco_ring5_0.x0…x4` → `x0…x4`, so the bench's `save xpll.xvco.vhi`/`x0…x4` lines resolve. tt, 27 °C, 1.8 V, default `tran 1n` (no tmax cap), 7 parallel single-thread runs; 1 h 30 min (16 MHz) to 3 h 27 min (4 MHz). No error or singular-matrix messages.

Results: `sim/top_reg_pex_<F>.{out,raw}` (git-ignored). Schematic baseline `sim/top_reg_<F>.out` is the 12-04 evening run (ls4 still on `vdd_div`, no ls4 decaps), untouched.

| F_ref | N | f_err | vc sch → PEX (V) | vc/VDD PEX | vc_pp sch → PEX (mV) | vc_repl−vc PEX (mV) | I ref / vco / div PEX (µA) | Total sch → PEX |
|---|---|---|---|---|---|---|---|---|
| 4 | 24 | −2.1e-4 | 0.904 → 0.803 | 0.446 | 0.33 → 1.12 | +0.65 | 16.6 / 107.0 / 58.2 | 151 → 182 µA (327 µW) |
| 5 | 20 | +1.9e-4 | 0.886 → 0.781 | 0.434 | 0.33 → 1.19 | +0.82 | 17.3 / 112.1 / 61.1 | 158 → 191 µA |
| 6 | 16 | +2.0e-4 | 0.904 → 0.803 | 0.446 | 0.30 → 1.20 | +0.67 | 18.0 / 107.0 / 58.5 | 152 → 184 µA |
| 8 | 12 | −2.9e-4 | 0.904 → 0.803 | 0.446 | 0.28 → 1.25 | +0.70 | 19.4 / 107.0 / 59.2 | 154 → 186 µA |
| 10 | 10 | +1.3e-4 | 0.886 → 0.781 | 0.434 | 0.39 → 1.24 | +0.81 | 20.8 / 112.1 / 62.7 | 162 → 196 µA |
| 12 | 8 | −8.7e-5 | 0.904 → 0.803 | 0.446 | 0.38 → 1.21 | +0.70 | 22.2 / 107.0 / 59.7 | 157 → 189 µA |
| 16 | 6 | +1.8e-4 | 0.904 → 0.803 | 0.446 | 0.34 → 1.29 | −0.05 | 30.9 / 107.0 / 61.6 | 167 → 199 µA (359 µW) |

- 5 and 10 MHz modes run the VCO at 100 MHz. `vc_drift` ≤ 9e-5 V.
- `vc` = 0.803 V matches the VCO-only PEX sweep (96 MHz at 0.803 V), so the extracted dividers/PFD don't move the frequency measurably.
- **Total current margin is thin:** 199 µA worst (16 MHz) vs 210 µA, ~5 %, with `chp`, `lpf`, `outbuf` and top-level routing not yet extracted.
- `vc_pp` rose ~3.5× (0.3 → 1.1–1.3 mV). In the 12-02 PEX run it rose ~1.6×. Cause not separated (PFD/divider extraction vs VCO).
- Part of the `vdd_vco` increase is the level shifter moving from `vdd_div` (baseline predates the 12-05 supply change); the VCO-only PEX bench gives ~94 µA ring + ~20 µA `vdd` near 96 MHz.

```
grep -h LOCK /home/ejf/Projects/sky130_efx_ip__pll96/sim/top_reg_pex_{4,5,6,8,10,12,16}.out   # 7 x "LOCK pass", vc/vdd 0.434-0.446
```

**Scratch** (a reboot clears it): `/tmp/nix-shell.sejvHP/claude-1000/s/744173104023/scratchpad/pexreg_1206/` — `tb_pex.spice`, `pex/` (the four PEX copies, VCO with renamed nodes), `m<F>/` run dirs (each with `config.inc`, `.spiceinit` + `num_threads=1`), `run1.sh <F>` (runs `m<F>/`, copies `top_reg_pex_<F>.{out,raw}` to `sim/`), `launch.log`. Relaunch: `cd <dir>; printf "%s\n" 4 5 6 8 10 12 16 | xargs -P 7 -I{} ./run1.sh {}` after rebuilding the deck from a fresh netlist (awk: drop the four `.subckt … .ends` blocks, add the `.include`s after the lvdig include).

### 2.2 VCO alone (from the 12-06 pickup, PEX, VC sweep 50 mV steps)

| corner | VC at 96 MHz | lock window | margin | Kvco at 96 MHz |
|---|---|---|---|---|
| `ss_hh`, 0 °C, 1.71 V | 0.517 V | 0.428–1.283 V | 89 mV to bottom | ≈ −115 MHz/V |
| tt, 27 °C, 1.8 V (schematic: 0.905 V, −222) | 0.803 V | 0.45–1.35 V | | ≈ −179 MHz/V |
| `ff_ll`, 125 °C, 1.89 V | 1.182 V | 0.473–1.418 V | 236 mV to top | ≈ −191 MHz/V |

Layout costs 18.5–20.6 % frequency at every VC (same current, capacitive). At `ss_hh`/0 °C the VCO tops out at ~111 MHz (VC 0.25), ~104 MHz at the window edge. Full tables in `superseded/pickup-2026-12-06-vco-layout-lvs-pex-corner-sweeps.md` §2.2–2.3.

## 3. What's still to do

1. **Loop stability with the post-layout Kvco range** (−115 to −191 MHz/V; tt −179) for each mode's filter/charge-pump settings; the notebook was sized at 226 MHz/V (`doc/pll-filter/pll-filter.ipynb`). ~1 h analysis, no sim. The higher `vc_pp` (§2.1) is a reason to look.
2. **Total-current margin** (~5 % at 16 MHz) once `chp`, `lpf`, `outbuf` and the top level are extracted. Next PEX regression should include them when layout exists.
3. **Slow-corner VCO headroom** is thin (§2.2). Undecided options from the 12-04 review: `vhi` current trim with spare digital controls, more tail headroom, lower ring loading.
4. **Metal2 DRC error** the user saw in the VCO area: not located (inv8 alone is clean). `drc listall why` on `efx_pll96_vco_ring5` / `efx_pll96_vco` (memory `magic-drc-listall.md`).
5. **ls4 stage 3**: the 16-condition level-shifter robustness test (12-04 pickup §2a) on PEX, now with the level shifter on `vdd_vco` (the "divhi/divlo" split conditions change meaning: the latch header and the ring now share `vdd_vco`).
6. Optional: PEX lock regression at corners; VCO sweeps at `ss_hh`/125 °C, `sf`/`fs`.
7. **Carried (12-04 §3):** supply pushing / jitter run; lock time per mode; unused-cell cleanup (`_inv1/2/4`, `_ls`, `_dlycell`, `tb_efx_pll96_vco_ls`); `make lvs CELL=efx_pll96_lpf` pin matching; lvdig submodule dirty (` m dependencies/sky130_efx_ip__lvdig`, memory `edit-deps-in-own-repo.md`); `doc/pll96_diagram.png` may show the old VCO; untracked `mag/tapvpwrvgnd_1.mag` used by `ls4` next to lvdig's `sky130_efx_lvdig__tapvpwrvgnd_1` (different names; confirm intended).

Ask before any simulation (memory `run-only-what-asked.md`); re-netlist and check open editors right before any regression (memory `renetlist-before-sim.md`).

## 4. Gotchas

- An interactive xschem (`xschem -b` = detach, pid 3385135, cwd `xschem/`) has been open throughout; the user confirmed saves before the 23:23 netlist.
- `tb_efx_pll96_vco.spice` has a `.end` inside its control block (line 50); remove it in scratch decks that append includes.
- PEX node names with `/` can't be used in ngspice `meas`/`save`; rename them in a scratch copy of the PEX file.
- `make pex` "Total of N warnings" for the VCO = 22 "device missing 1 terminal" on the decap20 MOS caps; expected.

## 5. References

- Prior pickup: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-06-vco-layout-lvs-pex-corner-sweeps.md` (VCO LVS fixes, PEX vs schematic, corner sweep tables and deck recipe)
- Before that: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-04-design-review-7mode-regression.md` (schematic regression, ls4 robustness, review suggestions)
- Earlier PEX regression method: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-02-pex-regression-chp-bias-caps.md`
- PEX netlists: `/home/ejf/Projects/sky130_efx_ip__pll96/lvs/pex_c/` (git-ignored; regenerate with `make pex CELL=…`)
- Memory: `spec-margin.md`, `vco-corner-choice.md`, `settled-design-concerns.md`, `renetlist-before-sim.md`, `run-only-what-asked.md`, `scratch-decks-need-spiceinit.md`, `pex-floating-island.md`

## 6. Recommended next-session opening move

Run `git status --short`, `pgrep -a '[x]schem'; pgrep -a '[m]agic'`, and `ls -lt xschem/*.sch mag/*.mag | head`; anything newer than 12-06 23:23 means the §2.1 results no longer match the design. Then ask the user whether to commit the VCO layout, `ls4` schematic, README and pickups, and which is next: the loop-stability check with the post-layout Kvco range (§3 item 1, analysis only), the metal2 DRC (§3 item 4), or more layout (chp/lpf/outbuf) toward a full-PEX regression. Ask before launching any simulation.
