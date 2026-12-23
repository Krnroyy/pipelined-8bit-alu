
puts "\n===== V4.4 SYNTHESIS STARTED ====="

set REF $::env(LIB44)

puts "\n===== READ TIMING LIBRARY ====="

set_db library $REF/timing/slow_vdd1v2_basicCells.lib
set_db use_scan_seqs_for_non_dft false

puts "\n===== READ RTL ====="

read_hdl -sv ../rtl/alu8_pipeline.sv

elaborate alu8_pipeline

check_design

puts "\n===== READ CONSTRAINTS ====="

read_sdc constraints/alu45.sdc

puts "\n===== GENERIC SYNTHESIS ====="

syn_generic

puts "\n===== TECHNOLOGY MAPPING ====="

syn_map

puts "\n===== SYNTHESIS OPTIMIZATION ====="

syn_opt

puts "\n===== WRITE MAPPED NETLIST ====="

write_hdl > outputs/alu_synth.v

puts "\n===== TIMING REPORT ====="

report_timing > reports/timing.rpt

report_timing_summary > reports/timing_summary.rpt

puts "\n===== AREA REPORT ====="

report_area > reports/area.rpt

puts "\n===== POWER REPORT ====="

report_power > reports/power.rpt

puts "\n===== FINAL DESIGN CHECK ====="

check_design

puts "\n===== V4.4 SYNTHESIS COMPLETED ====="

exit
