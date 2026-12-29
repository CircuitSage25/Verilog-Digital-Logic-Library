# Verilog digital logic library

[![Verilog RTL](assets/verilog.svg)](rtl/design.v) [![RTL and gate-level regression](https://github.com/CircuitSage25/Verilog-Digital-Logic-Library/actions/workflows/verify.yml/badge.svg?branch=main)](https://github.com/CircuitSage25/Verilog-Digital-Logic-Library/actions/workflows/verify.yml)

A four-bit router, priority encoder, decoder and comparator share one combinational interface.

[**Verilog RTL**](rtl/design.v) · [SystemVerilog testbench](tb/bench.sv) · [Required](#simulation-results-required) · [Observed](#simulation-results-observed) · [Run logs](results/summary.txt)

## 2,048 input vectors checked

A valid bit distinguishes a request on line 0 from an empty mask. Both return index 0.

## Simulation Results (Required)

The annotated reference below pairs the test requirements with the original simulation output.

For request mask `0100`, the priority encoder must select bit 2 and assert `valid`.

![Annotated reference for Routing and priority encoding](results/simulation.png)

## Simulation Results (Observed)

Native GTKWave 3.3.121 capture from the Icarus Verilog simulation. Marker times are in nanoseconds and bus values are hexadecimal.

**512.5 ns** · `a=4` selects `index=2` with `valid=1`. The comparator also reports `gt=1` for `b=0`.

![GTKWave capture of Routing and priority encoding](results/gtkwave.png)

<details>
<summary>Reopen this waveform in GTKWave</summary>

After installing the project dependencies and GTKWave, run `make verify` from the repository root. Open the generated trace with the saved signal layout and marker.

```sh
gtkwave -6 -r results/gtkwave.rc build/trace.vcd results/gtkwave.gtkw
```

</details>

## Architecture and operating rules

```mermaid
flowchart LR
  A[Word A] --> P[Priority encoder and parity]
  A --> R[Mux]
  S[Selector] --> R
  S --> D[Decoder]
  D --> M[Demux]
  I[Payload] --> M
  A --> C[Unsigned comparator and gates]
  B[Word B] --> C
```

The top module `logic_bank` accepts two unsigned four-bit operands, a two-bit selector and a single-bit payload.

| Block | Contract |
|---|---|
| Gates | `gate_y[6:0]` contains AND, OR, NOT A, NAND, NOR, XOR and XNOR in that order, using the least significant bits. |
| Router | `selected = a[sel]`. The decoder raises one bit in `one_hot`. The demultiplexer passes `bit_in` to that bit in `routed`. |
| Encoder | The largest set-bit index in A wins. For an empty mask, both index and valid are zero. |
| Comparator | Exactly one of `lt`, `eq` and `gt` is asserted. `parity` is high for an odd population in A. |

A one-hot decoder converts a binary address to a mask. ANDing that mask with replicated data implements the demultiplexer. A priority chain resolves multi-bit requests deterministically.

## How the testbench works

The bench enumerates all 2¹¹ binary input words. A literal truth table checks the gate bus. A loop builds the reference mask, counts ones and scans for the winning index. The mux output is checked by reducing the masked input.

```text
PASS 2048 vectors | all 11 input bits | 4 select codes | 16 request masks
```

| Check | Recorded output |
|---|---|
| RTL simulation | [Icarus 12.0](results/rtl.log) · [Verilator 5.032](results/verilator.log) |
| Generic synthesis | [Yosys 0.52 cell counts](results/synthesis.txt) |
| Netlist simulation | [Icarus replay](results/netlist.log) |

**Fault injection** · The bench detected an inverted parity bit, a swapped selector bit and the wrong index for request 3. The [fault log](results/faults.txt) shows the expected failures from these temporary copies. The unmodified design passed all three simulation runs.

## Run the tests

From the repository root on Linux, use `make sim` for an Icarus trace or `make verify` for the full regression, including fault injection. Open `build/trace.vcd` or `build/netlist.vcd` in GTKWave.

<details>
<summary><strong>Install dependencies and reproduce the annotated reference</strong></summary>

Use Python 3.10+, GNU Make, a C++ compiler and Verilator 5 with timing support. On Ubuntu 24.04 or Debian 13, from the repository root, run

```sh
sudo apt-get update
sudo apt-get install -y make g++ python3 iverilog verilator yosys gtkwave
make sim                  # Icarus and VCD
make verify               # both simulators, synthesis, netlist, faults and docs
gtkwave -6 -r results/gtkwave.rc build/trace.vcd results/gtkwave.gtkw
```

For a fresh annotated reference, install Playwright in a Python virtual environment, run `python -m playwright install chromium` and use `make capture`. The script uses system Chromium if available. It leaves the GTKWave capture unchanged.

[RTL](rtl/design.v) contains the hardware. [Testbench](tb/bench.sv) holds the reference checks. [Scripts](scripts/) automate builds, documentation checks and trace rendering. Local outputs including `netlist.vcd` stay under ignored `build/`.

GitHub language statistics cover the Verilog implementation. The SystemVerilog testbench and Python automation are included in the repository and excluded from the language breakdown.

</details>

## Limits and next experiment

Fixed four-bit unsigned operands. Exhaustive coverage applies to binary inputs only. The tests use simulation only.

Parameterize the router and add explicit unknown-input checks. Generic cell counts can include scope metadata and do not establish physical area, power or timing.

## RTL and netlist comparison

`make verify` [compares the traces](scripts/compare.py) of all 10 monitored outputs from time zero. It checks settled values and transition times, including X and Z bits, and reports the first difference. See `build/comparison.txt` for the interval checked. This covers the simulated inputs with zero gate delays.

## Interview questions

Why does request 0001 need a valid bit? How would you reduce the depth of a 64-way priority encoder?

## References and license

[Icarus documentation](https://steveicarus.github.io/iverilog/) · [Verilator guide](https://verilator.org/guide/latest/) · [Yosys documentation](https://yosyshq.readthedocs.io/projects/yosys/en/latest/) · [MIT](LICENSE)

[Portfolio](https://github.com/CircuitSage25/ECE-Engineering-Portfolio) · [Digital logic results](https://github.com/CircuitSage25/ECE-Engineering-Portfolio/blob/main/DIGITAL_LOGIC_RESULTS.md) · [Verilog-Arithmetic-Circuits](https://github.com/CircuitSage25/Verilog-Arithmetic-Circuits)
