# UART Transmitter-Receiver — Verilog HDL

A fully synthesizable UART (Universal Asynchronous Receiver/Transmitter)
communication system, with both transmitter and receiver designed from
scratch in Verilog HDL and verified via self-checking simulation.

## Features
- Custom UART TX module: start bit → 8 data bits → parity bit → stop bit
- Custom UART RX module: oversampling-based bit detection, mid-bit start
  detection, parity verification
- Odd/even parity generation and checking (XOR-based)
- Fully self-checking testbench — TX output directly drives RX input,
  asserts received byte matches transmitted byte across multiple test cases
- Verified across edge cases: 0x00, 0xFF, and mixed bit patterns

## Files
| File | Description |
|------|-------------|
| `uart_tx.v` | UART Transmitter FSM |
| `uart_rx.v` | UART Receiver FSM |
| `uart_tb.v` | Self-checking testbench (TX → RX loopback) |

## Tools
- **Icarus Verilog** v12.0 — compilation and simulation
- **GTKWave** — waveform visualization

## How to Run

### Prerequisites
Install Icarus Verilog (includes GTKWave):
- Windows: http://bleyer.org/icarus/
- Linux: `sudo apt install iverilog`

### Simulate
```bash
iverilog -o uart_sim uart_tb.v uart_tx.v uart_rx.v
vvp uart_sim
```

### View Waveforms
```bash
gtkwave uart.vcd
```

## Simulation Output
PASS: Sent 8'ha5 | Received 8'ha5 | Parity OK
PASS: Sent 8'h3c | Received 8'h3c | Parity OK
PASS: Sent 8'hff | Received 8'hff | Parity OK
PASS: Sent 8'h0  | Received 8'h0  | Parity OK
PASS: Sent 8'h7e | Received 8'h7e | Parity OK

## Protocol Frame Format
[ START BIT (0) ][ D0 D1 D2 D3 D4 D5 D6 D7 ][ PARITY BIT ][ STOP BIT (1) ]