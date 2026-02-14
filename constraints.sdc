# Timing Constraints for Low-Power SoC
# SDC (Synopsys Design Constraints) format

# Create clock
create_clock -name clk -period 10.0 [get_ports clk]

# Set input delay (relative to clock)
set_input_delay -clock clk -max 2.0 [all_inputs]
set_input_delay -clock clk -min 0.5 [all_inputs]

# Set output delay (relative to clock)
set_output_delay -clock clk -max 2.0 [all_outputs]
set_output_delay -clock clk -min 0.5 [all_outputs]

# Set clock uncertainty (jitter + skew)
set_clock_uncertainty -setup 0.5 [get_clocks clk]
set_clock_uncertainty -hold 0.2 [get_clocks clk]

# Set clock transition
set_clock_transition 0.1 [get_clocks clk]

# Set load capacitance for outputs
set_load 0.05 [all_outputs]

# Set driving cell for inputs
# set_driving_cell -lib_cell sky130_fd_sc_hd__buf_1 [all_inputs]

# Set max fanout
set_max_fanout 10 [current_design]

# Set max transition
set_max_transition 0.5 [current_design]

# False paths (if any)
# set_false_path -from [get_ports rst_n] -to [all_registers]

# Multi-cycle paths (if any)
# set_multicycle_path -setup 2 -from [get_pins ...] -to [get_pins ...]
