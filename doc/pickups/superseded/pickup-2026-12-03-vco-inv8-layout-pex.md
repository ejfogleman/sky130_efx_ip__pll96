# Fresh-context pickup -- VCO ring stage merged into one `efx_pll96_vco_inv8` cell; first inv8 layout, LVS + C-PEX: layout costs 14.6 % frequency at tt, vc 0.85 V

**Written**: 2026-12-03 23:35, superseding `pickup-2026-12-03-vco-5stage-ring-ls4-16mhz-lock.md` (now in `superseded/`; its open items are carried into §3).
**Repo**: sky130_efx_ip__pll96, branch `main`, level with `origin/main`.
**HEAD**: `77f901a` -- "Updated VCO to 5-stage ring; improved level shifter design." (user, 12-03 20:55; holds everything from the superseded pickup). The work below is uncommitted.

Commit only when the user asks; end commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

**Background:** `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md` (tools, `make`, regression flow). Tools come from `nix develop ~/nix-efx`. Schematic and layout edits are the user's; I ran netlists, LVS/PEX and sims only.

## 0. Decisions settled (user) -- don't re-litigate

- Everything in §0 of the superseded pickup still holds (5-stage single-ended ring, `vhi` from vc-controlled PMOS, `efx_pll96_vco_ls4` with single cross-coupled `special_nfet_01v8` holders, symbol pin order), with one change: **each ring stage is now one `efx_pll96_vco_inv8`** (x0…x4) instead of two parallel `efx_pll96_vco_inv4`. inv8 = NMOS 10.08/0.44 nf=8, PMOS 38.88/0.44 nf=8, PMOS source on `vhi`, body on `vdd`: the same total width as 2 × inv4 (4 × 1.26 / 4 × 4.86).
- **No dummy devices in inv8.** The user removed the diode-connected dummies MP2 (2 × 4.86/0.44, `y`–`vhi`) and MN2 (2 × 1.26/0.44, `y`–`gnd`) from both schematic and layout at 23:24 (+4.9 % frequency in schematic, +3.9 % in PEX).

## 1. What landed this session (uncommitted)

- **User, schematic:** `xschem/efx_pll96_vco_inv8.sch/.sym` (new, untracked; last saved 23:24:22); `efx_pll96_vco.sch` uses 5 × inv8 (saved 22:50); `efx_pll96_vco_ls4.sym` edited (22:44). `sim/tb_efx_pll96_vco.spice` re-netlisted 23:24:42, checks pass.
- **User, layout (all untracked):** `mag/efx_pll96_vco_inv8.mag` (last saved 23:23:50) with device cells `nmos_n7_f8_l440_tl_tr`, `pmos_n27_f8_l440_tl_tr` (+ f4/f10 variants from earlier tries); `mag/efx_pll96_vco_ring5.mag` (23:26, 5 `use` lines; started, not LVS'd).
- **Me:** `make pex CELL=efx_pll96_vco_inv8` (PEX=c) four times as the layout changed; last LVS **match** (16 devices = 8 + 8 fingers, 5 nets), output `lvs/pex_c/efx_pll96_vco_inv8.spice` (git-ignored). No repo files edited.
- Layout fixes along the way (user): 22:21 layout had a floating metal1 strip (`rect 720 180 2016 252`, over the bottom NMOS gate contacts with no `viali`) → removed at 23:00; 23:06 edit reduced `a`–`y` overlap; 23:24 dummies removed.

## 2. Current state / results

All runs: one transient each, scratch copy of the fresh `sim/tb_efx_pll96_vco.spice` with only `tt`, `temp=27`, `VC` changed and `plot` commented (the committed testbench says **ff_ll, 125 °C, VC=0**). `tst = 000`, `en = 1.8 V`, `CP = 20f` on `vcop`/`vcon`. PEX runs delete the schematic `.subckt efx_pll96_vco_inv8` and `.include` the extracted one (ports match: `a y gnd vdd vhi`); `ls4`, `dbuf` and inter-stage wiring stay schematic. Each run ~25 s.

| Run (tt, 27 °C) | f (MHz) | period | I(vdd_vco) µA | I(vdd) µA | vhi avg |
|---|---|---|---|---|---|
| schematic, with dummies, VC = 0 | 177.95 | 5.620 ns | 148.7 | 31.5 | 1.342 |
| schematic, with dummies, VC = 0.85 | 104.87 | 9.535 ns | 83.1 | 16.2 | 1.230 |
| PEX 23:00 (floating m1 removed), 0.85 | 90.09 | 11.100 ns | 83.6 | 14.6 | 1.229 |
| PEX 23:06 (less a–y overlap), 0.85 | 90.43 | 11.059 ns | 83.4 | 14.6 | 1.229 |
| **PEX 23:24 (no dummies), 0.85** | **93.93** | 10.646 ns | 83.1 | 14.6 | 1.229 |
| **schematic 23:24 (no dummies), 0.85** | **110.05** | 9.087 ns | 83.2 | 16.6 | 1.229 |

- **Layout penalty inside inv8 alone: −14.6 %** (110.05 → 93.93 MHz). Inter-stage wiring and ls4/vco layout will add more.
- 96 MHz at tt now sits slightly below vc = 0.85 V in PEX (93.9 MHz there; Kvco is negative, ~−210 MHz/V), still inside the 0.25–0.75 × VDD lock window.
- `vcop` full rail (−0.01…1.84 V) in all runs; ring node `xvco.x0` ≈ −0.14…1.37 V.

Extracted caps of the current inv8 (fF): `a–y` 2.686 (Miller), `a–gnd` 3.588, `a–vhi` 1.302, `a–vdd` 0.766, `y–vhi` 1.886, `y–gnd` 0.860, `y–vdd` 0.472, `vhi–vdd` 1.769, `vhi–gnd` 1.048, `vdd–gnd` 6.069. Removing the dummies cut `y`-to-rail cap by ~1.3 fF but `a–gnd` rose 0.56 fF; `a–y` barely moved (2.71 → 2.69).

### Verify

```
cd /home/ejf/Projects/sky130_efx_ip__pll96
nix develop ~/nix-efx -c make pex CELL=efx_pll96_vco_inv8   # "LVS efx_pll96_vco_inv8: match", "wrote lvs/pex_c/..."
grep -v '^\*' lvs/pex_c/efx_pll96_vco_inv8.spice | grep '#'  # no output = no unnamed layout nodes (a floating island shows up as e.g. m1_720_180#)
nix develop ~/nix-efx -c make sim/tb_efx_pll96_vco.spice     # up to date / "netlist", no FAIL
```

## 3. What's still to do

1. **Reduce inv8 layout parasitics or re-size** (user's call): the biggest terms are `a–gnd` 3.6 fF and `a–y` 2.7 fF (Miller, counts ~2×). Re-extract + one PEX run at vc 0.85 per iteration (~1 min with the recipe in §5).
2. **Ring5 / full VCO layout:** `mag/efx_pll96_vco_ring5.mag` is started; then ls4 (with `special_nfet_01v8` M15/M17), vhi PMOS + poly resistors, test/enable logic, top `efx_pll96_vco.mag` (still the old 3-stage design, as are `_ring3`, `_dlycell`, `_ls`, `_tailunit` mags and `lvs/pex_c/efx_pll96_vco.spice`). Then LVS/PEX of the whole VCO and a vc sweep on PEX.
3. **Tuning curve on the inv8 schematic** not re-run; the superseded §2.1 curve (inv4 × 2) is electrically the same total width and its vc 0.85 point (103.5 MHz, before the dummy changes) is close to today's 104.87, so it should still hold for the with-dummies version; no-dummies curve unverified.
4. **Carried from the superseded pickup (unchanged):** 7-mode schematic regression with the new VCO (new baseline; ask first); ss_hh start-up dead zone at vc = VDD (48 T_REF, spec ~60) — fix or accept; VCO corner sweeps; `vcop` duty ~41.8 % (source unknown); cleanup of unused cells `_inv1`, `_inv2`, `_inv4` (now unused too), `_ls`, `_dlycell`, `tb_efx_pll96_vco_ls`; PEX regression items from 12-02; `make lvs CELL=efx_pll96_lpf` pin-matching failure; CLAUDE.md layout-builder docs. Details in the superseded pickup §2.5–2.7 and §3.
5. `efx_pll96_vco_inv` and `_ls2` no longer exist (deleted by the user; never committed).

## 4. Gotchas hit this session (with causes)

- **A floating metal island passes LVS but kills the sim.** An unconnected metal1 strip touches no device terminal, so netgen matches; ext2spice still emits it as a node (`m1_720_180#`) with only coupling caps. ngspice: "singular matrix: check node xvco.x4.m1_720_180#", gmin and source stepping fail, the transient crawls at ~7 cores (stopped after 3 min vs 25 s normal). After every `make pex`, grep the result for `#` node names before simulating.
- The committed VCO bench is ff_ll / 125 °C / VC = 0; tt runs need a scratch copy (don't edit the bench without asking).
- Two editor sessions stay open all day: an interactive xschem started detached (`xschem -b`, pid 1466112: `-b` is `--detach` per `man xschem`, stdio on /dev/null — the superseded pickup's §3 item 8 guess of a hung batch job was wrong) and magic under tkcon (pid 2173274, cwd `mag/`, holds inv8). Per memory `renetlist-before-sim.md`, ask the user to save before netlisting/extracting.

## 5. Scratch (session-specific; a reboot clears it)

`/tmp/nix-shell.sejvHP/claude-1000/s/207493023834/scratchpad/vco_tt/` (has a copy of `sim/.spiceinit`):
- `tb_vco_tt.*` (VC 0), `tb_vco_tt_vc085.*` (schematic with dummies), `tb_vco_tt_vc085_pex.*` (23:00 layout; the stalled 22:21 run was overwritten), `_pex2.*` (23:06), `_pex3.*` (23:24), `_sch3.*` (schematic 23:24). Each `.spice` / `.out` / `.raw`.
- `inv8_pex_c.spice` (current), `inv8_pex_c_prev.spice` (23:00), `inv8_pex_c_prev2.spice` (23:06).
- `post.sp` -- loads a raw (`load` line) and measures periods, swing; edit the `load` line per run.
- PEX deck recipe: `sed` on `sim/tb_efx_pll96_vco.spice`: `ff_ll`→`tt`, `temp=125`→`27`, `VC=0.0`→`0.85`, comment `plot`, rename the `write` raw, delete `/^\.subckt efx_pll96_vco_inv8 /,/^\.ends/`, and add `.include <inv8_pex_c.spice>` after line 1 only (a pattern on `sch_path` matches several lines).

Superseded pickup's scratch (`.../-home-ejf-Projects-sky130-efx-ip--pll96/7efd244e-.../scratchpad/`) is listed there.

## 6. References

- Prior pickup: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-03-vco-5stage-ring-ls4-16mhz-lock.md`
- Cells: `/home/ejf/Projects/sky130_efx_ip__pll96/xschem/efx_pll96_vco_inv8.sch`, `/home/ejf/Projects/sky130_efx_ip__pll96/mag/efx_pll96_vco_inv8.mag`, `/home/ejf/Projects/sky130_efx_ip__pll96/mag/efx_pll96_vco_ring5.mag`
- Layout method: `/home/ejf/Projects/sky130_efx_ip__pll96/mag/README.md`
- Memory: `renetlist-before-sim.md`, `run-only-what-asked.md`, `scratch-decks-need-spiceinit.md`, `verify-process-before-claiming.md`

## 7. Recommended next-session opening move

From `/home/ejf/Projects/sky130_efx_ip__pll96`: `git status --short`, `pgrep -a '[x]schem'; pgrep -af '[m]agic.tcl'`, and `ls -lt mag/*.mag xschem/*.sch | head`. If `efx_pll96_vco_inv8.mag` or `.sch` is newer than 23:24, ask the user to confirm it's saved, then `make pex CELL=efx_pll96_vco_inv8`, grep for `#` nodes, and repeat the PEX run at tt, vc 0.85 V (§5 recipe) to compare with 93.93 MHz (schematic 110.05). Then ask whether the next step is more inv8 parasitic work or ring5 layout.
