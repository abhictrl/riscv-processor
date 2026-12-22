# RISC-V Processor

A personal RV64 processor, written in SystemVerilog and checked with Verilator. This repository is one core that can be read, changed, and simulated. New work extends that core and its tests.

What is here today is the first machine. One instruction is fetched, executed, and written back before the next clock. The core supports these RV64I instructions.

`ld`, `sd`, `add`, `addi`, `sub`, `and`, `or`, `xor`, `slt`, `beq`, `blt`

The datapath is a Harvard split: a combinational instruction ROM, an 8 KiB byte-addressable data RAM, and 32 registers of 64 bits. `x0` is hardwired to zero.

## Division program

The division program is the acceptance test. It subtracts the divisor from the dividend until the dividend is smaller, counting the subtractions as the quotient. `x13` starts at `0x1000`.

| Role | Address |
| :--- | :--- |
| Dividend | `0x1000` |
| Divisor | `0x1008` |
| Quotient | `0x1010` |
| Remainder | `0x1018` |

The encoding of every instruction is in [machine_code.md](machine_code.md). The ROM image is [Processor_Design/program.hex](Processor_Design/program.hex). The `beq` back to the loop is `0xFE000AE3`.

## Run

```bash
make test
```

Run `make alu-test` for the ALU alone. NOR is available only at the ALU interface. The processor has no NOR instruction.

Run `make sim` for the division program. The bench preloads `x13` and the data words, then checks:

| Operation | Quotient | Remainder |
| :--- | :--- | :--- |
| 15 / 4 | 3 | 3 |
| 20 / 5 | 4 | 0 |
| 3 / 4 | 0 | 3 |

## Layout

| Path | What it is |
| :--- | :--- |
| `Processor_Design/processor.sv` | Structural top level |
| `Processor_Design/pc.sv` | Program counter. Active-high synchronous reset to `0` |
| `Processor_Design/instruction_memory.sv` | Instruction ROM |
| `Processor_Design/register_file.sv` | Register file |
| `Processor_Design/immediate.sv` | I, S, and B immediates |
| `Processor_Design/control.sv` | Decode for the subset above |
| `Processor_Design/alu.sv` | Arithmetic, bitwise logic, signed SLT and branch comparisons |
| `Processor_Design/data_memory.sv` | Little-endian `ld` / `sd` |
| `tb/processor_tb.sv` | Self-checking bench |
| `tb/alu_tb.sv` | ALU operation and comparison tests |
