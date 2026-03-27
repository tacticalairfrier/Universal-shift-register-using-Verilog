# Universal Shift Register Verilog Model

## What does this kind of register do?

* A Universal Shift Register (USR) is a multi-functional sequential circuit that can perform four distinct operations depending on a 2-bit mode select input: hold (retain state), right-shift, left-shift, and parallel load
* The register accepts a serial input bit from either end (`right_shift` or `left_shift`) and can load a full 16-bit parallel word (`p_in`) in a single clock cycle
* Each bit position is driven by a 4-to-1 multiplexer whose output feeds into a D flip-flop, making the MUX the core routing element that selects among the four modes per bit
* The design is fully synchronous (positive-edge triggered) with an asynchronous active-low reset that clears all flip-flops to zero

## What is the mode select encoding?

| `mode[1:0]` | Operation       | Description                                                      |
|-------------|-----------------|------------------------------------------------------------------|
| `2'b00`     | Left-shift      | Each bit takes the value of its right neighbour; `left_shift` feeds MSB |
| `2'b01`     | Hold            | Each bit retains its current value (Q feeds back to D)           |
| `2'b10`     | Parallel Load   | All 16 bits are loaded from `p_in` simultaneously               |
| `2'b11`     | Right-shift     | Each bit takes the value of its left neighbour; `right_shift` feeds LSB |

## What kind of flip-flops does this design need?

* This design uses positive-edge triggered D flip-flops with an asynchronous active-low reset
* Each flip-flop stores one bit of the 16-bit register and updates on every rising clock edge based on the output of its paired 4-to-1 MUX

## What kind of input/output does this code have?

* For the inputs, there is a `clkin` clock signal, an active-low asynchronous `reset`, a 2-bit `mode` select, a 16-bit parallel input bus `p_in`, a `left_shift` serial input (feeds the MSB during left-shift), and a `right_shift` serial input (feeds the LSB during right-shift)
* For the outputs, there is a 16-bit `num_out` bus reflecting the current state of all 16 flip-flops
* The LSB and MSB cells are instantiated explicitly to handle the boundary conditions (no left/right neighbour respectively), while bits 1–14 are generated using a `generate` loop

## Project source files

* `src/Universal_Shift_Register.v` — The main source Verilog file containing three modules: `D_flipflop`, `MUX_4_1`, and the top-level `universal_shift_reg`
* `test/testbench_right_and_left_shift.v` — Testbench for verifying right-shift and left-shift modes; serially shifts in all 1's from the right, resets, then shifts in all 1's from the left
* `test/testbench_paralel_input.v` — Testbench for the parallel load mode; continuously applies random 16-bit values on `p_in` using `$urandom_range` and monitors captured output
* `synth/netlist.v` — Gate-level netlist generated from `Universal_Shift_Register.v` using Yosys
* `sim_params/sim_params_rsls.txt` — Console output from the right/left shift simulation showing the register state at each clock edge
* `sim_params/sim_params_paralel.txt` — Console output from the parallel load simulation showing captured values across 5000 ns
* `Images/sim_shift.pdf` — GTKWave waveform screenshot for the right/left shift simulation
* `Images/sim_paralel_rng.pdf` — GTKWave waveform screenshot for the parallel load simulation

## Simulate

* In order to simulate the shift behaviour, run the following commands in IcarusVerilog:
* `iverilog -g2012 -o sim_shift.vvp test/testbench_right_and_left_shift.v src/Universal_Shift_Register.v`
* `vvp sim_shift.vvp`
* `gtkwave sim_shift.vcd`

* In order to simulate the parallel load behaviour, run:
* `iverilog -g2012 -o sim_paralel.vvp test/testbench_paralel_input.v src/Universal_Shift_Register.v`
* `vvp sim_paralel.vvp`
* `gtkwave sim_paralel.vcd`

## Synthesize

* In order to obtain a gate-level netlist using Yosys, run the following command from the project root:
* `yosys -p "read_verilog src/Universal_Shift_Register.v; hierarchy -check -top universal_shift_reg; proc; opt; splitnets -ports; opt; techmap; opt; write_verilog synth/netlist.v"`

## What I learnt?

* Understood how a 4-to-1 MUX per bit position is the key structural pattern that makes a shift register "universal"
* Practiced structural instantiation in Verilog by combining sub-modules (`D_flipflop` and `MUX_4_1`) rather than writing a purely behavioural always block
* Used Verilog `generate` loops to replicate identical middle-bit cells while handling the LSB and MSB boundary cases manually
* Deepened understanding of how asynchronous resets interact with synchronous logic and how reset polarity is encoded at the flip-flop level
* Ran multiple independent testbenches targeting different modes of the same DUT, using `$urandom_range` for randomised stimulus

## About

This is a small project made to understand more about structural Verilog design and multi-mode sequential circuits. It models a 16-bit Universal Shift Register built from first principles using individual D flip-flop and 4-to-1 MUX sub-modules, with full simulation and synthesis flow using IcarusVerilog, GTKWave, and Yosys.
