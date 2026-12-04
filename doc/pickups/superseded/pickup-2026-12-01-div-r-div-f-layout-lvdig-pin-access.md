# Fresh-context pickup -- div_r and div_f layouts (DRC/LVS clean), lvdig pin-access fixes, chp fix regression results

**Written**: 2026-12-01, superseding `pickup-2026-11-30-chp-erramp-mn25-fix-step-cap-converged.md`, now in `superseded/`.

**Repo**: sky130_efx_ip__pll96, branch `main`
**HEAD**: `c3e271d` -- "Use latest lvdig library w/ pin updates". The user committed it.
**lvdig submodule**: at `6807d30` -- "Correct pin blockages".

Commit only when the user asks, and end commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

**Background:** `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md`.
- Tools come from `nix develop ~/nix-efx`.
- Run Magic batch in `mag/` as `magic -dnull -noconsole <script>`.
- lvdig's own layout rules are in `/home/ejf/Projects/sky130_efx_ip__lvdig/README.md`, sections "Cell layout rules" and "Using the cells in a layout".

## 0. Decisions settled (user) -- don't re-litigate

**lvdig blocks** (memory `lvdig-route-over-cells.md`):
- Abut the rows so neighbours share a rail.
- Route over the cells: met2 vertical, met3 horizontal, nothing above met3. No met1 routing channels between rows.
- Short in-row met1 is fine where a cell leaves a free band.
- Reach every pin with a standard pad: a 2L met1 pad with mcon on the li label, plus via1.

**Pin placement:**
- div_r:
  - two short rows;
  - clk, en, r[1], r[0] on met2 along the top edge, with clk at the far left;
  - clk_r on met1 at the left edge.
- div_f:
  - 3–4 rows (built with 4);
  - c[4:0] on met2 at the bottom edge;
  - clk and clk_f on met1 at the right edge.
- Both: vdd/gnd as met1 pins on the rails at both edges, with met2 straps tying the rails together.

**Dependencies are edited in their own repo** (memory `edit-deps-in-own-repo.md`):
- Change lvdig in `~/Projects/sky130_efx_ip__lvdig`, on `main`, never in `dependencies/sky130_efx_ip__lvdig`, which sits on a detached HEAD.
- The user commits and pushes lvdig, then bumps the submodule.

**Earlier decisions, still in force:**
- The `top_reg` lock regression runs at the default step. The 10 ps cap is only for wander, spur or sub-mV measurements (memory `top-reg-tmax-numerical-spur.md`).
- MN25's gate is on `mn1g`.
- The toggle start-up stays.
- Never remove MPCAP1.

## 1. What landed

**pll96, committed by the user:**
- **`c3e271d` (2026-12-01):**
  - lvdig bump to `6807d30`;
  - `mag/efx_pll96_div_r.mag`, with its builder `scripts/mag_build_div_r.tcl`;
  - `efx_pll_chp.mag` renamed to `efx_pll96_chp.mag`;
  - the user's new `efx_pll96.mag` top-level floorplan.
  - Also in it: `efx_pll96_lpf.mag` re-saved at a different magscale with its `efx_pll96_vco` instance removed, and timestamp-only changes in `efx_pll96_vco.mag`.
- **`e6be5da`:** the chp error-amp changes (doubled current, MN25 gate on `mn1g`), the pickups, notebook/xlsx, efx.tcl and diff_buf.

**lvdig `6807d30`** (committed by the user in `~/Projects/sky130_efx_ip__lvdig`): every li port of every cell now takes an on-grid standard pad.
- **RESET_B / SET_B on dfrtp/dfrbp/dfstp/dfbbp:**
  - In dfrtp/dfrbp/dfstp, the crowding CLK_N line was narrowed by 0.01 µm (top 1.49 → 1.48).
  - In dfbbp_1, the LO jumper top went 0.60 → 0.58.
- **inv_1 Y and edfxbp_1/edfxtp_1 Q:** the li was widened to 2L at the pin.
- **16 rails-grid cells:** VPWR/VGND labels widened from 0.09 µm to 2L.
- **New checker:** `scripts/check_pins.py` and `make pins`, plus README/CLAUDE.md documentation.

**Uncommitted in pll96:**
- `mag/efx_pll96_div_f.mag`, the div_f layout.
- `scripts/mag_build_div_f.py`, its generator (Python; writes a Magic script in a temp dir and runs it).
- The staged move of the previous pickup, and this file.

## 2. Current state / gate status

### 2.1 div_r: 29.88 × 7.20 µm
- **Rows:**
  - top row, flipped: tap, x3 and2, x1 mux, xdff0, tap;
  - bottom row: tap, x2 mux, xdff1, tap, fillers.
- **Routing:** 4 met3 tracks: en, net2, net4 and net5.
- **Pins:** clk at x 0.18, then en, r[1], r[0] on the top edge.
- **RESET_B** is reached with a via1 onto the flop's own met1 line. A standard pad would now also fit, but it would collide with xdff0's D stub column.

### 2.2 div_f: 51.12 × 13.68 µm, 4 rows

| Row | Cells, left to right |
|---|---|
| R3 | x21 mux, x15 (bit 4), tap, x19, x18, x16 dfxtp, x14 clkbuf |
| R2 | x3, x4, x13, x12 mux, tap, x11 (bit 3) |
| R1 | x7, x10, x17, x9 mux, tap, x8 (bit 2) |
| R0 | x1 mux, x2 (bit 0), tap, x6 mux, x5 (bit 1) |

- **Mid-row taps:** each row has one, because LU.2/LU.3 need every diffusion within 15 µm of a tap. The worst case is now 13.3 µm.
- **Row offsets:** fillers of 2L, 8L and 4L at the start of rows R1–R3, found by search, keep each c[k] met2 column clear of other rows' pins.
- **Routing:** 7 nets on in-row met1, 17 on met3 tracks.
- **Pins:**
  - bottom edge: c[0] at x 5.94, c[4] 6.66, c[2] 17.10, c[3] 19.26, c[1] 28.62;
  - right edge: clk at y 10.62, clk_f at y 10.08.

### 2.3 Verify

From the repo root:
```
make lvs CELL=efx_pll96_div_r     # LVS efx_pll96_div_r: match
make lvs CELL=efx_pll96_div_f     # LVS efx_pll96_div_f: match
python3 scripts/mag_build_div_f.py   # "routed in 1 attempt(s)"; rebuild is identical to the verified cell
(cd ~/Projects/sky130_efx_ip__lvdig && make pins)   # pins: 58 cells, 0 with pin-access errors
```
For DRC, run this in `mag/` with `magic -dnull -noconsole`, once per cell. Expected: 0 for both cells, in both styles.
```
load efx_pll96_div_f
foreach st {drc(full) drc(fast)} { drc style $st; select top cell; drc check; drc catchup; puts "$st [expr {[llength [drc listall why]]/2}]" }
quit -noprompt
```
- Use `drc listall why`: `drc count` misses subcell errors.
- Only `drc(full)` checks LU.2/LU.3.

### 2.4 chp MN25 fix, 7-mode regression (finished 12-01 01:22)

Default step, all LOCK pass. Results are in `sim/top_reg_{4,5,6,8,10,12,16}.{out,raw}`.

| F (MHz) | repl−vc (mV) | f_err | vc_repl pp (mV) | idd_ref (µA) |
|---|---|---|---|---|
| 4 | +0.08 | −2.4e-4 | 1.02 | 16.1 |
| 5 | +0.16 | −3.6e-4 | 0.90 | 16.7 |
| 6 | +0.06 | −2.7e-4 | 0.98 | 17.3 |
| 8 | +0.04 | −8.0e-6 | 1.04 | 18.5 |
| 10 | +0.25 | −4.3e-4 | 1.15 | 19.7 |
| 12 | +0.06 | +1.8e-4 | 0.95 | 20.9 |
| 16 | −0.80 | +2.7e-4 | 1.26 | 29.0 |

The old chp gave −3.0 to −3.2 mV (−4.83 mV at 16 MHz).

These runs used the lvdig netlists from before `6807d30`. The bump changes `sky130_efx_lvdig_c.spice` slightly (narrower met1, a little extra li at 3 pins). Re-netlist before the next regression (memory `renetlist-before-sim.md`).

## 3. What's still to do

1. **Commit div_f** when the user asks: `mag/efx_pll96_div_f.mag`, `scripts/mag_build_div_f.py`, and the pickup move.
2. **PEX and post-layout checks** (offered, not started):
   - `make pex CELL=efx_pll96_div_f` and `make pex CELL=efx_pll96_div_r`;
   - re-run `tb_efx_pll96_div_f` (sweeps every code, prints a `DIVF c= N= idd=` line per code) on the extracted netlist.
3. **`make lvs CELL=efx_pll96_lpf` fails** with "Top level cell failed pin matching".
   - This is not from the lvdig change: lpf uses only lvdig taps, which are unchanged.
   - The committed lpf dropped its VCO instance. Not investigated; the user may want it looked at.
4. **CLAUDE.md:**
   - document the layout builders (`scripts/mag_build_div_r.tcl`, `scripts/mag_build_div_f.py`) and the lvdig routing method;
   - carried: T_SIM +1 µs, toggle start-up, and the step-cap guidance.
5. **Re-netlist before any regression**, since the lvdig `_c` netlist changed.
6. **Carried design items:**
   - VCO disable doesn't stop the ring;
   - replica tracking at high vc (−14 to −29 mV at 1.35 V in the chp bench);
   - charge mismatch doubled to 7–10 nA, unexplained;
   - ±5 % / 0–125 °C corners;
   - slow-corner VCO margin of 83 mV;
   - loop stability at both Kvco extremes;
   - lpf TG Ron across corners;
   - lvdig-include gap in `netlist_check.py`;
   - stale `sdiv_mm_reg`;
   - efx.tcl template sync;
   - capm.10 DRC;
   - `tb_top` and `top_template` still ramp their supplies.

## 4. Gotchas hit this session (with causes)

**Clearances from cell files:**
- Judge clearances on a flattened cell. The parent `.mag` misses device li, and its rects are easy to misread: I wrongly called dfrbp_2's D pin blocked.
- An li stub run down from a flop pin hits the VGND source strip (local y 0–0.63). It shorted D to gnd.

**Magic DRC behaviour:**
- Spacing rules ignore nets: same-net shapes must touch or be at full spacing.
- via2 areas need 0.12 µm between them even within one net. Merge columns less than 3L apart with a met2 bridge and one via2.
- Rails over taps and fillers are met1 obstacles too. Missing them in the router let clk_f short to vdd; LVS caught it.
- LU.2/LU.3 (15 µm to a tap) only appear in `drc(full)`.
- The on-grid via2 recipe: Magic's `via2` area inset 0.04 µm in a 2L box, with met2 running L past it along the column.

**lvdig maintenance:**
- The flop builder scripts don't reproduce the committed port numbers (fixed later by hand in 09fd23d). Edit the `.mag` rects directly, keep the scripts in sync, and verify with a regenerate-and-diff in a scratch copy.

## 5. Scratch (session-specific; a reboot clears it)

Root `<scratch>` = `/tmp/nix-shell.sejvHP/claude-1000/-home-ejf-Projects-sky130-efx-ip--pll96/1950bf6b-c8f0-4d1c-8c0d-d1fb988acbad/scratchpad/`.
- `render.py`: KLayout PNG renderer. Run it as `GDS=... PNG=... klayout -zz -r render.py`.
- `drc_cell.tcl`: the DRC script above. It needs env vars `CELL` and `S`.
- `div_r2.png` and `div_f.png`: renders.
- `efx_pll96_div_{r,f}.gds`: GDS exports.
- `fixreg/`, `chp2x/`, `conv/`: the chp and regression work, already reported.

## 6. References

- Prior pickup: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-11-30-chp-erramp-mn25-fix-step-cap-converged.md`
- lvdig rules: `/home/ejf/Projects/sky130_efx_ip__lvdig/README.md` ("Cell layout rules", "Using the cells in a layout") and `/home/ejf/Projects/sky130_efx_ip__lvdig/CLAUDE.md` ("Pin access").
- Builders: `/home/ejf/Projects/sky130_efx_ip__pll96/scripts/mag_build_div_r.tcl`, `/home/ejf/Projects/sky130_efx_ip__pll96/scripts/mag_build_div_f.py`
- Memory: `lvdig-route-over-cells.md`, `edit-deps-in-own-repo.md`, `magic-drc-listall.md`, `renetlist-before-sim.md`, `top-reg-tmax-numerical-spur.md`.

## 7. Recommended next-session opening move

From `/home/ejf/Projects/sky130_efx_ip__pll96`:
1. Run `git status --short`, and check that `git -C dependencies/sky130_efx_ip__lvdig log -1` shows `6807d30`.
2. Run `make lvs CELL=efx_pll96_div_f` and `make lvs CELL=efx_pll96_div_r`; expect both to match.
3. If the user wants post-layout numbers next, run `make pex CELL=efx_pll96_div_f`, then point `tb_efx_pll96_div_f` at the extracted netlist and compare its `DIVF` lines with the schematic run.
4. Check for open xschem/magic sessions first with `pgrep -a '[m]agic|[x]schem'`.
