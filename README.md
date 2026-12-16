
# 16-bit ALU using Verilog HDL

A 16-bit Arithmetic Logic Unit (ALU) designed using Verilog HDL. The project implements 27 operations across arithmetic, logical, shift, rotate, comparison and data manipulation categories.

## Features

### Supported Operations

| Category | Operations |
|---|---|
| Arithmetic | Addition, Subtraction, Increment, Decrement, Negation |
| Logical | AND, OR, NOT, NAND, NOR, XOR, XNOR |
| Shift | Logical Left, Logical Right, Arithmetic Right |
| Rotate | Rotate Left, Rotate Right |
| Comparison | Equal, Not Equal, Greater Than, Less Than, Greater Than or Equal, Less Than or Equal |
| Data Manipulation | Pass A, Pass B, Minimum, Maximum |

### Arithmetic Flags

The ALU generates five flags:

- **Carry:** Indicates carry-out from arithmetic operations.
- **Zero:** Set when the result is zero.
- **Negative:** Reflects the most significant bit of the result.
- **Overflow:** Indicates signed arithmetic overflow.
- **Parity:** Set when the result contains an even number of 1s.

## Architecture

The arithmetic unit uses a hierarchical adder design:

```text
1-bit Full Adder
       |
       v
  4-bit Adder
       |
       v
 16-bit Adder
```

The 16-bit adder is constructed using four 4-bit adder modules, with carry propagation between successive blocks.

## RTL Schematics

### ALU RTL Design
![ALU RTL Schematic](SVGs/alu_rtl.svg)

### 1-bit Full Adder
![1-bit Adder](SVGs/Adder1bit_RTL.svg)

### 4-bit Adder
![4-bit Adder](SVGs/Adder4bit_RTL.svg)

### 16-bit Adder
![16-bit Adder](SVGs/Adder16bit_RTL.svg)

## Simulation and Verification

The design was tested using a Verilog testbench containing 33 test cases. All test cases passed.

**Tools used:**
- Icarus Verilog – Compilation and simulation
- GTKWave – Waveform analysis
- Yosys – RTL processing and synthesis
- Graphviz – Schematic generation

### Running the Simulation

From the project root directory:

```bash
iverilog -o alu_test code/alu.v code/adder_16bit.v "Test bench/alu_tb.v"
vvp alu_test
```

## Repository Structure

```text
ALU_verilog/
├── code/
│   ├── alu.v
│   └── adder_16bit.v
├── Test bench/
│   └── alu_tb.v
├── SVGs/
├── Timing diagrams/
├── README.md
└── .gitignore
```

## Future Scope

- FPGA implementation and hardware testing.
- Further optimization of the synthesized design.
- Exploration of timing and resource utilization.

---

**Project:** 16-bit Arithmetic Logic Unit  
**Language:** Verilog HDL
