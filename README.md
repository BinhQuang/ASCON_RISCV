# Lightweight Cryptographic Hardware Accelerator for RISC-V SoC

## Overview
This project presents the hardware implementation of a multi-mode ASCON cryptographic accelerator (NIST Lightweight Cryptography standard) integrated into a 32-bit RISC-V Steel Core System-on-Chip (SoC). The core supports four primary security operations: Authenticated Encryption with Associated Data (AEAD), Hash (HASH), Message Authentication Code (MAC), and Pseudorandom Function (PRF).

The design focuses on optimizing area and performance by reusing a shared 320-bit sponge permutation core, making it suitable for resource-constrained IoT end-nodes and embedded systems.

## Key Features
- **Multi-Mode Support:** Implements ASCON-AEAD, ASCON-HASH, ASCON-MAC, and ASCON-PRF within a single compact IP core.
- **Round-Based Architecture:** Reuses a single 320-bit permutation datapath to minimize logic element and register utilization.
- **Wishbone Bus Interconnect:** Integrated as a Memory-Mapped I/O (MMIO) peripheral via a 32-bit Wishbone Slave Wrapper.
- **Software Drivers:** Includes C-based Hardware Abstraction Layer (HAL) APIs for seamless hardware-software co-design and control.
- **Full Verification:** Achieved 100% functional coverage through automated data-driven testbenches in ModelSim.

## Repository Structure
- `RTL/`: Verilog HDL source files for the ASCON Crypto Core, Wishbone Wrapper, and Top-level SoC.
- `Testbench/`: ModelSim testbenches and automated test vectors for verification.
- `Hex_file/`: Compiled C firmware for the RISC-V Steel Core processor.
- `ASCON_KIT.qpf / ASCON_KIT.qsf`: Intel Quartus Prime project and pin assignment configuration files.
- `top.sdc`: Synopsys Design Constraints file for timing analysis.

## Hardware Implementation & Results
- **Target Platform:** Altera DE2 FPGA Board (Cyclone II)
- **Maximum Frequency (Fmax):** 134.16 MHz
- **Logic Utilization:** 2,876 LUTs (~36% of total SoC logic)
- **Internal Memory:** 0 Memory Bits (pure combinational logic design)
- **Power Consumption:** 220.86 mW total thermal power dissipation

### Practical Throughput
- **ASCON-MAC:** 2,617.76 Mbps (0.41 cycles/byte)
- **ASCON-PRF:** 2,104.47 Mbps (0.51 cycles/byte)
- **ASCON-AEAD:** 1,219.64 Mbps (0.88 cycles/byte)
- **ASCON-HASH:** 654.44 Mbps (1.64 cycles/byte)

## Tools & Technologies
- **Hardware Description Language:** Verilog HDL
- **ISA & Interconnect:** RISC-V RV32I, Wishbone B4 Bus Standard
- **EDA Tools:** Intel Quartus Prime, ModelSim, TimeQuest Timing Analyzer, PowerPlay Power Analyzer
- **Software Toolchain:** RISC-V GCC, C Programming Language

## Author
Nguyen Pham Quang Binh  
Faculty of Computer Engineering  
University of Information Technology (UIT), VNU-HCM