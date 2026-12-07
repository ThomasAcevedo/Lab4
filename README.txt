Step-by-step in Vivado
New project. Create an RTL project and pick the Nexys A7 board (or part XC7A100T-1CSG324C, or XC7A50T if you have the 50T).
Design source. Add mult.vhd. It holds all three components, matching your template.
Constraints. Add nexys_a7.xdc. It has the clock line, with the underscores the PDF text dropped (create_clock -period 10 -name clk [get_ports clk]). It also has the pin map from the PDF:
clk goes to E3.
a goes to switches 15-8.
b goes to switches 7-0.
The output p (called r in the PDF) goes to LEDs 15-0.

I checked the pin numbers against Digilent's master XDC. Switches 8 and 9 use LVCMOS18, same as Digilent's file.

Simulation sources. Add sim.vhd, the TA file, which holds both testbenches. Then add mult8x8.dat using the steps on PDF page 5 (set Files of type to All files).
Report run.
Set mult_tb as the simulation top (right-click it → Set as Top).
Run Behavioral Simulation, then run for about 140 us (type run 140us in the Tcl console).
The Tcl console should end with "Simulation Passed!". Copy that text into your report. Don't include waveforms.
If it says it can't open mult8x8.dat, copy the file into <project>.sim/sim_1/behav/xsim/.
Demo run. Set mult_sim as the top and run. These are the four demo vectors, and the expected products are:
6 × 27 = 0x00A2
251 × 0 = 0x0000
224 × 24 = 0x1500
255 × 255 = 0xFE01
Area. Run Synthesis, then Implementation, then Report Utilization. Record the LUT and FF counts.
Timing. After Implementation, run Report Timing Summary. Record the worst negative slack (WNS), and compute the max frequency as 1 / (10 ns − WNS).
Board demo. Generate the bitstream, program the board, and set the switches to the four demo values. The LEDs show the product, one clock cycle later than the switches.
Things worth knowing
Generic on mult. The TA's testbench does generic map(n => 8) on mult, but the PDF's entity has no generic. I gave mult a generic n that defaults to 8 so it compiles. It is still the 8-bit multiplier.
Latency. The wrapper registers a and b on the way in and p on the way out, so the result takes 2 clock cycles. The testbench waits 2 periods per vector, which matches.
Testbench stops. The clock never stops, so the simulation won't end by itself. That's why you set a run time.
Possible error in sim.vhd. I had to put a space in 1ns (1 ns) to compile it in GHDL. I only changed my test copy, not the file I'm giving you, since Vivado accepts it as is.
Mult
VHD
Nexys a7
