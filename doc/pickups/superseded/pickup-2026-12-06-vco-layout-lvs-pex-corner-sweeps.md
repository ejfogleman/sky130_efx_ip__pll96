# Fresh-context pickup -- full 5-stage VCO layout is LVS clean; C-PEX costs ~19 % frequency; PEX vc sweeps at tt, ss_hh/0 °C/1.71 V and ff_ll/125 °C/1.89 V all reach 96 MHz inside the lock window

**Written**: 2026-12-06 23:10, superseding `pickup-2026-12-04-design-review-7mode-regression.md` (now in `superseded/`; its open items are carried into §3).
**Repo**: sky130_efx_ip__pll96, branch `main`.
**HEAD**: `48ebedd` -- "README update". Everything below is uncommitted.

Commit only when the user asks; end commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

**Background:** `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md` covers tools, `make`, LVS/PEX and the regression flow. Tools come from `nix develop ~/nix-efx`. The user makes schematic and layout edits; I do netlists, LVS/PEX, sims and docs.

## 0. Decisions settled (user) -- don't re-litigate

- All of §0 in the superseded pickup still holds: 5-stage single-ended ring of `efx_pll96_vco_inv8`, `vhi` from vc-controlled LVT PMOS tail units with high-poly degeneration resistors, `efx_pll96_vco_ls4` level shifter (M1/2/7/8 `mult=8`), closed concerns in memory `settled-design-concerns.md`.
- **Lower `vc` = higher frequency** (PMOS tail, gate on `vc`). Post-layout the loop settles at a *lower* `vc` than the schematic. (I said "higher" once this session; the user corrected it.)
- **Design corners** for VCO sign-off: slow worst case `ss_hh`, 0 °C, 1.71 V; fast worst case `ff_ll`, 125 °C, 1.89 V (README: 1.8 V ±5 %, 0–125 °C). Plain `ss` (FETs only, nominal R/C) at 125 °C is *not* the slow case for this design: the tail current is set by the high-poly resistor and the VDD − `vhi` headroom, which is worst at `_hh` and cold. Mechanism measured on the old ring: `doc/pickups/superseded/pickup-2026-11-25-supply-temp-corners-regression-chp.md` §2.3.

## 1. What landed this session (all uncommitted)

- **User:** full VCO layout `mag/efx_pll96_vco.mag` (5 tail units, `efx_pll96_vco_ring5`, `efx_pll96_vco_ls4`, `efx_pll96_vco_test`, 2 × decap20), last saved 12-06 22:43:59. Fixed during the session: `vdd` was shorted to `vdd_vco` (ls4 output-side supply), `vhi` was open between the tail units and `ring5`, and `outp`/`outn` port labels were missing.
- **Me, at the user's request:** `xschem/efx_pll96_vco_ls4.sch` gained one line, `C {sky130_efx_lvdig__decap20.sym} 1000 -700 0 0 {name=x3[8:0] VGND=gnd VNB=gnd VPB=vdd VPWR=vdd }`, to match the 9 decap20 in `mag/efx_pll96_vco_ls4.mag` (decaps also go in the block schematic, memory `decap-fill-largest.md`).
- **Me:** `sim/tb_efx_pll96_vco.spice` re-netlisted 12-06 22:46:40 (has the ls4 decaps, 11 decap20 total; checks passed). `sim/tb_efx_pll96_top_reg.spice` was **not** re-netlisted (still 12-04 21:00, no ls4 decaps).
- **Regression found already rerun:** `sim/top_reg_{4..16}.out` are dated 12-04 22:02–23:37, after the ls4 `mult=8` save (12-04 09:46) and the top_reg netlist (12-04 21:00). All 7 LOCK pass, `vc` 0.886–0.904 V (0.492–0.502 VDD), `|f_err|` ≤ 2.7e-4. Who ran it and whether the README power numbers were updated from it: unverified (README power row diff not inspected).

## 2. Current state

### 2.1 LVS / DRC / PEX

```
make lvs CELL=efx_pll96_vco_ls4     # "LVS efx_pll96_vco_ls4: match" (23 devices, 14 nets)
make lvs CELL=efx_pll96_vco         # "LVS efx_pll96_vco: match", circuits match uniquely, 10 pins
make pex CELL=efx_pll96_vco         # writes lvs/pex_c/efx_pll96_vco.spice (72 KB, 246 X, 330 C)
grep -v '^\*' lvs/pex_c/efx_pll96_vco.spice | grep -c '#'    # 0 = no floating islands
```

- PEX extraction prints "Total of 22 warnings", all "device missing 1 terminal": the 22 MOS caps of the 11 decap20 cells; magic ties the missing terminal to the supply. Expected.
- DRC of `efx_pll96_vco_inv8` alone (batch, `drc listall why`): 0 errors. The user saw a metal2 DRC error somewhere; not located (not in inv8 itself; check `ring5`/`vco`).
- PEX ports are in schematic order: `vdd_vco vc vdd outp gnd_vco tst[0] tst[1] tst[2] en outn`. The `vhi` node is named `efx_pll96_vco_tailunit_4/pmos_n33_f4_l2380_tl_tr_lvt_11.D0` in the PEX; rename it to `vhi` in a scratch copy for the bench's `vhi_avg` meas (ngspice can't take the `/`).

### 2.2 PEX vs schematic, tt / 27 °C / 1.8 V

Bench: scratch copy of `sim/tb_efx_pll96_vco.spice` (committed control block is `ff_ll`, 125 °C, VC = 0) with `tt`, `temp=27`, `VC` set, `plot` removed, the mid-file `.end` (line 50) removed; PEX deck = same top part + `.include` of the PEX file in place of all schematic subckts. tst = 000, en = 1.8 V, CP = 20 fF on `vcop`/`vcon`. f = 10-period average on `vcop` (0.9 V, rises 5→15), tran `1n 400n`. 20 s (sch) / 35 s (PEX) per run, 1 thread.

| VC (V) | f sch (MHz) | f PEX (MHz) | Δ | I(vdd_vco) µA |
|---|---|---|---|---|
| 0.45 | 171.3 | 139.5 | −18.6 % | 145 |
| 0.60 | 156.3 | 127.5 | −18.4 % | 130 |
| 0.75 | 129.7 | 105.4 | −18.7 % | 104 |
| 0.80 | 119.0 | 96.6 | −18.9 % | 93 |
| 0.85 | 108.1 | 87.5 | −19.0 % | 83 |
| 0.90 | 97.0 | 78.4 | −19.2 % | 73 |
| 1.00 | 74.7 | 60.0 | −19.7 % | 54 |
| 1.15 | 42.4 | 33.7 | −20.6 % | 28 |

- Same current and `vhi` (1.229 V at VC 0.85) in both: the loss is capacitive loading of the ring nodes. Duty on `vcop` 42 % in both.
- 96 MHz at VC = 0.905 V (sch) → **0.803 V (PEX)**. Kvco near 96 MHz −222 → **−179 MHz/V** (−19 %).

### 2.3 PEX corner sweeps (VC 0.25–1.45 V, 50 mV steps)

| corner (PEX) | VC at 96 MHz | lock window (0.25–0.75 VDD) | margin | Kvco at 96 MHz | f at VC 0.25 |
|---|---|---|---|---|---|
| `ss_hh`, 0 °C, 1.71 V | **0.517 V** | 0.428–1.283 V | **89 mV** to bottom | ≈ −115 MHz/V | 111.3 MHz |
| tt, 27 °C, 1.8 V | 0.803 V | 0.45–1.35 V | | ≈ −179 MHz/V | |
| `ff_ll`, 125 °C, 1.89 V | **1.182 V** | 0.473–1.418 V | **236 mV** to top | ≈ −191 MHz/V | 197.8 MHz |
| plain `ss`, 125 °C, 1.71 V (not a design corner) | 0.789 V | | | ≈ −167 MHz/V | 135.1 at 0.45 |

`ss_hh`/0 °C/1.71 V detail: f (MHz) 111.3 / 108.1 / 102.4 / 98.0 / 92.3 / 85.3 at VC 0.25 / 0.35 / 0.45 / 0.50 / 0.55 / 0.60; I(vdd_vco) only 114 → 104 µA from VC 0.25 to 0.45 with `vhi` ≈ 1.29 V (0.42 V headroom): the tail is resistor/headroom-limited at the slow corner, as in the old ring.

Comparison with the old 3-stage extracted ring (11-24/11-25 pickups): slow corner about the same (old `ss_hh`/0 °C/1.71 V: 0.51 V, 83 mV margin, Kvco ≈ −80); fast corner has more margin (old ~1.25 V at 1.89 V by interpolation); Kvco spread narrowed to 1.7× (old 2.6×).

Blank cells in the raw tables (`-`): ngspice "measure t10 … out of interval", frequency below ~35 MHz in 400 ns. Not a sim failure.

**Scratch** (a reboot clears it): `/tmp/nix-shell.sejvHP/claude-1000/s/744173104023/scratchpad/vcocmp/` — `sch.spice`, `pex.spice`, `vco_pex.spice` (PEX with `vhi` renamed), `.spiceinit` (+ `num_threads=1`); `sweep/` (tt sch+pex, 0.45–1.35), `sweep/ss/`, `sweep/sshh0/`, `sweep/ffll125/` (decks + `.out`). Deck generator is a `sed` on `pex.spice`: `VC`, `.lib` corner, `temp`, `VDD`, tran `1n 400n`, meas `t10 … rise=5 … rise=15`, `print 10/t10`, `write` removed. Run 8 in parallel with `xargs -P 8`.

## 3. What's still to do

1. **Loop stability with the post-layout Kvco range** (−115 to −191 MHz/V, tt −179) for each mode's filter / charge-pump settings in README. The filter notebook was sized at Kvco 226 MHz/V (`doc/pll-filter/pll-filter.ipynb`). About 1 h analysis, no sim.
2. **Slow-corner headroom is thin:** at `ss_hh`/0 °C/1.71 V the VCO tops out at ~104 MHz at the window edge (16 % above 96 at VC 0.25). Options from the 12-04 review, undecided by the user: `vhi` current trim with spare digital controls, more tail headroom, lower ring loading (inv8 `a–gnd` 3.6 fF, `a–y` 2.7 fF).
3. **Re-netlist `sim/tb_efx_pll96_top_reg.spice`** (ls4 decaps missing) before any top-level run; then a PEX or mixed-PEX top-level lock at the corners if the user wants it. Ask first (memory `run-only-what-asked.md`, `renetlist-before-sim.md`).
4. **Metal2 DRC error** the user reported: locate with `drc listall why` on `efx_pll96_vco_ring5` / `efx_pll96_vco` (memory `magic-drc-listall.md`).
5. **ls4 stage 3**: the 16-condition level-shifter robustness test (12-04 pickup §2a) on the PEX netlist.
6. Optional sweeps not run: `ss_hh` at 125 °C, skewed `sf`/`fs` corners, `ff_ll` at 0 °C.
7. **Carried from the 12-04 pickup §3:** README power numbers vs the 12-04 evening regression; supply pushing / jitter run; lock time per mode; unused-cell cleanup (`_inv1/2/4`, `_ls`, `_dlycell`, `tb_efx_pll96_vco_ls`); `make lvs CELL=efx_pll96_lpf` pin matching; lvdig submodule dirty (`git status` shows ` m dependencies/sky130_efx_ip__lvdig`; memory `edit-deps-in-own-repo.md`); `doc/pll96_diagram.png` may show the old VCO.

## 4. Gotchas

- An interactive xschem (`xschem -b` = detach, pid 3385135, cwd `xschem/`) was open all session; magic was closed at each run. If xschem had unsaved edits, they are in none of these results.
- `tb_efx_pll96_vco.spice` has a `.end` inside its control code block (line 50) and another at the end; I removed the first in scratch decks.
- Untracked `mag/tapvpwrvgnd_1.mag` is used by `efx_pll96_vco_ls4.mag` (`use tapvpwrvgnd_1`) alongside lvdig's `sky130_efx_lvdig__tapvpwrvgnd_1`. Different names, so no clash, but check it's intended (memory `no-dup-cell-names.md`).

## 5. References

- Prior pickup: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-04-design-review-7mode-regression.md` (7-mode regression, ls4 robustness §2a, review suggestions)
- Old-ring corner method and mechanism: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-11-24-vco-3-stage-ring-extracted-corners.md`, `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-11-25-supply-temp-corners-regression-chp.md`
- LVS report: `/home/ejf/Projects/sky130_efx_ip__pll96/lvs/efx_pll96_vco.out`; PEX: `/home/ejf/Projects/sky130_efx_ip__pll96/lvs/pex_c/efx_pll96_vco.spice` (both git-ignored)
- Memory: `settled-design-concerns.md`, `renetlist-before-sim.md`, `run-only-what-asked.md`, `scratch-decks-need-spiceinit.md`, `pex-floating-island.md`, `magic-drc-listall.md`

## 6. Recommended next-session opening move

Run `git status --short`, `pgrep -a '[x]schem'; pgrep -a '[m]agic'`, and `ls -lt xschem/*.sch mag/*.mag | head`. If `mag/efx_pll96_vco*.mag` is newer than 12-06 22:43:59, rerun `make lvs CELL=efx_pll96_vco` and `make pex CELL=efx_pll96_vco` and grep the PEX for `#`. Then ask the user whether to commit the VCO layout, ls4 schematic and pickup, and which is next: the loop-stability check with the new Kvco range (§3 item 1, no sim), slow-corner headroom (§3 item 2), or the metal2 DRC (§3 item 4). Ask before launching any simulation.
