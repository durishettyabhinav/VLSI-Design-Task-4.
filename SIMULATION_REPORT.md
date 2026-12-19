# Simulation Report: Document Timing and Results
**Curriculum V2 / Task 04 (VLSI Design Internship)** | All data is **synthetic / fictional practice data**. No real client, credentials or personal data.

## 1. Objective
Document waveforms and timing assumptions for the practice controller **without physical signoff**, and record expected vs observed results for at least three validation cases.

## 2. Inputs
| File | Role |
|---|---|
| `data/practice-data.original.csv` | Original input (16 records, 6 fields). **Unmodified copy.** |
| `data/data-dictionary.csv` | Field meanings (all values are fictional practice values; `case_id` kept as text) |
| `data/validation-template.csv` | Template used for the validation table |

Fields: `case_id, reset, enable, input_a, input_b, expected_output` (single-bit logic levels, no physical units).

## 3. Baseline reconstruction (preceding task output unavailable)
The learning guide says to begin from the previous task's output; none was supplied, so a small baseline was reconstructed from the input. Truth-table analysis of the 16 records shows `expected_output = 1` only for `reset=0, enable=1, input_a=1, input_b=1` (T08), and 0 for every other case. Baseline model:

`y = ~reset & enable & input_a & input_b` (reset active-high; reset overrides everything)

This is an **inference from the data**, not a supplied specification. See limitations.

## 4. Timing assumptions (not signed off)
| # | Assumption | Value |
|---|---|---|
| A1 | Time unit / precision | 1 ns / 100 ps |
| A2 | Combinational propagation delay of `gated_and` (modelled as `assign #1.0`) | 1.0 ns, **assumed, not extracted from any library or layout** |
| A3 | Vector rate | one vector every 10 ns |
| A4 | Output sampling point | 9 ns after inputs change (8 ns margin over A2) |
| A5 | Constraint C1 (documented) | Inputs must be stable for >= 1.0 ns (the A2 delay) before the output is sampled |
| A6 | Missing input policy | A missing input is driven as `X`; it is **never silently replaced** by 0 or 1 |

No setup/hold, clock, skew, process/voltage/temperature or parasitic analysis was performed.

## 5. Workflow (original to output)
1. `practice-data.original.csv` is converted to `sim/vectors.mem` (bit-packed, `reset enable a b expected`).
2. `rtl/gated_and.v` (DUT) and `tb/tb_gated_and.v` (testbench) are compiled and run with Icarus Verilog 12.0: `iverilog -g2012 -o sim/tb.vvp rtl/gated_and.v tb/tb_gated_and.v && vvp sim/tb.vvp > sim/sim_log.txt`
3. `run_analysis.py` parses `sim/sim_log.txt`, writes `data/working-output.csv` and `data/validation-results.csv`, and plots `docs/waveform.png` from `sim/waves.vcd`.

## 6. Results
### 6.1 Waveform
![waveform](docs/waveform.png)

Observations: `y` rises 1.0 ns after the T08 inputs are applied (about 91 ns) and falls 1.0 ns after T09 raises `reset` (about 101 ns). The `X` at t=0 to 1 ns is the simulator's initial value before the first delay elapses and is not a design result. The mid-level segments on `input_b` and `y` around 190 to 201 ns are the deliberate missing-input test (`X`).

### 6.2 Validation cases (`data/validation-results.csv`)
| ID | Case | Expected | Observed | Result | Evidence |
|---|---|---|---|---|---|
| T01 | Normal input (all 16 vectors) | Output equals `expected_output` in every record; T08 gives y=1 | 16/16 matched; T08 y=1 | PASS | `sim/sim_log.txt`, `data/working-output.csv`, waveform |
| T02 | Missing input (`input_b`=X, reset=0, enable=1, a=1) | y unknown (`x`), not silently 0/1 | y=`x` | PASS | log row `MISSING,M01` |
| T03 | Constraint violation (C1): sample 0.5 ns after `input_b` rises | Output not yet valid (stale 0); settles to 1 after >=1.0 ns | 0 at +0.5 ns, 1 after settling | PASS | log rows `VIOLATION,V01` / `V01b`, waveform |

Pass/fail values were computed by comparing log output to expectations, not entered by hand.

## 7. Changes to data
None to the original input. `working-output.csv` adds `observed_output` and `pass_fail` columns only.

## 8. Limitations
- Behaviour model is inferred from 16 truth-table rows; the true controller specification was not provided. Only one of 16 combinations produces 1, so alternative functions that agree on these rows cannot be ruled out.
- Only RTL-level simulation with an assumed delay: no synthesis, static timing analysis, or physical signoff.
- The design is purely combinational; reset is not modelled as sequential state (no clock was supplied).
- The missing-input test covers one signal (`input_b`) in one combination.
- T01 to T03 are single-run, deterministic simulations; no randomized testing.

## 9. Reproduce
Requires Icarus Verilog >= 12 and Python 3 with pandas and matplotlib. Run the commands in section 5 from the project root.

## 10. Submission checklist status
- [x] Simulation report (this file)
- [x] Input and output files identifiable
- [x] Tools, steps, assumptions, limitations described
- [x] 3 validation cases with expected, observed, evidence
- [x] Synthetic data only, no secrets
- [ ] **You still need to:** upload to a repository/shared link and confirm the link works
