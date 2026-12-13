# Fresh-context pickup -- lpf option 4b confirmed at tt / ss_hh / ff_ll in all 8–16 MHz modes; petrus PDK switched to the pinned open_pdks

**Written**: 2026-12-12 evening, on **petrus**, superseding `pickup-2026-12-12-lpf-hvt-switch-leakage-fix.md` (now in `superseded/`). Its §0 decisions, §2.1–2.2 results and §3 items 2–5 still apply unless replaced below.
**Repo**: sky130_efx_ip__pll96, branch `main`.
**HEAD**: `ba16705` -- "LPF switch updates for ff_ll_hot corner" (2026-12-12 13:45). It contains the lpf 4b schematic, the re-netlisted `tb_efx_pll96_top_reg` and `tb_efx_pll96_chp`, and the previous pickup.

Commit only when the user asks. End commit messages with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

**Background:** see `/home/ejf/Projects/sky130_efx_ip__pll96/CLAUDE.md` for tools, `make`, and the regression flow. Tools come from `nix develop ~/nix-efx`. The user makes schematic and layout edits. I do netlists, sims, analysis and docs.

**Terms:** as in the superseded pickup. Corners: slow = `ss_hh` / 0 °C / 1.71 V, fast = `ff_ll` / 125 °C / 1.89 V. "Up − down" PFD pulse width uses that pickup's sign: up = `xpll.qclk`, down = `xpll.qref` (K_vco is negative).

## 0. Machines and PDK -- read first

- **Two machines.** petrus: 16 threads, ~125 GB. thomas (laptop): 8 threads. Sim results (`sim/*.out`/`*.raw`, git-ignored), scratch dirs and Claude memory don't carry between them.
  - Older pickups' "28 min" run times were single runs using all 8 threads on thomas. A `num_threads=1` run on petrus takes 80–114 min; run up to ~12–16 in parallel there.
- **PDK must be the README pin**, open_pdks `54435919abffb937387ec956209f9cf5fd2dfbee`.
  - petrus had `0fe599b` (Oct 2024) enabled. Its `combined/sky130.lib.spice` has no `ss_hh`/`ff_ll` sections and its FET/cap model files differ.
  - With the user's approval, I fetched and enabled `54435919…` with `ciel enable --pdk-family sky130 <hash>`. `0fe599b` is still installed; nothing else was removed except a briefly fetched newest version, `354ca965…` (don't use it: 18 combined model files differ from the pin).
  - Check: `cat ~/.ciel/sky130A/SOURCES` → `open_pdks 54435919…`.
  - Corner decks now use the PDK's own sections: `sed` the `.lib … tt` line to `ss_hh` / `ff_ll`, plus `temp` and `VDD`.
- **Memory on petrus** has only `machines-parallel-runs.md` and `pdk-version-pinned.md`. The memory notes the superseded pickups cite (`vco-corner-choice.md`, `run-only-what-asked.md`, etc.) live on thomas.
- **Fresh clone:** petrus's checkout was cloned 2026-12-12 13:50. Run `git submodule update --init --recursive` on any new clone (done here). `.venv` doesn't exist on petrus; system `python3` has numpy 2.2.6.

## 1. What changed this session

- Submodule `dependencies/sky130_efx_ip__lvdig` initialized at `6807d30`.
- `make sim` (all checks pass). `tb_efx_pll96_top_reg.spice` is byte-identical (md5 `e0744ba24856f105f4e3d13f84284fbf`) after a forced re-netlist under the new PDK.
- **Uncommitted:**
  - `sim/tb_efx_pll96_top.spice`, `sim/tb_efx_pll96_top_template.spice`, `sim/tb_efx_pll96_lpf.spice`: now have the 4b switches.
  - `sim/tb_efx_pll96_pfd.spice`: the chp `net7` → `mp1cg` rename (committed earlier in the `.sch`).
  - `scripts/top_reg_ana.py` (§2.1).
  - The move of the previous pickup to `superseded/`, and this file.

## 2. Results: 4b confirmation, 8–16 MHz × tt / ss_hh / ff_ll

12 runs of the committed `tb_efx_pll96_top_reg` (16 MHz ff_ll is a repeat of the old §2.3 run). Copied into `sim/` as `top_reg_<F>_4b_<corner>.{out,raw}`.

**Baseline check:** 16 MHz ff_ll reproduces the superseded pickup's §2.3 exactly: vc 1.27416 V, vc_pp 0.531 mV, f_err −168 ppm, 0.42 mV ripple per cycle, up − down −51 ps. petrus + pinned PDK matches thomas.

| Mode | Corner | f_err (ppm) | vc (V) | vc_pp (mV) | Ripple per cycle (mV) | Up − down (ps) | vc settled to 10 mV / 2 mV (T_REF) |
|---|---|---|---|---|---|---|---|
| 8 | ff_ll | +46 | 1.2742 | 0.53 | 0.42 | −83 | 24 / 29 |
| 10 | ff_ll | +105 | 1.2568 | 0.51 | 0.45 | −75 | 28 / 37 |
| 12 | ff_ll | −55 | 1.2742 | 0.55 | 0.44 | −59 | 29 / 42 |
| 16 | ff_ll | −168 | 1.2742 | 0.53 | 0.42 | −51 | 29 / 39 |
| 8 | ss_hh | −4 | 0.6503 | 0.52 | 0.41 | +4 | 40 / 51 |
| 10 | ss_hh | +55 | 0.6300 | 0.63 | 0.53 | −4 | 50 / 65 |
| 12 | ss_hh | +45 | 0.6503 | 0.74 | 0.49 | −48 | 52 / 75 |
| 16 | ss_hh | −52 | 0.6503 | 0.58 | 0.42 | −9 | 47 / 66 |
| 8 | tt | +34 | 0.9041 | 0.36 | 0.25 | −17 | 32 / 40 |
| 10 | tt | −255 | 0.8861 | 0.43 | 0.24 | −13 | 36 / 49 |
| 12 | tt | −79 | 0.9041 | 0.39 | 0.25 | −20 | 44 / 61 |
| 16 | tt | −27 | 0.9040 | 0.38 | 0.25 | −27 | 41 / 56 |

- **All 12 LOCK pass.**
- **ff_ll leakage fixed in every csc = 0 mode:** before 4b these had 1.7–2.1 mV ripple and 520–920 ps up/down mismatch.
- **tt / ss_hh lock points unchanged** from the pre-4b values (superseded pickup §2.2).
- **Settling (user's conclusion -- don't re-litigate):** the long ss_hh 2 mV settling (65–75 T_REF) is the start-up slew, not 4b. vc slews down until ~2 µs (~760 mV) and then settles linearly; the loop filter doesn't matter during the slew, and the corner that locks at the lowest vc slews longest. No pre-4b comparison runs needed.
  - Settling here = last time |vc − final| exceeded 10 mV or 2 mV (final = 2 µs average at the end). An optional refinement: measure linear settling from the end of the slew, for the 60·T_REF lock-time spec.
- **Overshoot not measured:** the superseded pickup's 7–16 % came from its `os.py` (on thomas), whose definition isn't recorded; `top_reg_ana.py` doesn't compute it.

### 2.1 Analysis script and scratch

- **`scripts/top_reg_ana.py`** (new, uncommitted) produced the table. From `sim/`: `python3 ../scripts/top_reg_ana.py top_reg_16_4b_ff_ll ...` (base names of `.out`/`.raw` pairs, or run dirs). It prints the LOCK line, vc ripple per cycle, up/down widths (up = `qclk`, in the old sign convention), vc − vc2 and the 10 mV / 2 mV settling times. numpy only.
- Scratch (a reboot clears it): `/tmp/nix-shell.si9iqA/claude-1000/s/623656722510/scratchpad/run4b/` holds the run dirs `<F>_<corner>/` (`tb.spice`, `config.inc`, `.spiceinit` with `num_threads=1`) and the launchers `runall.sh`/`runtt.sh` (detached with `setsid nohup`, appending to `progress.txt`). The results themselves are copied into `sim/`.
- The superseded pickup's scratch scripts (`pm.py`, `sumreg.py`, `os.py`, t-gate and noise decks) were on thomas.

## 3. What's still to do

1. **Phase-margin re-centring** (superseded pickup §2.2, §3 item 2): margins are 26–32.5° at tt with the sampling delay and the ~3 pF VCO gate on C2. The user decides R / C2 changes.
2. **Before layout/LVS of the chp** (superseded §3 item 3): remove `RUP`, `RDN`, `RUP1`, `RDN1`; fix the "(ibnp_1u)" note; update the lpf layout for 4b (hvt implant, twice the PMOS units on the csc and rsc switches).
3. **Optional:** double MPCAP2 (noise above 3 MHz); a linear-settling lock-time metric (§2).
4. **Carried:** superseded §3 item 5 (tmax-10p spur A/B, chp layout with dummies then LVS/PEX and PEX regression, total-current margin, others).
5. **Commit** the four re-netlisted testbenches, `scripts/top_reg_ana.py`, the pickup move and this file, when the user asks.

Ask before any simulation. Re-netlist and check for open editors right before any regression.

## 4. Gotchas

- **Background runs die with the session** unless detached: launch with `setsid nohup … &` and wait on a marker/progress file.
- **ngspice OP** at ss_hh prints "Dynamic gmin stepping failed", then true gmin stepping succeeds. Harmless.
- Carried from the superseded pickup §4: lvdig `.mag` timestamp-only edits from magic; `save all` for internal-node prints.

## 5. References

- Prior pickups: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-12-lpf-hvt-switch-leakage-fix.md`, `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pickups/superseded/pickup-2026-12-07-chp-dummy-switches-charge-injection.md`
- PDK pin: `/home/ejf/Projects/sky130_efx_ip__pll96/README.md` (Tools section, line ~157)
- Loop-filter design: `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pll-filter/pll-filter.ipynb`, `/home/ejf/Projects/sky130_efx_ip__pll96/doc/pll-filter/pll-filter.xlsx`

## 6. Recommended next-session opening move

1. `hostname; nproc; cat ~/.ciel/sky130A/SOURCES; git status --short; git submodule status; pgrep -a '[x]schem'; pgrep -a '[m]agic'; md5sum sim/tb_efx_pll96_top_reg.spice`.
   - The PDK must be `54435919…`. The submodule must not show a leading `-`.
2. Ask whether to commit the §1 uncommitted files.
3. Ask which comes next: PM re-centring (§3 item 1) or the chp/lpf layout cleanup (§3 item 2).
