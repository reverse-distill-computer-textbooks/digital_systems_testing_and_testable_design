# When does a test pattern detect a stuck-at fault?

The circuit has four input stems, three named internal signals, and two observable output bits. The model allows one named signal at a time to be forced to 0 or 1. A vector detects that fault only if the faulty two-bit output differs from the fault-free output. For example, the zeros vector cannot detect the internal signal `ab` stuck at 0: `ab` is already 0 on that vector. The vector with both `a` and `b` high and `d` high instead exposes that fault through the carry output.

Compare [Python](python/stuck_at.py), [Python tests](python/test_stuck_at.py), [Rust](rust/stuck_at.rs), the [SystemVerilog model](systemverilog/stuck_at_toy.sv), and its [bench](systemverilog/stuck_at_tb.sv). The 16 inputs and 18 fault candidates give 288 word/fault comparisons against an independent gate-table evaluator. The Python and Rust suites also compare 16 fault-free outputs. A zeros-only test detects 8 faults, walking ones detect 14, and exhaustively using all inputs detects all 18.

```sh
python3 examples/python/stuck_at.py
python3 -m unittest discover -s examples/python -v
rustc --edition=2021 examples/rust/stuck_at.rs -o /tmp/stuck-at
/tmp/stuck-at
rustc --edition=2021 --test examples/rust/stuck_at.rs -o /tmp/stuck-at-test
/tmp/stuck-at-test
iverilog -g2012 -s stuck_at_tb -o /tmp/stuck-at-sv examples/systemverilog/{stuck_at_toy,stuck_at_tb}.sv
vvp /tmp/stuck-at-sv
```

This is a bounded manufacturing-test model for a toy netlist, not a defect probability estimate. Individual fanout branches, timing failures, bridging defects, and simultaneous faults are not counted. The SystemVerilog selector represents a simulation assumption; it is not a test interface required in a manufactured chip.
