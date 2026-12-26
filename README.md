# Digital logic library

**CircuitSage25 · Day 1 · Project 01/50** · [ECE-Engineering-Portfolio](https://github.com/CircuitSage25/ECE-Engineering-Portfolio)

Route a selected bit, identify the highest active request and compare two words in one combinational block. The design has no state or clock.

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

## Verification and measured results

The bench enumerates all 2¹¹ binary input words. A literal truth table checks the gate bus. A loop builds the reference mask, counts ones and scans for the winning index. The mux output is checked by reducing the masked input.

```text
PASS 2048 vectors | all 11 input bits | 4 select codes | 16 request masks
```

At 512 ns the request mask changes from 0011 to 0100. The priority index advances from 1 to 2 and the unsigned comparison reverses.

![Simulation waveform and Icarus run log](results/simulation.png)

The screenshot captures a selected interval from the Icarus VCD and the full-run console summary. The horizontal scale is simulation time. Bus values are hexadecimal. X denotes an unknown value before initialization.

| Check | Evidence |
|---|---|
| Icarus Verilog 12.0, self-checking RTL | [Run log](results/rtl.log) |
| Verilator 5.032, lint and independent RTL execution | [Run log](results/verilator.log) |
| Yosys 0.52, generic synthesis and structural checks | [Cell breakdown](results/synthesis.txt) |
| Icarus replay of the synthesized netlist | [Run log](results/netlist.log) |

As a negative control, [three deliberately faulty variants](results/faults.txt) each compiled and then triggered a testbench failure. Run `python3 scripts/faults.py` to repeat this check in temporary directories. The failures in that log are expected.

Each clean execution runs the same assertions and must produce the same summary. The [versioned summary](results/summary.txt) records all three runs. Generic cell statistics can include scope metadata. They do not measure device utilization, area, power or timing.

## Reproduce on Linux

Use Python 3.10+, GNU Make, a C++ compiler and Verilator 5 with timing support. On Ubuntu 24.04 or Debian 13, from the repository root, run

```sh
sudo apt-get update
sudo apt-get install -y make g++ python3 iverilog verilator yosys gtkwave
make sim                  # Icarus and VCD
make verify               # both simulators, synthesis, gate replay and docs
gtkwave build/trace.vcd   # optional graphical inspection
```

For a fresh screenshot, install Playwright in a Python virtual environment, run `python -m playwright install chromium` and use `make capture`. The script uses system Chromium if available. It refreshes the files under `results/`.

[RTL](rtl/design.v) contains the hardware. [Testbench](tb/bench.sv) holds the reference checks. [Scripts](scripts/) automate builds, documentation checks and trace rendering. Local outputs including `netlist.vcd` stay under ignored `build/`.

## Limits and next experiment

Fixed four-bit unsigned operands. Exhaustive coverage applies to binary inputs only. No board test was performed.

Parameterize the router and add explicit unknown-input checks.

## Interview questions

Why does request 0001 need a valid bit? How would you reduce the depth of a 64-way priority encoder?

## References and license

[Icarus documentation](https://steveicarus.github.io/iverilog/) · [Verilator guide](https://verilator.org/guide/latest/) · [Yosys documentation](https://yosyshq.readthedocs.io/projects/yosys/en/latest/) · [MIT](LICENSE)

Related project · [Verilog-Arithmetic-Circuits](https://github.com/CircuitSage25/Verilog-Arithmetic-Circuits)
