# RISC-V Single-Cycle Processor (RV32I)

A fully functional single-cycle RISC-V processor implementing the RV32I base
integer instruction set, written in Verilog and simulated using Icarus Verilog
and GTKWave.

Built as a portfolio project to demonstrate RTL design, digital logic, and
hardware verification skills.

---

## Supported Instructions

| Format | Instructions |
|--------|--------------|
| R-type | `add` `sub` `and` `or` `xor` `sll` `srl` `slt` |
| I-type | `addi` `lw` `jalr` |
| S-type | `sw` |
| B-type | `beq` `bne` |
| U-type | `lui` |
| J-type | `jal` |

---

## Architecture

Single-cycle datapath — every instruction completes in one clock cycle.

### Modules

| File | Description |
|------|-------------|
| `src/pc.v` | Program counter — resets to 0, updates every clock cycle |
| `src/imem.v` | Instruction memory (ROM) — loads program from `program.mem` |
| `src/regfile.v` | 32 × 32-bit register file — x0 hardwired to 0 |
| `src/immgen.v` | Immediate generator — sign-extends all RV32I immediate formats |
| `src/alu.v` | ALU — 8 operations + LUI passthrough |
| `src/alu_ctrl.v` | ALU control — decodes funct3/funct7 to 4-bit ALU control signal |
| `src/control.v` | Main control unit — generates all datapath control signals from opcode |
| `src/dmem.v` | Data memory (RAM) — used by lw/sw instructions |
| `src/top.v` | Top-level — wires all modules together into a complete processor |
| `src/riscv_core.v` | Synthesizable ASIC core — exposes Harvard IMEM/DMEM bus interfaces for Genus & Innovus |

### Datapath

```
         ┌─────┐    ┌──────┐    ┌─────────┐    ┌──────────────┐
PC ───►  │ PC  │───►│ IMEM │───►│ Decode  │───►│ Control Unit │
         └─────┘    └──────┘    └────┬────┘    └──────┬───────┘
           ▲                         │                 │ control signals
           │                    ┌────┴────┐            │
           │              ┌────►│ REGFILE │◄───────────┘ (RegWrite)
           │              │     └────┬────┘
           │              │          │ rs1, rs2
           │         ┌────┘     ALUSrc MUX
           │         │               │
           │      IMMGEN         ┌───▼───┐
           │         │           │  ALU  │◄── ALU Ctrl ◄── funct3/7
           │         └──────────►└───┬───┘
           │                         │ result / zero flag
           │                    ┌────┴────┐
           │                    │  DMEM   │ (lw/sw)
           │                    └────┬────┘
           │                MemtoReg MUX
           │                         │
           └─── next PC ◄────────────┘ write back to REGFILE
```

### Control Signals

| Instruction | RegWrite | ALUSrc | MemRead | MemWrite | MemtoReg | Branch | Jump |
|-------------|----------|--------|---------|----------|----------|--------|------|
| R-type      | 1        | 0      | 0       | 0        | 0        | 0      | 0    |
| addi        | 1        | 1      | 0       | 0        | 0        | 0      | 0    |
| lw          | 1        | 1      | 1       | 0        | 1        | 0      | 0    |
| sw          | 0        | 1      | 0       | 1        | x        | 0      | 0    |
| beq/bne     | 0        | 0      | 0       | 0        | x        | 1      | 0    |
| lui         | 1        | 1      | 0       | 0        | 0        | 0      | 0    |
| jal         | 1        | x      | 0       | 0        | 0        | 0      | 1    |
| jalr        | 1        | 1      | 0       | 0        | 0        | 0      | 1    |

---

## Project Structure

```
riscv-cpu/
├── src/
│   ├── top.v          # Top-level integration
│   ├── pc.v           # Program counter
│   ├── imem.v         # Instruction memory
│   ├── regfile.v      # Register file
│   ├── immgen.v       # Immediate generator
│   ├── alu.v          # Arithmetic logic unit
│   ├── alu_ctrl.v     # ALU control
│   ├── control.v      # Main control unit
│   └── dmem.v         # Data memory
├── tb/
│   ├── tb_top.v       # Top-level testbench
│   ├── tb_regfile.v
│   ├── tb_alu.v
│   ├── tb_pc.v
│   ├── tb_imem.v
│   ├── tb_immgen.v
│   ├── tb_alu_ctrl.v
│   ├── tb_control.v
│   └── tb_dmem.v
├── sim/               # Simulation outputs — gitignored
├── program.mem        # Test program in RV32I hex machine code
├── .gitignore
└── README.md
```

---

## Simulation

### Requirements

```bash
sudo apt install iverilog gtkwave
```

### Run individual module tests

```bash
# Register file
iverilog -o sim/regfile.out tb/tb_regfile.v src/regfile.v && vvp sim/regfile.out

# ALU
iverilog -o sim/alu.out tb/tb_alu.v src/alu.v && vvp sim/alu.out

# Program counter
iverilog -o sim/pc.out tb/tb_pc.v src/pc.v && vvp sim/pc.out

# Instruction memory
iverilog -o sim/imem.out tb/tb_imem.v src/imem.v && vvp sim/imem.out

# Immediate generator
iverilog -o sim/immgen.out tb/tb_immgen.v src/immgen.v && vvp sim/immgen.out

# ALU control
iverilog -o sim/alu_ctrl.out tb/tb_alu_ctrl.v src/alu_ctrl.v && vvp sim/alu_ctrl.out

# Control unit
iverilog -o sim/control.out tb/tb_control.v src/control.v && vvp sim/control.out

# Data memory
iverilog -o sim/dmem.out tb/tb_dmem.v src/dmem.v && vvp sim/dmem.out
```

### Run full processor simulation

```bash
iverilog -o sim/top.out tb/tb_top.v \
  src/top.v src/pc.v src/imem.v src/regfile.v src/immgen.v \
  src/alu_ctrl.v src/alu.v src/dmem.v src/control.v
vvp sim/top.out
```

### View waveforms in GTKWave

```bash
gtkwave sim/top.vcd
```

---

## Test Program

The processor is verified by executing the following RV32I assembly program
loaded from `program.mem`:

```asm
addi x1, x0, 5      # x1 = 5
addi x2, x0, 6      # x2 = 6
add  x3, x1, x2     # x3 = 11  (5 + 6)
sw   x3, 4(x2)      # mem[10]  = 11
lw   x5, 4(x2)      # x5 = mem[10] = 11
```

### Expected simulation output

```
PASS x1 = 5
PASS x2 = 6
PASS x3 = 11
PASS x5 = 11
--- top level test done ---
```

This program exercises R-type, I-type, S-type, and load instructions
in a single run, verifying the complete datapath end to end.

---

## Verification methodology

Every module was built and verified independently before integration:

- Each module has a dedicated self-checking testbench in `tb/`
- Testbenches use `if (got !== expected)` checks — no manual waveform inspection needed
- `!==` catches X and Z states that `!=` would miss
- Modules verified in dependency order: regfile → ALU → PC → imem → immgen → alu_ctrl → control → dmem → top

---

## Skills Demonstrated

- RTL design in Verilog — combinational and sequential logic
- RISC-V ISA — RV32I instruction encoding and formats (R/I/S/B/U/J)
- Modular hardware design with individual self-checking testbenches
- Digital design fundamentals — FSMs, datapaths, control units, muxes
- Instruction decode, immediate sign-extension, hazard-free single-cycle control
- Open-source EDA toolchain — Icarus Verilog, GTKWave, Verilator
- Commercial ASIC RTL-to-GDSII flow — Cadence Genus, Innovus, and SimVision (45nm `gsclib045`)

---

## ASIC RTL-to-GDSII Implementation (Cadence 45nm `gsclib045`)

The synthesizable core ([`src/riscv_core.v`](src/riscv_core.v)) was taken through a complete RTL-to-GDSII physical implementation flow using **Cadence Genus 21.1** (synthesis) and **Cadence Innovus 21.1** (floorplanning, power grid, placement, CTS, routing, and signoff) targeting the **45nm `gsclib045`** standard cell library at **200 MHz** (`5.0 ns` clock period).

### Post-Route PPA & Signoff Summary

| Metric | Result | Tool / Corner |
|---|---|---|
| **Target Clock Frequency** | **200 MHz** (`5.0 ns`) | Cadence Genus / Innovus |
| **Post-Route Setup Slack (WNS / TNS)** | **+0.040 ns** / **0.000 ns** (0 violating paths) | Innovus OCV (`slow.lib`, 125 °C) |
| **Post-Route Hold Slack (WNS / TNS)** | **+0.025 ns** / **0.000 ns** (0 violating paths) | Innovus OCV (`fast.lib`, 0 °C) |
| **Core Area / Chip Area** | **28,982.45 $\mu\text{m}^2$** / **37,792.67 $\mu\text{m}^2$** | Innovus (`66.02%` logic density, 99 rows) |
| **Standard Cell Logic Area** | **19,135.24 $\mu\text{m}^2$** (`6,012` synthesized cells, `1,024` FFs) | Genus / Innovus |
| **Total Post-Route Power** | **3.716 mW** (Internal: `2.572 mW`, Switching: `1.143 mW`, Leakage: `0.730 uW`) | Innovus (`VDD = 1.08 V`) |
| **Total Routed Wirelength** | **189,842.14 $\mu\text{m}$** (Metal1–Metal8) | Innovus NanoRoute |
| **Signoff DRC & Connectivity** | **0 DRC violations**, **0 connectivity errors** | `verify_drc` / `verifyConnectivity` |

### Synthesized Hierarchical Area Breakdown (Genus 45nm)

| Instance | Module | Cell Count | Cell Area ($\mu\text{m}^2$) |
|---|---|---:|---:|
| `REGFILE` | `regfile` | 4,056 | 13,539.34 |
| `ALU` | `alu` | 1,113 | 2,870.27 |
| `PC` | `pc` | 46 | 248.29 |
| `IMMGEN` | `immgen` | 83 | 199.51 |
| `CTRL` | `control` | 28 | 82.92 |
| `ALUCTRL` | `alu_ctrl` | 16 | 43.90 |

### Visualizations

#### 1. Placed & Routed Silicon Layout (Cadence Innovus)
![Innovus Physical Layout](docs/images/innovus_physical_layout.png)

#### 2. Module Hierarchy Floorplan — Amoeba View (Cadence Innovus)
![Innovus Amoeba Module View](docs/images/innovus_amoeba_modules.png)

#### 3. Power Grid & Synthesized Clock Tree (Cadence Innovus)
![Innovus Floorplan and CTS](docs/images/innovus_floorplan_cts.png)

#### 4. Full RV32I Instruction Execution Waveform (Cadence SimVision)
![SimVision Waveform](docs/images/simvision_waveform.png)

### Reproducing the Cadence Flow

```bash
source /nfsTOOLS/cadence_tools

# 1. Logic Synthesis (Cadence Genus)
cd cadence/synth && genus -batch -files genus_synth.tcl

# 2. Place & Route + GDSII Signoff (Cadence Innovus)
cd ../pnr && innovus -no_gui -files innovus_pnr.tcl
```

---

## Author

**Triyaksh**
Electronics and Communication Engineering
IIIT Dharwad
GitHub: https://github.com/triyaksh007