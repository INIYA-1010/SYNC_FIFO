# Parameterized Synchronous FIFO (`SYNC_FIFO`) — Verilog RTL

[![RTL Simulation CI](https://github.com/INIYA-1010/SYNC_FIFO/actions/workflows/rtl-sim.yml/badge.svg)](https://github.com/INIYA-1010/SYNC_FIFO/actions/workflows/rtl-sim.yml)
![Language](https://img.shields.io/badge/HDL-Verilog--2005-blue)
![Params](https://img.shields.io/badge/Default-256%20%C3%97%208--bit-informational)
![Verification](https://img.shields.io/badge/Tests-8%2F8%20PASS%20(0%20FAIL)-brightgreen)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A parameterized **Single-Clock Synchronous FIFO (`sync_fifo`)** in synthesizable Verilog HDL (`MEM_DEPTH = 256`, `DATA_WIDTH = 8`), featuring circular read/write pointers (`$clog2(MEM_DEPTH)` bits) and registered synchronous read/write memory access.

---

## Port Interface ([`design/sync_fifo.v`](design/sync_fifo.v))
| Port | Width | Direction | Description |
|---|---|---|---|
| `clk` | `1` | Input | System clock |
| `rst_n` | `1` | Input | Active-low synchronous reset |
| `wr_en` | `1` | Input | Write enable (`!full`) |
| `rd_en` | `1` | Input | Read enable (`!empty`) |
| `wr_data` | `DATA_WIDTH` (`8`) | Input | Input data bus |
| `rd_data` | `DATA_WIDTH` (`8`) | Output | Registered output data bus |
| `full` | `1` | Output | `(wr_ptr + 1'b1) == rd_ptr` full indicator |
| `empty` | `1` | Output | `wr_ptr == rd_ptr` empty indicator |

## Quick Simulation (Icarus Verilog)
```bash
git clone https://github.com/INIYA-1010/SYNC_FIFO.git
cd SYNC_FIFO
iverilog -g2005 -o sim.vvp design/sync_fifo.v tb/tb_sync_fifo.v
vvp sim.vvp
```
