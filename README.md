# COMPE 470L Labs (2026)

My Verilog labs for COMPE 470L, all for the Basys 3 FPGA board. Each folder has the Verilog source and the `.xdc` pin file.

| Folder | What it does |
| --- | --- |
| `Lab 2` | Shows the number on switches SW0-SW3 (0-9) on one 7-segment digit |
| `Lab 3` | Counts down from F to 0 in hex on one digit, once per second |
| `Lab 4` | UART transmitter: sends the byte on the switches at 9600 baud when you press the button |
| `Lab 5` | UART receiver: reads bytes from the PC at 9600 baud and echoes them back |
| `Lab 6` | 12-hour digital clock with an alarm, shown on the 4-digit display |

## Lab 6 controls

- `SW1 SW0 = 00`: clock runs, alarm off
- `SW1 SW0 = 01`: set the alarm (the clock pauses)
- `SW1 SW0 = 10`: clock runs, alarm on (LED 0 lights for a few seconds when it goes off)
- Up button adds an hour, right button adds a minute, center button resets

## Build

In Vivado, make an RTL project for the Basys 3 (`xc7a35tcpg236-1`), add the `.v` files from one lab folder (skip the `_tb.v` files) and its `.xdc`, then synthesize and program the board.

## Simulate

You need [Icarus Verilog](https://steveicarus.github.io/iverilog/). Each testbench prints `PASS` or stops with an error.

```
cd "Lab 5"
iverilog -o uart_sim uart_rx.v uart_tx.v uart_rx_tb.v
vvp uart_sim

cd "../Lab 6"
iverilog -o clock_sim alarm_register.v bcd_to_7seg.v clock_divider.v debouncer.v digital_clock_top.v display_mux.v time_counter.v digital_clock_tb.v
vvp clock_sim
iverilog -o counter_sim time_counter.v time_counter_tb.v
vvp counter_sim
```
