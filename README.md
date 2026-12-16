# UART (Verilog)

A simple UART transmitter and receiver written in Verilog, simulated in ModelSim.

Frame format: **8N1** — 1 start bit (0), 8 data bits (LSB first), 1 stop bit (1), no parity.

```
idle  start  b0 b1 b2 b3 b4 b5 b6 b7  stop  idle
 1      0    ── 8 data bits, LSB first ──   1     1
```

## Files

| File | Description |
|---|---|
| `UART_TX.v` | Transmitter |
| `UART_RX.v` | Receiver |
| `UART_TX_tb.v` | Testbench for the transmitter |
| `UART_RX_tb.v` | Self-checking testbench for the receiver |

## Parameters

Both modules take the same parameters:

| Parameter | Default | Meaning |
|---|---|---|
| `CLK_FREQ` | 50_000_000 | System clock in Hz |
| `BAUD` | 9600 | Baud rate |

Clock cycles per bit = `CLK_FREQ / BAUD` (5208 with the defaults). The testbenches override these with
`CLK_FREQ = 40`, `BAUD = 10` so one bit lasts only 4 clocks and the waveforms stay short.

## UART_TX

| Port | Dir | Description |
|---|---|---|
| `clk` | in | System clock |
| `rst` | in | Reset, active-low |
| `start` | in | Pulse high for one clock to send `data` |
| `data[7:0]` | in | Byte to send |
| `tx` | out | Serial output (idles high) |
| `busy` | out | High while a frame is being sent |

States: **IDLE** (wait for `start`) → **LOAD** (build the 10-bit frame `{1, data, 0}`) → **TRANSMIT**
(send one bit per baud period) → back to IDLE.

Only pulse `start` when `busy` is low.

## UART_RX

| Port | Dir | Description |
|---|---|---|
| `clk` | in | System clock |
| `rst` | in | Reset, active-low |
| `rx` | in | Serial input |
| `data[7:0]` | out | Last byte received |
| `busy` | out | High while a frame is being received |

States: **IDLE** → **START** → **DATA** → IDLE.

- **Mid-bit sampling:** after the falling edge of the start bit, the receiver waits half a bit period,
  then samples every full bit period, so every sample lands in the middle of a bit.
- **Glitch rejection:** if `rx` goes back high before half a bit has passed, the start is ignored.
- **Stop-bit check:** `data` is only updated if the stop bit is 1; otherwise the byte is dropped.
- A new byte is ready in `data` when `busy` falls from 1 to 0.

## Simulation (ModelSim)

In the ModelSim Transcript:

```
cd <path to this folder>
vlib work

vlog UART_RX.v UART_RX_tb.v
vsim UART_RX_tb
add wave -r /*
run -all
```

For the transmitter, use `UART_TX.v UART_TX_tb.v` and `vsim UART_TX_tb` instead
(run `quit -sim` first if another simulation is loaded).

Note: `vlog` takes file names (`.v`), `vsim` takes the top module name (no `.v`).

## Results

### Receiver — self-checking testbench

The testbench sends `11000101`, `00000000`, `11111111`, then `10100101` and `00111100` back to back,
and finally a 1-clock glitch on `rx`. All tests pass:

![RX testbench transcript](screenshots/rx_transcript.png)

Waveform: `state` goes IDLE (`001`) → START (`010`) → DATA (`011`, short) for each byte, `bit_count` counts
through the data bits, and `data` updates to each received byte when `busy` falls:

![RX waveform](screenshots/rx_waveform.png)

### Transmitter

Sending `11000101`: after the `start` pulse, `busy` goes high, `tx_data` is loaded with the frame
`1_11000101_0`, and `tx` shows the start bit, the data bits LSB first (`1,0,1,0,0,0,1,1`) and the stop bit:

![TX waveform](screenshots/tx_waveform.png)

## Known limitations / next steps

- No two-flop synchronizer on `rx` yet (needed on real hardware, not in simulation).
- No parity and no framing-error output.
- Next: a loopback testbench connecting `UART_TX.tx` to `UART_RX.rx`.
