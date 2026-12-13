# Digital Systems Testing and Testable Design: start here

Testing asks whether a manufactured circuit behaves as expected under specified observations. Design verification asks whether the design itself meets its specification. An excellent test set for a chosen fault model is not proof of either perfect manufacturing quality or a correct specification.

![A stimulus must activate a modeled fault and propagate its effect to something we observe.](images/detect.svg)

## Reading routes

- Start with [the testing problem](chapters/01.md), then review [how to represent a circuit](chapters/02.md), [how to simulate its good behavior](chapters/03.md), and [what counts as a modeled fault](chapters/04.md).
- Use [simulation](chapters/05.md) to measure a given vector set. Use [test generation](chapters/06.md) to find additional vectors. [Functional tests](chapters/08.md) start from a behavioral description when a gate-level model is not the right abstraction.
- Read the later chapters to compare different hardware and system-level testing choices. Work through the concrete assumptions before transferring any conclusion to a new process, design, or scan architecture.

## Stuck-at coverage lab

[Python](examples/python/stuck_at.py), [Python tests](examples/python/test_stuck_at.py), and [Rust](examples/rust/stuck_at.rs) measure how many modeled faults are visible at either output of an original toy combinational network. A synthesizable fault-selectable reference and a self-checking SystemVerilog bench exercise the same cases. [Run all three versions](examples/stuck-at.md).

Applying only zeros detects 8 of 18 modeled faults. Walking ones detect 14. Exhaustive input enumeration detects all 18 in this toy. These ratios count single stuck-at site/value pairs in a specified list; they do not count physical defects. A coverage result needs the same fault universe, input assumptions, observation points, and exclusions as the result you compare it with.

## Review cue

For a modeled internal line stuck at 0, first find an input that makes the fault-free line 1. Then ask whether the discrepancy reaches an observed output. For example, an AND fed by the line and an independent control requires that control to be 1. If another path cancels the difference, the vector still does not detect the fault.
