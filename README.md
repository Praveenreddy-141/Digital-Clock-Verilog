# Digital Clock Using Verilog HDL

## About the Project

I developed a digital clock using Verilog HDL as part of my FPGA learning. I designed the circuit in Xilinx Vivado and implemented it on the Nexys A7 FPGA board.

Through this project, I got practical experience with digital logic design, counters, clock division, and seven-segment displays.

## Tools and Hardware Used

- Verilog HDL
- Xilinx Vivado
- Nexys A7 FPGA Board (XC7A100T)
- 100 MHz onboard clock

## How It Works

The FPGA board provides a 100 MHz clock signal. I used clock division to generate a slower timing signal for the digital clock. Counters keep track of the time, and the output is displayed using seven-segment displays.

## Project Files

| File | Description |
|---|---|
| `digital_clock_top.v` | Main Verilog code |
| `digital_clock_tb.v` | Testbench for simulation |
| `digital_clock_top.xdc` | FPGA pin assignments |

## Project Images

### FPGA Implementation
![FPGA Output](fpga_output.jpeg)

![FPGA View](fpga_view.jpeg)

### Circuit Design
![Schematic](schematic.jpeg)

![Input Output Planning](input%20output%20planning.jpeg)

### Simulation Results
![Simulation 1](simulation.jpeg)

![Simulation 2](simulation2.jpeg)

## What I Learned

- Writing and testing Verilog modules.
- Working with counters and clock dividers.
- Understanding sequential circuits.
- Interfacing seven-segment displays.
- Synthesizing and implementing a design on an FPGA board.

## Conclusion

This project helped me connect the digital electronics concepts I studied with a practical FPGA implementation. It also improved my understanding of Verilog HDL and hardware debugging.

**Developed by:** Praveen Reddy


