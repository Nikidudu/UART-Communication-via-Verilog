First Verilog Project !!

# UART Communication via Verilog

## How to use

1. Install a verilog simulation tool and waveform viewer, here i used icarus verilog and GTKwave to view the waveforms. 
2. Clone the repository 
3. Simulate and Launch, for icarus and gtk wave:

```bash
$ iverilog -o sim uart.v tb.v
$ vvp sim
$ gtkwave uart.vcd
```

NOTE: Change the tick rate if using real FPGA. In baud_rate module, from 1 => 50000000 / (baud_rate * 16)
