
create_clock -name core_clock -period 3.0 [get_ports clk]

set_clock_uncertainty 0.1 [get_clocks core_clock]

set data_inputs [get_ports {in_valid in_op* in_a* in_b*}]

set_input_delay -max 1.2 -clock core_clock $data_inputs
set_input_delay -min 0.0 -clock core_clock $data_inputs

set_output_delay -max 1.2 -clock core_clock [all_outputs]
set_output_delay -min 0.0 -clock core_clock [all_outputs]

set_input_transition 0.1 $data_inputs

set_load 0.01 [all_outputs]
