# Fresh-context pickup -- design review of the PLL; README now describes the five-stage ring; 7-mode schematic regression on the inv8 VCO is running; ls4 level-shifter assessment

**Written**: 2026-12-04 00:25, superseding `pickup-2026-12-03-vco-inv8-layout-pex.md` (now in `superseded/`; its open items are carried into §3).
**Repo**: sky130_efx_ip__pll96, branch `main`, level with `origin/main`.
**HEAD**: `77f901a` -- "Updated VCO to 5-stage ring; improved level shifter design." Everything below is uncommitted.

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
  3. The regression baseline is stale (being re-run, §2).

  Suggested improvements:
  - a 2-bit `vhi` current trim using two of the three spare digital controls (21 of 24 used);
  - re-centring tt 96 MHz to about 0.5 VDD after PEX;
  - optionally, ring PMOS bodies tied to `vhi`;
  - a supply-pushing run and one jitter run.

  None of these were decided by the user.
- **`README.md` (me, at the user's request):**
  - The VCO paragraph now describes a five-stage single-ended ring: a PMOS current source controlled by `vc` feeds the ring supply node, and a level shifter goes into the divider domain.
  - Power row comment: 305 µW (170 µA: `vdd_ref` 29, `vdd_vco` 76, `vdd_div` 64), pre-layout, tt, 27 °C, 16 MHz input, from the 12-03 `sim/top_reg_16.out`. It says the other inputs are not yet simulated with the five-stage ring.
  - `vdd_vco` pin: "110 uA (pre-layout sim: 76 uA at 96 MHz)".
  - Spec values unchanged (378 µW, 210 µA; pin budgets).
  - `doc/pll96_diagram.png` was not checked and may still show the old VCO.
  - **Update the power comment when §2 finishes** (all 7 modes).
- **`sim/tb_efx_pll96_top_reg.spice` re-netlisted** 12-04 00:15 and passed both checks. Schematics were last saved 12-03 23:24 (`efx_pll96_vco_inv8.sch`); the user confirmed xschem was saved. The deck contains 5 × `efx_pll96_vco_inv8` with 2 transistors each (dummies removed).
- **ls4 level-shifter assessment (chat only):** §3 item 4.
- **Not mine:** `mag/efx_pll96_vco.mag` shows as modified, saved by the user 12-04 00:14 (top VCO layout work, magic pid 2173274 open).

## 2. Current state -- 7-mode schematic regression running

- **Launched** 12-04 00:15 as background task `bl73y5d2w`. It runs 7 parallel `ngspice` processes, 1 thread each, through `xargs -P 7` over `run1.sh`.
- **Estimated time:** 3–4 h, with the 4 MHz mode last. This is unverified.
- **Run directory:** `/tmp/nix-shell.sejvHP/claude-1000/s/743986255387/scratchpad/reg_1204/`
  - `frozen_tb.spice` is the frozen deck.
  - `m<F>/` has one directory per mode, holding the deck, `config.inc` = `config_<F>.inc`, and `.spiceinit` with `set num_threads=1`.
  - `run1.sh <F>` runs one mode and then copies `top_reg_<F>.{out,raw}` into `sim/`, overwriting the 12-01 results (12-03 for 16 MHz).
- **Task log:** `/tmp/nix-shell.sejvHP/claude-1000/-home-ejf-Projects-sky130-efx-ip--pll96/7efd244e-d752-4e8e-aab8-b22f41bf7837/tasks/bl73y5d2w.output`. It holds one `start` line per mode and a `done <F> <time> LOCK ...` line as each finishes.
- **Design under test:** the schematic as of 12-03 23:24, tt, 27 °C, VDD 1.8 V. This is the first full regression with the five-stage inv8 ring; until now only 16 MHz had been run, and on the inv4 × 2 ring.

### Verify

```
pgrep -a '[n]gspice'                                    # 7 processes while running
cat <task log above>                                    # done lines with LOCK pass|fail
grep -h LOCK /home/ejf/Projects/sky130_efx_ip__pll96/sim/top_reg_{4,5,6,8,10,12,16}.out   # 7 x "LOCK pass", check vc/vdd and f_err
grep -hE '^idd_(ref|vco|div) ' /home/ejf/Projects/sky130_efx_ip__pll96/sim/top_reg_*.out  # for the README power comment
ls -lt /home/ejf/Projects/sky130_efx_ip__pll96/xschem/*.sch | head -3   # anything newer than 12-03 23:24 means the runs are stale
```

Previous (12-01, old VCO) results, for comparison:

- `vc` was 0.861–0.877 V in every mode, and all passed.
- `idd_ref` was 16.1 µA at 4 MHz, rising to 20.9 µA at 12 MHz; at 16 MHz it was 29.0 µA (12-03 run).
- `idd_vco` was 76–81 µA and `idd_div` 61–65 µA.

## 3. What's still to do

1. **Collect the regression results** (§2). Report LOCK, `f_err`, `vc`/VDD, `vc_pp`, settling and currents per mode. Check whether any schematic changed during the run. Then update the README power comment with the 4–16 MHz range.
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
4. **ls4 level-shifter margin**, offered and not run (ask first; about 1 min each):
   - **How it works.** Each side is a NAND of two same-polarity taps (`y1` = NAND(`x4`,`x2`), `y2` = NAND(`x3`,`x1`)), with a cross-coupled PMOS header (M3/M5) in series with input-gated PMOS (M4∥M11, M6∥M13), plus NMOS holders M15/M17. It acts as an SR latch with non-overlapping windows of about 0.3 T. It runs between `vdd_div` and `gnd_vco`.
   - **Why it is robust:** no static current, no stuck states, the holders don't fight transitions, and it holds state when the ring stops.
   - **What is unchecked:** the ratioed flip at the `sf` corner (slow NMOS, fast PMOS) with low `vhi`, `vdd_div` = 1.89 V and `vdd_vco` = 1.71 V. Only matched ss_hh/ff_ll corners have been run. A missed toggle could cause runaway to the fast rail.
   - **Proposed runs:** a VCO-bench run at that corner, stepping `vdd_div` up to failure, plus the same at `vc` = 0.
   - **Minor:** the output inverters M23/M12 return the load current to `gnd_vco`; they could go to `gnd_div`.
5. **Carried from the superseded pickup, unchanged:**
   - VCO corner `vc` sweeps;
   - no-dummy inv8 tuning curve on the schematic;
   - cleanup of the unused cells `_inv1`, `_inv2`, `_inv4`, `_ls`, `_dlycell`, `tb_efx_pll96_vco_ls`;
   - PEX regression items from 12-02;
   - the `make lvs CELL=efx_pll96_lpf` pin-matching failure;
   - CLAUDE.md docs for the layout builders;
   - lvdig submodule dirty files (12-03 pickup §3 item 6).

## 4. Gotchas

- Two editor sessions stay open: an interactive xschem (`xschem -b` = detach, pid 1466112) and magic under tkcon (pid 2173274, cwd `mag/`). Per memory `renetlist-before-sim.md`, ask the user to confirm saves before netlisting or extracting.
- The background task's log prints a mode's `start` line only once `xargs` flushes it; check `pgrep` for the actual process list.

## 5. References

- Prior pickup: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-03-vco-inv8-layout-pex.md` (inv8 PEX numbers, PEX deck recipe in §5)
- Before that: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-03-vco-5stage-ring-ls4-16mhz-lock.md` (tuning curve, worst-PVT locks, Kvco across corners, ls4 iterations)
- Loop-filter design: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pll-filter/pll-filter.ipynb` (fug about f_ref/15–20, phase margin about 55°, C1 4 pF, C2 36 pF, R2 40 kΩ at Kvco 226 MHz/V)
- Memory: `settled-design-concerns.md`, `renetlist-before-sim.md`, `run-only-what-asked.md`, `ngspice-threads-parallel.md`, `spec-margin.md`

## 6. Recommended next-session opening move

Run `pgrep -a '[n]gspice'` and read the task log (§2). If all 7 are done, `grep LOCK sim/top_reg_*.out` for the seven modes and check `ls -lt xschem/*.sch | head -3` against 12-03 23:24. Report the per-mode table, then update the README power comment with the measured 4–16 MHz range, following memory `spec-margin.md`: the spec stays, and the sim result goes in the comment. If the runs died (for example, after a reboot cleared the scratchpad), ask the user before relaunching, then re-netlist first.
