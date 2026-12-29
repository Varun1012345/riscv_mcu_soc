# RISC-V Microcontroller SoC (in progress)

A RISC-V microcontroller built from scratch in Verilog. The goal is a complete small SoC: my own RV32I CPU running C code compiled with GCC, with UART, GPIO, timer and my [SPI master](https://github.com/Varun1012345/spi-master) on an APB bus, taken through RTL-to-GDSII on SKY130.

**Current status:** single-cycle RV32I CPU, **all 37 base instructions** pass a
self-checking program-level testbench (loads/stores of all sizes, all six branches,
loops, function calls with jal/jalr, lui/auipc). Next: fence/ecall/ebreak and the
official riscv-arch-test suite.

## Architecture (current)

```mermaid
flowchart LR
    PC[PC] --> IMEM[Instruction memory]
    PC --> ADD4[+4] --> PC
    IMEM -->|rs1, rs2, rd| RF[Register file]
    IMEM -->|opcode, funct3, bit 30| CTRL[Control unit]
    IMEM --> IMM[Immediate generator]
    RF -->|rd1| ALU
    RF -->|rd2| MUX{ALU b mux}
    IMM --> MUX
    MUX --> ALU
    CTRL -->|alu_op| ALU
    CTRL -->|alu_src| MUX
    CTRL -->|reg_write| RF
    ALU -->|result| RF
```

Every instruction completes in one clock cycle. The PC, register file and (later) data memory are the only state; everything else is combinational.

## Instruction support

| Group | Instructions | Status |
|---|---|---|
| Register arithmetic (R-type) | `add` `sub` `sll` `slt` `sltu` `xor` `srl` `sra` `or` `and` | Working |
| Immediate arithmetic (I-type) | `addi` `slti` `sltiu` `xori` `ori` `andi` `slli` `srli` `srai` | Working |
| Loads and stores | `lb` `lh` `lw` `lbu` `lhu` `sb` `sh` `sw` | Working |
| Branches | `beq` `bne` `blt` `bge` `bltu` `bgeu` | Working |
| Jumps and upper immediates | `jal` `jalr` `lui` `auipc` | Working |
| System | `fence` `ecall` `ebreak` | Next |

## Design notes

- **ALU operation code** is `{instr[30], funct3}`, so R-type instructions need no extra decoding (for example `sub` = `1000`, `sra` = `1101`).
- **I-type decoding:** for `addi` and similar, bit 30 is part of the immediate, not an operation select. The control unit uses `{0, funct3}` for I-type and keeps bit 30 only for `srli`/`srai`. The test program checks this with `addi x10, x0, 1024`, which has bit 30 set.
- **Immediates** are sign-extended from bit 31 (`addi x5, x0, -3` gives `0xFFFFFFFD`).
- **Register file:** two combinational reads, one clocked write; `x0` always reads as 0.
- **Unknown opcodes** do not write to the register file.

## Files

| File | Purpose |
|---|---|
| `rtl/cpu.v` | Top level: connects all blocks |
| `rtl/pc.v` | Program counter, synchronous reset to 0 |
| `rtl/imem.v` | Instruction memory, 256 words, loaded from `program.mem` |
| `rtl/regfile.v` | 32 × 32-bit register file |
| `rtl/alu.v` | ALU: 10 RV32I operations |
| `rtl/imm_gen.v` | Immediate generator (I-type so far) |
| `rtl/control.v` | Control unit: `reg_write`, `alu_src`, `alu_op` |
| `rtl/program.mem` | Test program (12 instructions) |
| `rtl/dmem.v` | Data memory with byte and halfword access (byte enables) |
| `rtl/branch_cmp.v` | Branch comparator: equal, signed and unsigned compares |
| `tb/*_tb.v` | Self-checking testbench for each block and for the CPU |

## Verification

Each block has a self-checking testbench that prints `RESULT: PASS` or the failing values.

- `alu_tb`: hand-picked corner cases for all 10 operations (overflow, negative results, shift amounts above 31, signed vs unsigned compare). A random test run during development exposed a real bug: SRL had been given SLTU's operation code. It was fixed and re-verified.
- `regfile_tb`: writes and reads all 32 registers, `x0` stays 0, no write when `we` = 0, writes only take effect at the clock edge.
- `pc_tb`: reset, normal stepping, jumps to any address, no change between clock edges.
- `cpu_tb`: runs a 12-instruction program on the full CPU and checks every destination register, including sign extension, `srai`, the bit-30 decoding case and a write to `x0`.

Waveform of `cpu_tb`: the PC steps by 4, each instruction is decoded, and `alu_result` shows 10, 3, 13, 7, −3, 1, −2, 15, 2, 1024.

![cpu_tb waveform](docs/cpu_waveform.png)

### Run it (Vivado)

1. Add `rtl/*.v` as design sources, and `tb/*.v` plus `rtl/program.mem` as simulation sources.
2. Set `cpu_tb` (or any block testbench) as the simulation top.
3. Run Behavioral Simulation and check the Tcl console for `RESULT: PASS`.

## Roadmap

1. Data memory with byte and halfword access (loads and stores)
2. Branches, jumps, `lui`, `auipc`: all 37 instructions
3. Official RISC-V architecture tests (`riscv-arch-test`)
4. APB bus, UART, GPIO, timer, and my SPI master as an APB peripheral
5. C firmware compiled with RISC-V GCC: "Hello" over UART and an SPI transfer
6. RTL-to-GDSII on SKY130 with LibreLane


