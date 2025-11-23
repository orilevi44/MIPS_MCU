<div align="center">

# MIPS32 Single-Cycle MCU

![Verilog](https://img.shields.io/badge/Language-Verilog-blue)
![Architecture](https://img.shields.io/badge/Arch-MIPS32-red)
![Simulation](https://img.shields.io/badge/Tool-Icarus%20%7C%20GTKWave-purple)

A complete **System-on-Chip (SoC)** implementation based on the MIPS32 Single-Cycle architecture.
This project includes the CPU core, memory units, and memory-mapped peripherals (GPIO, UART), designed and simulated in Verilog.

<br>

<img src="simulation_waveform.png" alt="Simulation Waveform" width="900"/>

*Figure 1: Simulation of the MCU running a binary counter program. The GPIO pins (green graph) show a perfect linear increment, demonstrating correct fetch-decode-execute cycles.*

</div>

---

## Features

* **Core Architecture:** MIPS32 Single-Cycle (32-bit data/instruction).
* **Instruction Set Implementation:**
    *  **Arithmetic:** `ADD`, `SUB`, `ADDI`
    *  **Logical:** `AND`, `OR`, `XOR`, `NOR`
    *  **Shifts:** `SLLV`, `SRLV`
    *  **Memory:** `LW`, `SW`
    *  **Control Flow:** `BEQ`, `BNE`, `J` (Jump)
* **Peripherals:**
    * **GPIO:** 32-bit tri-state pins with configurable direction (Input/Output).
    * **UART TX:** Programmable baud rate divider and memory-mapped data interface.
* **Robust Design:** Fully synchronous reset logic and modular code structure.

## Project Structure

```text
├── rtl/                    # Register Transfer Level (Source Code)
│   ├── mcu.v               # Top Level Module (SoC)
│   ├── cpu.v               # MIPS CPU Core
│   ├── alu.v               # Arithmetic Logic Unit
│   ├── alu_control_unit.v  # ALU Control Decoder
│   ├── control.v           # Main Control Unit
│   ├── register_file.v     # Register File (32x32)
│   ├── gpio.v              # GPIO Controller
│   └── uart_tx.v           # UART Transmitter
├── tb/                     # Testbench Files (Verification)
│   ├── mcu_tb.v            # Top-Level System Testbench
│   ├── alu_tb.v            # ALU Unit Test
│   ├── control_tb.v        # Main Control Unit Test
│   ├── gpio_tb.v           # GPIO Peripheral Test
│   ├── memory_tb.v         # Data/Instruction Memory Test
│   ├── register_file_tb.v  # Register File Read/Write Test
│   └── uart_tx_tb.v        # UART Protocol Transmission Test
├── tests/                  # Assembly Test Vectors (Hex Files)
│   ├── alu_basic.hex       # ALU Arithmetic Tests
│   ├── counter.hex         # Binary Counter Program
│   ├── square_wave.hex     # GPIO Toggling Program
│   ├── uart_tx.hex         # UART Transmission Test
│   └── ...                 # Additional Feature Tests
├── run_sim.bat             # Simulation Automation Script (Windows)
└── README.md               # Project Documentation
```
## Memory Map

The MCU uses a unified 32-bit address space. Peripherals are accessed via Memory-Mapped I/O (MMIO).

| Address Range | Device | Description |
| :--- | :--- | :--- |
| `0x0000_0000` - `0x0000_0FFF` | **RAM** | Data Memory (1KB) |
| `0x0000_1000` | **GPIO_DIR** | Direction Register (`0`=In, `1`=Out) |
| `0x0000_1004` | **GPIO_DATA** | Data Output / Input Register |
| `0x0000_1008` | **UART_DATA** | Write byte to transmit |
| `0x0000_100C` | **UART_DIV** | Set Baud Rate Divider |

## Simulation & Testing

The project includes an automated batch script (`run_sim.bat`) to compile and simulate the design using **Icarus Verilog** and **GTKWave**.

### Prerequisites
* **Icarus Verilog** (Simulator)
* **GTKWave** (Waveform Viewer)

### How to Run
1.  Clone the repository.
2.  Double-click `run_sim.bat` (or run via command line).
3.  **Choose a Program from the menu:**
    * `[1-7] System Tests` - Full MCU simulations (Counter, Square Wave, UART, etc).
    * `[8] Unit Tests` - Specific block verification (e.g., ALU only).
4.  The script will compile the code, generate the Hex file, run the simulation, and automatically open GTKWave.

## Implementation Notes

* **Memory Alignment:** The CPU utilizes Word-Aligned memory access. Byte-level instructions (`LB`, `SB`) are not currently implemented; all memory operations must be 4-byte aligned.
* **Clock:** Simulation runs at a virtual 100MHz clock (10ns period).

## Future Roadmap

- [ ] Implementation of UART RX (Receiver).
- [ ] Adding Interrupt Support (IRQ).
- [ ] Pipelining the CPU (5-Stage Pipeline).

---
<div align="center">
  <p>Developed by Ori Levi</p>
</div>