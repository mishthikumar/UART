 # UART in Verilog

A UART (Universal Asynchronous Receiver/Transmitter) written in Verilog, with a baud rate generator and a self-checking testbench. The transmitter output is looped back into the receiver, so the whole path can be verified in simulation.

## Features

- 8N1 frame: 1 start bit, 8 data bits (LSB first), no parity, 1 stop bit
- 9600 baud from a 50 MHz clock, configurable through parameters
- 16x oversampling receiver that samples near the middle of each bit
- FSM-based transmitter and receiver
- Single clock domain, using enable ticks instead of divided clocks

## Architecture

```
                    +---------------------+
          clk ----->| baud_rate_generator |
                    +----+-----------+----+
                         | tx_enb    | rx_enb
                         v           v
                   +-----------+   +----------+
    data_in[7:0] ->|           |   |          |-> data_out[7:0]
          wr_enb ->|transmitter|-->| receiver |-> rdy
            busy <-|           |tx |          |<- rdy_clr
                   +-----------+   +----------+
```

## Modules

| Module | Function |
|---|---|
| `baud_rate_generator` | Produces one-clock enable ticks for TX and RX |
| `transmitter` | States: idle, start, data, stop |
| `receiver` | States: start, data, stop. Accepts a byte only if the stop bit is high |
| `uart_top` | Connects the three modules in loopback |

## Ports of `uart_top`

| Port | Direction | Width | Description |
|---|---|---|---|
| `clk` | input | 1 | System clock (50 MHz) |
| `reset` | input | 1 | Synchronous, active high |
| `wr_enb` | input | 1 | Pulse for one clock to send `data_in` |
| `data_in` | input | 8 | Byte to transmit |
| `rdy_clr` | input | 1 | Clears `rdy` |
| `data_out` | output | 8 | Last byte received |
| `busy` | output | 1 | Transmitter is working; writes are ignored |
| `rdy` | output | 1 | A byte has arrived; stays high until cleared |

## How it works

### Baud rate generator

| Tick | Divisor | At 50 MHz, 9600 baud | Purpose |
|---|---|---|---|
| `tx_enb` | `CLK_FREQ / BAUD` | 5208 | One per transmitted bit |
| `rx_enb` | `CLK_FREQ / (BAUD * 16)` | 325 | 16 per bit, for sampling |

### Transmitter

- **Idle:** holds the line high and latches `data_in` on `wr_enb`.
- **Start:** drives the line low on the next `tx_enb`.
- **Data:** sends one bit per `tx_enb`, LSB first.
- **Stop:** drives the line high and returns to idle.

`busy` falls as the stop bit begins. A byte written right away still waits for the next tick, so the stop bit keeps its full length.

### Receiver

- **Start:** waits for the line to stay low for 8 ticks, which rejects short glitches.
- **Data:** samples every 16 ticks, near the middle of each bit.
- **Stop:** if the line is high, updates `data_out` and sets `rdy`. Otherwise the byte is discarded.

## Running the simulation

```bash
iverilog -g2012 design.sv testbench.sv
vvp a.out
gtkwave dump.vcd
```

## Results

The testbench sends two bytes, compares each with what was received, and stops with a timeout if the design hangs.

```
PASS: received 41
PASS: received 55
```

![Simulation waveform](images/waveform.png)

## Limitations and future work

- Verified in simulation only, not yet on hardware
- No external `tx` and `rx` pins on `uart_top`
- No synchronizer on `rx`
- No parity bit or framing error flag
