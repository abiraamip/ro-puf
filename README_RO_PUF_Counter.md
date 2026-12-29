# RO-PUF Counter Module --- RTL Verification

## 1. Overview

This repository contains the RTL implementation and behavioral
verification of the counter block used to measure two Ring Oscillator
(RO) outputs in an FPGA-based Ring Oscillator Physical Unclonable
Function (RO-PUF).

The counter block accepts an RO clock, divides its frequency by two
using a toggle D flip-flop, and counts the rising edges of the divided
clock.

The dual-counter wrapper instantiates two independent counter channels:

-   Counter A measures RO-A.
-   Counter B measures RO-B.

The counters can later provide measurements to a comparator in the
RO-PUF response-generation logic. The comparator is outside the scope of
this counter-module verification.

## 2. RTL Architecture

### 2.1 Single RO counter

The `ro_counter` module contains:

1.  A divide-by-2 stage.
2.  An N-bit binary up-counter.
3.  An asynchronous, active-high reset.

The divider is implemented using a D flip-flop with its D input fed by
the inverted output:

\[ D = `\overline{Q}`{=tex} \]

At every rising edge of `ro_clk`, the divider output toggles. Therefore,

\[ f\_{`\text{div}`{=tex}} = `\frac{f_{\text{RO}}}{2}`{=tex} \]

The N-bit counter increments on every rising edge of `div_clk`.

### 2.2 Dual RO counter

The `dual_ro_counter` module instantiates two independent `ro_counter`
modules. Both receive the common reset signal, but each uses its own RO
clock.

``` text
                 +----------------------+
RO-A ----------->| Divide-by-2 + Counter |----> count_a
                 +----------------------+
                              ^
                              |
                             rst

                 +----------------------+
RO-B ----------->| Divide-by-2 + Counter |----> count_b
                 +----------------------+
                              ^
                              |
                             rst
```

## 3. Counter Operation

For an N-bit counter, the number of representable states is:

\[ 2\^N \]

The counter counts from zero through its maximum value:

\[ 0, 1, 2, `\ldots`{=tex}, 2\^N-1 \]

After the maximum value, the next increment causes the counter to wrap
around to zero.

For the 4-bit overflow test:

  Binary value     Hexadecimal   Decimal Meaning
  -------------- ------------- --------- -----------------------
  `1110`                     E        14 One below maximum
  `1111`                     F        15 Maximum 4-bit value
  `0000`                     0         0 Overflow / wraparound
  `0001`                     1         1 Counting continues

Because the divider is present, the counter increments once for every
two rising edges of the corresponding RO clock.

## 4. Simulation Setup

The RTL was verified using Vivado behavioral simulation.

### 4.1 Dual-counter frequency test

The dual-counter testbench used two different input clock periods:

  Signal     Clock period   Input frequency
  -------- -------------- -----------------
  RO-A              10 ns           100 MHz
  RO-B              20 ns            50 MHz

The expected divided-clock frequencies were:

  Signal                 Divided-clock frequency
  -------------------- -------------------------
  `div_clk` for RO-A                      50 MHz
  `div_clk` for RO-B                      25 MHz

For the frequency comparison run, reset was released at 113 ns and the
simulation continued for another 1000 ns. The expected final counts
were:

-   `count_a` = 50 decimal (`16'h0032`)
-   `count_b` = 25 decimal (`16'h0019`)

These are expected simulation values for the stated testbench timing.

### 4.2 Overflow test

Overflow was tested by instantiating the parameterized `ro_counter` with
`N = 4`.

A 4-bit counter has 16 states, so it wraps from `4'hF` to `4'h0` on the
next counter increment. Using a reduced width allows overflow to be
demonstrated quickly without waiting for a 16-bit counter to complete
65,536 increments.

## 5. Verification Results

The following essential functional tests were performed.

  ------------------------------------------------------------------------
                    No. Test             What was checked Result
  --------------------- ---------------- ---------------- ----------------
                      1 Reset            Counter values   PASS
                        functionality    clear to zero    
                                         when reset is    
                                         asserted.        

                      2 Divide-by-2      Each divider     PASS
                        operation        output toggles   
                                         at half the      
                                         frequency of its 
                                         RO input.        

                      3 Independent RO   The two counter  PASS
                        counting         channels respond 
                                         independently to 
                                         their respective 
                                         RO clocks.       

                      4 Different RO     The faster RO    PASS
                        frequencies      produces a       
                                         larger count     
                                         than the slower  
                                         RO over the same 
                                         measurement      
                                         interval.        

                      5 Counter overflow The 4-bit        PASS
                                         counter wraps    
                                         from `1111` to   
                                         `0000` and       
                                         continues        
                                         counting.        
  ------------------------------------------------------------------------

### 5.1 Important waveform signals

The following signals are useful when inspecting the simulation
waveform:

  Signal                Purpose
  --------------------- ------------------------------------------------
  `ro_a`                RO-A input clock
  `ro_b`                RO-B input clock
  `rst`                 Common reset
  `counter_a.div_clk`   RO-A divided clock
  `counter_b.div_clk`   RO-B divided clock
  `count_a`             RO-A counter output
  `count_b`             RO-B counter output
  `count`               Counter output in the standalone overflow test

## 6. How to Run the Simulations in Vivado

1.  Create or open the Vivado RTL project.
2.  Add `ro_counter.v` and `dual_ro_counter.v` under **Design Sources**.
3.  Add the relevant testbench under **Simulation Sources**.
4.  For the dual-counter tests, set `tb_dual_ro_counter` as the
    simulation top.
5.  For the overflow test, set `tb_overflow` as the simulation top.
6.  Run **Run Behavioral Simulation**.
7.  Add the relevant signals to the waveform window.
8.  Use **Zoom Fit** and inspect the signal transitions.

For the overflow test, display `count` in binary or hexadecimal and
verify the transition:

``` text
E -> F -> 0 -> 1
```

## 7. Scope and Limitations

The PASS results above establish the stated RTL functional behaviors in
behavioral simulation. They do not establish that a physical FPGA
implementation has been fully validated.

Additional work is required before treating the complete RO-PUF as
hardware-verified:

-   Confirm that the FPGA synthesis and implementation flow preserves
    the intended ring-oscillator feedback loops.
-   Verify oscillator startup, frequency and stability on the target
    FPGA.
-   Check placement and routing effects on the RO structures.
-   Design and verify safe control and capture across the RO-clock and
    system-clock domains.
-   Verify the actual measurement-window timing and counter capture
    behavior.
-   Evaluate PUF response reliability and uniqueness across repeated
    measurements and devices.

The divide-by-2 stage reduces the clock frequency presented to the
counter, but it does not remove the need for the divider itself to
operate correctly at the RO frequency.

## 8. Conclusion

The counter RTL passed five essential behavioral checks: reset,
divide-by-2 operation, independent counting, response to different input
frequencies, and counter overflow. These tests provide a functional
verification baseline for the RO measurement-counter block. Physical
FPGA and complete RO-PUF validation remain separate tasks.
