# Two-Bit Branch Predictor

All counters reset to 01. A taken outcome increments the selected counter and a not-taken outcome decrements it, saturating at both ends. Word addresses with equal low bits share an entry.

[Open the interactive demo](https://thinh-2149.github.io/two-bit-branch-predictor/) · [GitHub Actions](https://github.com/Thinh-2149/two-bit-branch-predictor/actions/workflows/verify.yml)

## Circuit

```mermaid
flowchart LR
    A["Word address"] --> B["Low two address bits"] --> C["Four saturating counters"] --> D["Prediction from state MSB"]
```

## Signal interface

| Signal | Direction | Width (bits) | Meaning |
| --- | --- | --- | --- |
| `clk` | in | 1 | Rising-edge clock. |
| `reset` | in | 1 | Active-high synchronous reset. |
| `word_address` | in | 4 | Word address. Bits 1:0 select the counter. |
| `update`, `taken` | in | 1 | Resolve a branch and supply its observed outcome. |
| `state` | out | 2 | Selected counter from strong not-taken to strong taken. |
| `prediction` | out | 1 | High for states 10 and 11. |

Clock and reset are synchronous to the rising edge. Apply reset for at least one rising edge before driving a transaction.

## Experiments and checks

- **Repeated loop.** Resolve the same branch as taken four times. Entry 1 saturates at 11. Three of four predictions hit.
- **One exception.** Resolve not taken once after strong taken. State 10 still predicts taken.
- **Address alias.** Train word 1, then resolve word 5. Both addresses updated entry 1. Final state 01.

The interactive controls run a JavaScript model. Open **Recorded RTL samples** to inspect captured simulator output for the deployed commit. Word addresses 1 and 5 share entry 1. Reset initializes all entries to weakly not taken.

## Reproduce

Install Icarus Verilog, Yosys, Node.js and Bash. From the repository root run

```sh
bash verify.sh
python3 -m http.server 8000 --directory dist
```

Open `http://localhost:8000/` to explore the locally built page. The self-checking SystemVerilog testbench stops on an incorrect result. Yosys synthesizes the top module and runs `check -assert` on its netlist. The `rtl-verification` artifact includes the VCD waveform, CSV and JSON samples, simulation and synthesis logs, and the synthesized JSON netlist. The final Actions job opens the deployed revision at 390 px, runs all three browser scenarios and validates the source link and recorded samples.
