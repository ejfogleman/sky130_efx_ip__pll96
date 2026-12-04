# Fresh-context pickup -- new 5-stage single-ended VCO with 4-tap level shifter (ls4): tt sweep, level-shifter iterations, 16 MHz lock pass at tt and worst PVT, slow-corner start-up dead zone

**Written**: 2026-12-03 (updated 17:15 with §2.5–2.7: worst-PVT locks, corner Kvco, ss_hh start-up), superseding `pickup-2026-12-02-pex-regression-chp-bias-caps.md` (now in `superseded/`; its open items are carried into §3).
**Repo**: sky130_efx_ip__pll96, branch `main`, level with `origin/main`.
**HEAD**: `92b5ad3` -- "pfd, outbuf layout". Nothing from 12-02 or 12-03 is committed; the 12-02 pickup and the 12-01 pickup move are staged only.

Commit only when the user asks; end commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

**Background:** `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md` (tools, `make`, regression flow). Tools come from `nix develop ~/nix-efx`. Schematic edits are the user's; I ran netlists and sims and made only the testbench text fixes listed in §1.

## 0. Decisions settled (user) -- don't re-litigate

- **VCO architecture:** 5-stage single-ended ring (replaces the 12-01 3-stage differential ring built from `efx_pll96_vco_dlycell`). Each stage is two `efx_pll96_vco_inv4` in parallel (`x1[1:0]` … `x6[1:0]`), powered from `vhi`. `vhi` comes from the vc-controlled PMOS `MP1[4:0]` (pfet_01v8_lvt W=23.76 L=2.38 nf=4 mult=2) with poly degeneration resistors `RD0..RD3[4:0]`. Test-mode and enable circuitry unchanged.
- **Level shifter `efx_pll96_vco_ls4`:** 4 taps (a4..a1 = x4, x3, x2, x1), outputs `y` → `outp`, `y_b` → `outn`. Input stacks in their original order (the a4↔a2 / a3↔a1 swap was tried and reverted).
- **Low-level holder on y1/y2 = one cross-coupled NMOS per side** (M15: y1←gate y2, M17: y2←gate y1), `special_nfet_01v8` W=0.36 L=0.15, source to gnd. The user's reasoning: no inverter bus-holder is needed, only something to keep y1/y2 low while their pull-down paths are off. The full inverter latch (+8.7 µA on vdd) and the stacked weak latch were tried and dropped.
- **Output inverters** `y`/`y_b`: NMOS 2×0.45, PMOS 3×1.08 on **both** sides (M23/M24, M12/M14). M14 was 2× by mistake; the user fixed it.
- **VCO symbol pins** (subckt order): `vdd_vco vc vdd outp gnd_vco tst[0] tst[1] tst[2] en outn`. In `efx_pll96.sch` `vco_outp` drives outbuf and div_f; `vco_outn` is a noconn.

## 1. What landed this session (uncommitted; user's schematic edits unless noted)

- **User:** new cells `efx_pll96_vco_inv4`, `efx_pll96_vco_ls4` (+ unused experiments, §3 item 5); `efx_pll96_vco.sch/.sym` rewritten (5-stage, 2× stages, ls4, outp/outn); `tb_efx_pll96_vco.sch` gets `vcon` load back (C2).
- **Me, testbench text only (netlists verified identical or checked):**
  - `tb_efx_pll96_vco.sch`: removed a stray `value="* ejf_delaycell test … CP=10f"` property from the `title_efx.sym` instance `l1` (it was on the instance since the first commit d50341c; title blocks don't netlist it); renamed the `s1` code-block header to `* vco test`; deleted the stale "Approximate VCO range" text (70.8 MHz @ 0.9 V, 122 MHz @ 0.6 V; it described neither the 12-01 nor the 12-03 VCO).
  - `tb_efx_pll96_top_reg.sch`, `tb_efx_pll96_top.sch`, `tb_efx_pll96_top_template.sch`: the `save xpll.xvco.x0p … x2n` line (old ring nodes) → `save xpll.xvco.x0 xpll.xvco.x1 xpll.xvco.x2 xpll.xvco.x3 xpll.xvco.x4`. Without it `netlist_check.py` fails with `stale-save`.
- All `sim/tb_efx_pll96_{vco,top,top_reg,top_template}.spice` re-netlisted and passing the checks (12-03 ~12:00).
- **Me, results in `sim/` (git-ignored):** `top_reg_16_ss_hh.{out,raw}` and `top_reg_16_ff_ll.{out,raw}` overwritten with the 12-03 VCO worst-PVT runs (§2.5); the 11-26 originals (old VCO) are in scratch `top16_pvt_prev/` (§5). `sim/config.inc` = `config_16.inc`.

## 2. Current state / results

All VCO-bench runs below used a scratch copy of the fresh `sim/tb_efx_pll96_vco.spice` with only `tt` / `temp=27` / `VC` changed (the committed testbench still says **ff_ll, 125 °C, VC=0**). Output load is `CP=20f` on each of `vcop`, `vcon`.

### 2.1 Tuning curve, tt 27 °C (final ring, 2× stages; ls4 version of ~09:25)

| vc (V) | 0.3 | 0.4 | 0.5 | 0.6 | 0.7 | 0.8 | 0.9 | 1.0 | 1.1 | 1.2 |
|---|---|---|---|---|---|---|---|---|---|---|
| f (MHz) | 170.0 | 166.1 | 159.8 | 149.6 | 133.9 | 114.0 | 92.9 | 71.5 | 50.5 | 30.8 |
| I(vdd_vco) µA | 152 | 147 | 140 | 130 | 113 | 94 | 73 | 54 | 36 | 21 |

96 MHz at vc ≈ 0.885 V (0.49 VDD); Kvco ≈ −210 MHz/V there, nearly linear 0.8–1.1 V. (With 1× stages the curve was 253 → 55 MHz, 96 MHz at 1.08 V, ~355 MHz/V; the user then doubled the stages.)

### 2.2 Level-shifter iterations, tt, vc = 0.85 V (all 103.5 MHz, I(vdd_vco) ≈ 82.8 µA)

| ls4 variant | I(vdd) µA | vcop duty | vcop↑ → vcon↓ | vcop tr/tf | vcon tr/tf |
|---|---|---|---|---|---|
| no holder | 17.8 | 41.6 % | 132 ps | | |
| inputs swapped (dropped) | 17.2 | 41.3 % | 117 ps | | |
| full inverter latch | 26.5 | 41.3 % | 112 ps | | |
| stacked weak inverter latch | 22.2 | 41.7 % | 144 ps | | |
| stacked x-coupled NMOS, big out inv | 18.5 | 41.7 % | 142 ps | 150/86 ps | 149/87 ps |
| single x-coupled NMOS, small out inv, M14 2× | 15.8 | 41.7 % | 136 ps | 159/137 ps | 188/134 ps |
| **final: single NMOS, M14 = M24 = 3×** | **16.1** | **41.8 %** | **148 ps** | **159/138 ps** | **159/137 ps** |

Rise/fall are 10–90 %. Duty is ~41.5 % in every variant: it is set upstream of the ls4 output stage (ring or ls4 input stacks); cause not investigated.

### 2.3 Top-level lock, 16 MHz ref (N=6, R=1), tt, schematic netlist of ~11:56

`sim/top_reg_16.{out,raw}` (overwritten; 12-01 run saved in scratch §5). 28 min, 8 threads.

| | 12-01 VCO | 12-03 VCO |
|---|---|---|
| LOCK | pass | **pass** |
| f_out / f_err | 96.026 MHz / +2.7e-4 | 95.982 MHz / −1.9e-4 |
| vc (vc/VDD) | 0.877 (0.487) | 0.884 (0.491) |
| vc_pp last 2 µs | 0.57 mV | 0.69 mV |
| vc_repl − vc | −0.80 mV | −0.89 mV |
| settle to ±1 % VDD | 2.50 µs (40 T_REF) | 2.44 µs (39 T_REF) |
| I vdd_vco / vdd_div / vdd_ref | 77.5 / 63.5 / 29.0 µA | 76.3 / 64.4 / 29.0 µA |

"Dynamic gmin stepping failed" at OP in both runs; true gmin stepping completed.

### 2.4 Kvco, 12-01 vs 12-03 (from the two lock transients, no new sim)

Per-period frequency vs period-averaged vc during acquisition: **12-01 ≈ 245 MHz/V, 12-03 ≈ 213 MHz/V** near lock (fit 0.80–0.97 V); ±5 %. The method reproduces the 12-03 standalone sweep (211 MHz/V). So the new VCO lowers loop gain ~13 %. The old VCO was also less linear (≈248 → 210 MHz/V from 0.83 to 1.05 V).

### 2.5 Top-level lock at worst PVT, 16 MHz ref (same netlist as §2.3)

Scratch decks = fresh `sim/tb_efx_pll96_top_reg.spice` with only corner / `temp` / `VDD` changed; two parallel runs at 4 threads each. Design corners: VDD ±5 %, 0–125 °C.

| | ss_hh, 0 °C, 1.71 V | ff_ll, 125 °C, 1.89 V |
|---|---|---|
| LOCK (12-03 VCO) | **pass** | **pass** |
| f_err | −2.4e-5 | −8.9e-4 (limit 2.5e-3) |
| vc (vc/VDD) | 0.625 (0.365), 197 mV above the 0.25·VDD limit | 1.259 (0.666), 159 mV below the 0.75·VDD limit |
| vc_pp last 2 µs | 1.27 mV | 1.95 mV |
| settle | 3.00 µs (48 T_REF) | 1.26 µs |
| 11-26 old VCO, same corner | pass, vc 0.588, settle ≈ 26 T_REF | pass, vc 1.274 |

### 2.6 Kvco across corners (from the lock transients, no new sim; ±5–10 %)

| MHz/V near lock | ss_hh | tt | ff_ll | ff/ss |
|---|---|---|---|---|
| 12-03 VCO | ~185 (fit 0.565–0.715 V: 183) | ~213 | ~225 | 1.22 |
| 12-01 VCO | ~150 (noisy, few points) | ~245 | ~278 | 1.85 |

The new VCO's gain spread over PVT is about ±10 % (old: 1.8×). At ss_hh it flattens below ~0.6 V (~164 MHz/V at 0.55–0.61 V). Script: scratch `kvco/kvco2.py <raw> <vc_lock>`.

### 2.7 Why ss_hh settles slowly: start-up dead zone (from `sim/top_reg_16_ss_hh.raw`, no new sim)

Not Kvco or loop dynamics. In all three 12-03 runs the transient starts with **vc = VDD** (the VCO's slow end; DC operating point). At ss_hh that gives `vhi` ≈ 0.87 V and the 5-stage ring **does not oscillate** (all ring nodes static at 0.21 V, `vco_outp` = 0). With no `clk_divf` edges the charge pump slews vc down at ~0.54 V/µs; the ring starts as `vhi` passes ~0.95 V (vc ≈ 1.28 V, 0.7 µs), first full-swing `vco_outp` edge at 0.99 µs (vc 1.13), first `clk_divf` edge at 1.56 µs. Acquisition + linear settling after that take ~1.45 µs (23 T_REF), similar to the old VCO's total.

| run | vc(0) | first VCO edge | first clk_divf edge | settled |
|---|---|---|---|---|
| ss_hh, 12-03 | 1.71 | 0.99 µs | 1.56 µs | 3.00 µs |
| tt, 12-03 | 1.80 | 0.66 µs | 0.72 µs | 2.44 µs |
| ff_ll, 12-03 | 1.89 | 0.29 µs | 0.79 µs | 1.26 µs |
| ss_hh, 12-01 (old) | 0.00 | 0.08 µs | 0.04 µs | ≈1.6 µs |

Unverified: why vc(0) went from 0 (old runs) to VDD (new VCO, chp edits or PFD/divider OP state could each do it); the 0.57 µs from first VCO edge to first `clk_divf` edge (perhaps `div_f` starting at an arbitrary count, up to 32 VCO cycles). In silicon power-up could land at vc = VDD, so this run is the relevant worst case: 48 T_REF still meets the ~60 T_REF spec, with 12 T_REF margin.

Fix options (user's call, none tried): a `vhi` floor so the ring always oscillates (small always-on pull-up / minimum-current leg); reset the loop filter toward gnd (fast end) at enable; or accept it.

### 2.8 Verify

```
cd /home/ejf/Projects/sky130_efx_ip__pll96
make sim/tb_efx_pll96_vco.spice sim/tb_efx_pll96_top_reg.spice   # both "netlist", no FAIL
grep LOCK sim/top_reg_16.out          # LOCK pass N= 6 R= 1 ... f_out= 9.59818E+07 ... vc= 0.884448
```

## 3. What's still to do

1. **7-mode schematic regression with the new VCO** (`make sim`, re-check for open editors / newer schematics, then `cd sim && ./top_reg.sh` or 7 parallel 1-thread runs, ~3 h). Only 16 MHz has been run. This also becomes the new baseline the 12-02 pickup asked for (chp 1×1, no MNCAP1/2, lvdig 6807d30). Ask the user before launching (memory `run-only-what-asked.md`).
2. **Slow-corner start-up dead zone (§2.7):** decide whether to fix (vhi floor or loop-filter reset) or accept 48 T_REF. Offered but not run: VCO-bench sweep at ss_hh 0 °C 1.71 V, vc 1.0–1.71 V, to find the oscillation threshold directly (~1 min). Ask first.
2a. **VCO corner sweeps:** the worst-PVT locks (§2.5) show 96 MHz inside range at both extremes (vc 0.625 / 1.259 V); a full vc sweep at ss/ff on the VCO bench (default ff_ll / 125 °C / VC=0, never run this session) is still open. Ask first.
3. **Duty cycle ~41.8 %** on vcop (vcon high ~61 %): find the source (ring stage asymmetry vs ls4 input stacks). Matters if anything uses the 96 MHz edge pair; the /2 output is unaffected.
4. **VCO layout is stale:** `mag/efx_pll96_vco.mag` (and `_ring3`, `_dlycell`, `_ls`, `_tailunit`) are the old 3-stage design; `lvs/pex_c/efx_pll96_vco.spice` too. New layout needed for inv4, ls4 (with `special_nfet_01v8` M15/M17) and the 5-stage ring, then LVS/PEX.
5. **Cleanup decisions (user):** unused cells `efx_pll96_vco_inv`, `_inv1`, `_inv2`, `_ls` (modified), `_ls2` (only in `tb_efx_pll96_vco_ls.sch`), `_dlycell` (gutted: 2 devices left, no instances); untracked `tb_efx_pll96_vco_ls.sch` / `sim/tb_efx_pll96_vco_ls.spice`.
6. **lvdig submodule is dirty:** `xschem/sky130_efx_lvdig__clkinv_1.sch` (12-02 17:55) and `nand2_2.sch` (12-02 14:13) have wire-only reshuffles, not from this session. Revert in the submodule or make them upstream in `~/Projects/sky130_efx_ip__lvdig` (memory `edit-deps-in-own-repo.md`).
7. **Carried from 12-02:** re-run the PEX regression against the new baseline (needs new vco PEX); div_f code sweep on PEX; PEX corners; chp `ibnp_1u` reference noise; switching noise folding; `make lvs CELL=efx_pll96_lpf` pin-matching failure; CLAUDE.md should document the layout builders.
8. A batch `xschem -b` (pid 1466112, cwd `xschem/`, started 12-02 11:29) has been running for over 24 h with no GUI; probably a hung batch job. Harmless to netlisting; the user may kill it.

## 4. Gotchas hit this session (with causes)

- **W = 0.36 µm NMOS needs `model=special_nfet_01v8`.** With `nfet_01v8`, ngspice stops: "could not find a valid modelname" (even though the tt pm3 file lists a 0.36–0.39 bin). The lvdig flops use the special model on the `nfet3_01v8.sym` symbol; it covers W 0.36–0.42, L 0.15–0.18. lvdig's xschemrc (loaded by ours) relaxes xschem's size check for it.
- **Stale `save` names fail the netlist check** (`stale-save`) when a subcell's internal nodes change; three top-level benches carried the old ring's `x0p…x2n`.
- **A wire landing between two symbol pins** (out wire at y = −230 between ls4's `y` −240 and `y_b` −220) netlists as unconnected; the check reports `port-unused` and `floating`.
- `sim/.spiceinit` has no `num_threads`; for parallel scratch runs append `set num_threads=1` to a copied `.spiceinit`.
- Raw-file vector names are `v(xpll.vc)`, not `xpll.vc` (for the Python reader).

## 5. Scratch (session-specific; a reboot clears it)

Root: `/tmp/nix-shell.sejvHP/claude-1000/-home-ejf-Projects-sky130-efx-ip--pll96/7efd244e-d752-4e8e-aab8-b22f41bf7837/scratchpad/`
- `vco_sweep2/` -- 2× ring vc sweep decks and outputs (§2.1); `vco_sweep/` is the 1× ring sweep.
- `vco_tt_0p85*/` -- the §2.2 variants in order: (none) no holder, `_b` swapped, `_c` full latch, `_d` weak latch, `_e` stacked NMOS, `_f` M14 2×, `_g` final. Each has `tb.spice`, `tb.out`, `tb_efx_pll96_vco_tt_vc0p85.raw`, and `chk.sp`/`y.sp`/`r.sp` measurement scripts.
- `top16_prev/` -- the 12-01 `top_reg_16.{out,raw}` (old VCO).
- `kvco/kvco.py` -- raw reader + f-vs-vc extraction; run with `/home/ejf/Projects/sky130_efx_ip__pll96/.venv/bin/python -I kvco.py <raw>`. `kvco/kvco2.py <raw> <vc_lock>` -- binned Kvco around lock (§2.6). `kvco/trace.py <raw> <t_end>` -- per-T_REF vc, vc2, f, ref-div phase (§2.7).
- `top16_pvt/{ss_hh_0C_1p71,ff_ll_125C_1p89}/` -- worst-PVT decks (`tb.spice`, `config.inc`, `.out`, raw) for §2.5; `top16_pvt/settle/c.sp` settle-time measurement.
- `top16_pvt_prev/` -- the 11-26 `top_reg_16_{ss_hh,ff_ll}.{out,raw}` (old VCO) that the §2.5 runs replaced in `sim/`.
- 12-02 scratch dirs are listed in the superseded 12-02 pickup §5.

`sim/tb_efx_pll96_vco_tt_vc0p85.raw` (final ls4, tt, vc 0.85) is in `sim/` for the user's waveform viewing; `sim/tb_efx_pll96_vco.raw` is an old 12-02 run of the previous VCO.

## 6. References

- Prior pickup: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-02-pex-regression-chp-bias-caps.md`
- VCO: `/home/ejf/Projects/sky130_efx_ip__pll96/xschem/efx_pll96_vco.sch`, `efx_pll96_vco_ls4.sch`, `efx_pll96_vco_inv4.sch`; bench `tb_efx_pll96_vco.sch`
- lvdig special nfet note: `/home/ejf/Projects/sky130_efx_ip__pll96/dependencies/sky130_efx_ip__lvdig/xschem/xschemrc`
- Memory: `renetlist-before-sim.md`, `run-only-what-asked.md`, `ngspice-threads-parallel.md`, `scratch-decks-need-spiceinit.md`, `edit-deps-in-own-repo.md`, `user-does-it-themselves.md`

## 7. Recommended next-session opening move

From `/home/ejf/Projects/sky130_efx_ip__pll96`: run `git status --short`, `git -C dependencies/sky130_efx_ip__lvdig status -s` and `pgrep -a '[x]schem'; pgrep -a '[m]agic'`. Check whether any `xschem/efx_pll96_vco*` file is newer than 12-03 11:44; if so, re-netlist `sim/tb_efx_pll96_vco.spice` and repeat the single tt vc=0.85 run (§2.2 last row) to confirm. Then ask the user whether to address the ss_hh start-up dead zone (§2.7, §3 item 2) before launching the 7-mode schematic regression (§3 item 1) as the new baseline: a VCO change would invalidate that baseline.
