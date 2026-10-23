# RISC-V Processor

A personal RV64 processor, written in SystemVerilog and checked with Verilator. This repository is one core that can be read, changed, and simulated. New work extends that core and its tests.

What is here today is the first machine. One instruction is fetched, executed, and written back before the next clock. The instruction set is the subset that runs integer division by repeated subtraction:

`ld`, `sd`, `add`, `addi`, `sub`, `beq`, `blt`

The datapath is a Harvard split: a combinational instruction ROM, an 8 KiB byte-addressable data RAM, and 32 registers of 64 bits. `x0` is hardwired to zero.

## Division program

The division program is the acceptance test. It subtracts the divisor from the dividend until the dividend is smaller, counting the subtractions as the quotient. `x13` starts at `0x1000`.

| Role | Address |
| :--- | :--- |
| Dividend | `0x1000` |
| Divisor | `0x1008` |
| Quotient | `0x1010` |
| Remainder | `0x1018` |

The encoding of every instruction is in [machine_code.md](machine_code.md). The ROM image is [02_Processor_Design/program.hex](02_Processor_Design/program.hex). The `beq` back to the loop is `0xFE000AE3`.

## Run

```bash
make sim
```

The bench preloads `x13` and the data words, then checks:

| Operation | Quotient | Remainder |
| :--- | :--- | :--- |
| 15 / 4 | 3 | 3 |
| 20 / 5 | 4 | 0 |
| 3 / 4 | 0 | 3 |

## Layout

| Path | What it is |
| :--- | :--- |
| `02_Processor_Design/processor.sv` | Structural top level |
| `02_Processor_Design/pc.sv` | Program counter. Active-high synchronous reset to `0` |
| `02_Processor_Design/instruction_memory.sv` | Instruction ROM |
| `02_Processor_Design/register_file.sv` | Register file |
| `02_Processor_Design/immediate.sv` | I, S, and B immediates |
| `02_Processor_Design/control.sv` | Decode for the subset above |
| `02_Processor_Design/alu.sv` | Add, subtract, and the branch compares |
| `02_Processor_Design/data_memory.sv` | Little-endian `ld` / `sd` |
| `tb/processor_tb.sv` | Self-checking bench |
