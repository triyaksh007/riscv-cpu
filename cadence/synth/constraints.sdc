# Timing Constraints for RV32I Single-Cycle Processor Core (45nm gsclib045)
create_clock -name clk -period 5.0 -waveform {0.0 2.5} [get_ports clk]
set_clock_uncertainty 0.10 [get_clocks clk]
set_clock_transition  0.10 [get_clocks clk]

set_input_delay  0.50 -clock clk [remove_from_collection [all_inputs] [get_ports clk]]
set_output_delay 0.50 -clock clk [all_outputs]

set_driving_cell -lib_cell BUFX4 [remove_from_collection [all_inputs] [get_ports clk]]
set_load 0.02 [all_outputs]
