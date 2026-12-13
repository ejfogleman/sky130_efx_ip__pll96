# Fresh-context pickup -- 2 µA chp bias verified at tt and lock corners; ff_ll 125 °C cap-bank switch leakage found and fixed with hvt PMOS (option 4b, uncommitted); 16 MHz ff_ll re-run confirms the fix

**Written**: 2026-12-12, superseding `pickup-2026-12-07-chp-dummy-switches-charge-injection.md` (now in `superseded/`; its §2.2–2.3 charge-injection and spur numbers and its §3 open items still apply unless replaced below).
**Repo**: sky130_efx_ip__pll96, branch `main`.
**HEAD**: `b037931` -- "Charge pump bias change (ibpn2u)" (2026-12-11 21:23). That commit includes the 2 µA bias cell, the chp dummy switches, the `ibpn_2u` testbench and README updates, chp layout cells, and `mag/nmos_n4_f1_l150.mag`.

Commit only when the user asks. End commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

**Background:** see `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md` for tools, `make`, and the regression flow. Tools come from `nix develop ~/nix-efx`. The user makes schematic and layout edits. I do netlists, sims, analysis and docs.

**Terms:**
- `chp`: charge pump. `chp_bias`: its bias cell, which takes 2 µA on pin `ibpn_2u`.
  - ibnp = 2 µA·(2+b1)/(1+b0+b2) and ICP = 2.5·ibnp, so `chp_b` 001 gives 5 µA (4–12 MHz) and 011 gives 7.5 µA (16 MHz).
- `lpf`: loop filter, `xschem/efx_pll96_lpf.sch`.
  - `lpf_csc` = 0 (8–16 MHz modes) disconnects the "B" cap banks through transmission gates, leaving them floating. The banks are C1 (on `vc`) and C2 (on `vc2`).
  - `lpf_rsc` selects R taps through PMOS-only switches.
- Corners (memory `vco-corner-choice.md`, `pvt-corner-sets.md`):
  - slow = `ss_hh` / 0 °C / 1.71 V
  - fast = `ff_ll` / 125 °C / 1.89 V

## 0. Decisions settled (user) -- don't re-litigate

- **2 µA bias input at the same current density:** device widths in the bias cell are doubled, the pin is renamed `ibpn_2u`, and `chp_b` codes are unchanged. The configs need no change because `config_*.inc` has no `IB` parameter.
- **lpf switch fix = option 4b.**
  - Csc t-gate PMOS M3 (C2 bank) and M7 (C1 bank) changed `pfet_01v8` → `pfet_01v8_hvt`, W = 1.08 kept, multiplier doubled: M3 9 → 18, M7 1 → 2.
  - The rsc PMOS switches M5 and M8 also became hvt with m = 18.
  - The NMOS (`nfet_01v8_lvt`) is unchanged.
  - Chosen over these alternatives (t-gate sweep, 9-unit switch; bank at 1.84 V for the ff leakage):

    | Option | Peak Ron at ss | Leakage at ff | Why not chosen |
    |---|---|---|---|
    | Old design | 7.3 kΩ | 64 nA | the leak this fix addresses |
    | hvt PMOS at 1× | 26.8 kΩ | 0.28 nA | Ron too high |
    | std NMOS + hvt PMOS | 68.5 kΩ | | dead-zone risk |
    | Std PMOS, L = 0.17 / 0.18 / 0.19 | 9.5 / 11.0 / 12.5 kΩ | 10.5 / 6.2 / 2.2 nA | 10× worse leakage than 4b |
    | **4b (chosen)** | **17.9 kΩ** | **0.65 nA** | |

  - Ron at the operating point is about 0.5 kΩ at ss for every option. The peak sits mid-rail and only matters during acquisition.
- **Scale sky130 devices with `m` or `nf`, never W.** W = 2.16 lands in a different model bin from W = 1.08 and gave non-physical results. See memory `sky130-scale-with-m-not-w.md`.
- **Dropped hypotheses:**
  - MP1C (chp PMOS cascode) in triode at ff: an ICP sweep shows only −0.8 to −1.0 % roll-off.
  - "1–2 GΩ DC leakage on vc": this was a fitting artifact (Re(Y) at 1 kHz is dominated by ω²RC1²).

## 1. What changed this session

**Committed in `b037931` (by the user):** the 2 µA bias work, testbench, README and lvdig cleanup described in the header.
- `mag/efx_pll96_chp_iupdn.mag` now uses the local `mag/nmos_n4_f1_l150.mag`. The untracked lvdig copy was deleted at the user's request.

**Uncommitted (`git status`):**
- `xschem/efx_pll96_lpf.sch` (user, saved 12-12 11:31:30): option 4b, as in §0.
- `sim/tb_efx_pll96_top_reg.spice` (me, 11:33:55, md5 `e0744ba24856f105f4e3d13f84284fbf`): re-netlisted. The diff is only the four lpf switches.
- `sim/tb_efx_pll96_chp.spice` (me): re-netlisted after the user's `net7` → `mp1cg` rename in the chp, which is already committed in the `.sch`. The diff is that rename plus auto-numbered net shifts.
- Not re-netlisted after 4b: `tb_efx_pll96_top`, `tb_efx_pll96_top_template`. Run `make sim` before using them.

## 2. Current state / results

All results are in `sim/` (git-ignored `.out`/`.raw`).

### 2.1 2 µA bias: chp and chp_bias benches

- **chp_bias sweep:** `sim/chp_bias.out`.
  - All 16 codes pass, error +2.4 to +3.9 % at 1.8 V.
  - `vin` 0.707–0.819 V; OFF leakage ≤ 11 pA; ibnpc = ibnp/2 exactly.
- **chp noise (idle, code 001):**
  - 2 µA vs 1 µA is −2.95 dB in-band; the integrated 10 Hz–1 MHz noise falls from 4.79 to 3.48 nA.
  - At 1 µA the bias cell was 91 % of the up-current noise power below 10 kHz.
  - Above ~3 MHz the up current is +1.2 dB at 10 MHz because the `mp1g` pole moved. Doubling MPCAP2 would fix this; the user hasn't decided.

### 2.2 Lock regressions with the 2 µA bias, before 4b

Files are `sim/top_reg_<F>_2u{,_ss_hh,_ff_ll}.out`. All 21 runs pass (7 modes × tt/slow/fast).

| | tt | ss_hh | ff_ll |
|---|---|---|---|
| vc | 0.886–0.904 V | 0.63–0.65 V | 1.257–1.274 V |
| K_vco | −222 MHz/V | −197 | −231 |
| ICP at 001 / 011 | 5.04 / 7.53 µA | 5.11 / 7.64 | 5.45 / 8.07 |
| Lock overshoot | 7–10 % | 7–9 % | 7–16 % |

- **Phase margin, tt** (loop gain from a measured lpf + VCO-gate Z):
  - Continuous: 35.8–44.9°. With the half-period sampling delay: 26–32.5°.
  - ss is lowest and ff is +5 to +8° higher.
  - Crossover sits above the lead centre: f_c/√(f_z·f_p) = 1.04–1.55, worst at 6, 12 and 16 MHz.
  - The VCO tail gate adds ~3 pF to C2.
  - **Open, not acted on:** these margins are lower than the 48–55° in the superseded pickup's §2.6 notebook estimate, which ignored the sampling delay and the parasitic C2.
- **Before 4b at ff_ll in the 8–16 MHz modes:**
  - vc ripple 1.7–2.1 mV.
  - Static phase offset: the down pulse is 520–920 ps wider than up.
  - Cause: the std-Vt csc PMOS leaks ~64 nA from the floating bank (V_SG ≈ 0) into `vc2`.
  - The ff 4–6 MHz modes (csc = 1) don't show it.

### 2.3 Option 4b check: ff_ll 125 °C, 16 MHz

`sim/top_reg_16_4b_ff_ll.{out,raw}`, 28 min, netlist md5 as in §1.

| | Before 4b (`16_2u_ff_ll`) | 4b |
|---|---|---|
| LOCK | pass | **pass** (f_err −168 ppm, within ±2500 ppm) |
| vc | 1.27418 V | 1.27416 V |
| vc_pp (`.meas`) | 1.69 mV | **0.53 mV** |
| Per-cycle vc ripple | 1.53 mV | **0.42 mV** |
| Up − down pulse width | −522 ps | **−51 ps** |
| Current through R, last µs | 54 nA, decaying | **2.2–2.6 nA, steady** |
| vc_repl − vc | +1.35 mV | −2.6 mV |
| idd ref / vco / div | 35.2 / 86.9 / 61.3 µA | 35.2 / 86.8 / 61.4 µA |

- The 4b ripple and offset now match the ff 4–6 MHz modes (−22 ps offset at 6 MHz).

```
grep LOCK /home/ejf/Projects/sky130_efx_ip__pll96/sim/top_reg_16_4b_ff_ll.out   # LOCK pass N= 6 R= 1 ... vc= 1.27416 ... vc_pp= 0.000531411
md5sum /home/ejf/Projects/sky130_efx_ip__pll96/sim/tb_efx_pll96_top_reg.spice     # e0744ba2... unless the schematics changed
```

### 2.4 Scratch (a reboot clears it)

All under `/tmp/nix-shell.zed4qw/claude-1000/s/663213555525/scratchpad/`.

- Directories:
  - `tg/`: the t-gate sweep decks, `tg_<corner>_<opt>`.
  - `pm/`: ICP sweeps, lpf+VCO Z decks and `pm.py` (phase margin).
  - `topreg2u/`, `topreg2uc/`: the tt and corner regression run dirs.
  - `topreg4b/`: the §2.3 run.
  - `brk/`, `brk2/`: the chp noise breakdowns. `brk/rd.py` is the binary raw reader.
- Scripts:
  - `sumreg.py`: regression summary.
  - `ripple.py`: per-cycle vc ripple.
  - `pulses.py`: PFD pulse widths.
  - `os.py`: lock overshoot.

Run them with `/home/ejf/Projects/sky130_efx_ip__pll96/.venv/bin/python` (numpy available, no scipy).

## 3. What's still to do

1. **Confirm 4b in the other modes.** The ff_ll 8 and 12 MHz runs are the remaining leakage cases; tt and ss_hh 8–16 MHz check the higher peak Ron during acquisition.
   - About 6–13 runs of 20–30 min each, at most 8 in parallel.
   - Ask first, and re-netlist right before.
2. **Phase-margin re-centring** (§2.2): consider a higher R or a C2 that accounts for the VCO gate. The superseded pickup's §2.6 R2-only "7th unit" proposal should be redone with the delay and parasitic included. The user decides.
3. **Before layout/LVS of the chp:**
   - Remove the temporary noiseless 1 Ω resistors `RUP`, `RDN`, `RUP1`, `RDN1` from `xschem/efx_pll96_chp.sch`.
   - Fix the stale "(ibnp_1u)" note text in that schematic.
   - Update the lpf layout for 4b: hvt implant and twice the PMOS units on the csc and rsc switches.
4. **Optional:** double MPCAP2 to fix the noise rise above 3 MHz (§2.1).
5. **Carried from the superseded pickup §3:**
   - tmax-10p spur A/B
   - chp layout with the dummies, then LVS/PEX and a PEX regression
   - total-current margin
   - other items listed there

Ask before any simulation (memory `run-only-what-asked.md`). Re-netlist and check for open editors right before any regression (memory `renetlist-before-sim.md`).

## 4. Gotchas

- **xschem GUI:** an xschem process (pid 747347, `xschem -b`) was open at writing. Netlists were made from saved files only.
- **lvdig submodule:** clean at writing. Magic sessions have dirtied it before with timestamp-only `.mag` edits. Revert those with `git -C dependencies/sky130_efx_ip__lvdig checkout -- <files>`.
- **`.spiceinit` in scratch decks:** corner scratch decks need `sim/.spiceinit` copied in, with `set num_threads=1` added. Corners are applied by sed on the `.lib … tt`, `.option temp=27` and `.param VDD=1.8` lines.
- **Missing nodes in prints:** ngspice prints of internal nodes need `save all` in the deck.

## 5. References

- Prior pickup: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-07-chp-dummy-switches-charge-injection.md`
- Loop-filter design: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pll-filter/pll-filter.ipynb`, `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pll-filter/pll-filter.xlsx`
- Memory:
  - `sky130-scale-with-m-not-w.md`
  - `vco-corner-choice.md`
  - `pvt-corner-sets.md`
  - `run-only-what-asked.md`
  - `renetlist-before-sim.md`
  - `scratch-decks-need-spiceinit.md`
  - `ngspice-threads-parallel.md`

## 6. Recommended next-session opening move

1. Run `git status --short`, `pgrep -a '[x]schem'; pgrep -a '[m]agic'`, `ls -lt xschem/*.sch | head -3`, and `md5sum sim/tb_efx_pll96_top_reg.spice`.
   - If `efx_pll96_lpf.sch` is newer than 12-12 11:31:30, or the md5 differs from §1, §2.3 no longer matches the design.
2. Ask the user whether to commit the lpf 4b change, the two re-netlisted testbenches and this pickup.
3. Ask which comes next: the 4b confirmation runs (§3 item 1), PM re-centring (§3 item 2), or the chp/lpf layout cleanup (§3 item 3).
