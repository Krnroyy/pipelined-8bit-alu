
if {[catch {

    set corner $::env(STA_CORNER)

    set lib $::env(LIB44)

    set OUT reports/tempus/$corner

    file mkdir $OUT

    puts "\n===== TIMING CORNER: $corner ====="

    read_lib $lib/timing/${corner}_vdd1v2_basicCells.lib

    puts "\n===== READ FINAL NETLIST ====="

    read_verilog outputs/final/alu_final.v

    set_top_module alu8_pipeline

    puts "\n===== READ TIMING CONSTRAINTS ====="

    read_sdc outputs/final/alu_final.sdc

    puts "\n===== READ EXTRACTED PARASITICS ====="

    read_spef outputs/final/alu_final.spef

    puts "\n===== CONFIGURE TIMING ANALYSIS ====="

    set_design_mode -process 45

    set_analysis_mode \
        -analysisType onChipVariation \
        -cppr both

    set_propagated_clock [get_clocks core_clock]

    set_delay_cal_mode -SIAware true

    set_si_mode -enable_delay_report true

    report_analysis_mode > $OUT/analysis_mode.rpt

    puts "\n===== CHECK PARASITIC ANNOTATION ====="

    report_annotated_parasitics \
        > $OUT/parasitic_annotation.rpt

    puts "\n===== CHECK TIMING CONSTRAINTS ====="

    check_timing -verbose > $OUT/check_timing.rpt

    puts "\n===== WORST SETUP PATH ====="

    report_timing -late \
        -max_paths 1 \
        -path_type full_clock \
        -net

    report_timing -late \
        -max_paths 20 \
        -path_type full_clock \
        -net \
        > $OUT/setup.rpt

    puts "\n===== WORST HOLD PATH ====="

    report_timing -early \
        -max_paths 1 \
        -path_type full_clock \
        -net

    report_timing -early \
        -max_paths 20 \
        -path_type full_clock \
        -net \
        > $OUT/hold.rpt

    puts "\n===== CORNER COMPLETED: $corner ====="

} err]} {

    puts "TEMPUS FAILED: $err"

    puts $::errorInfo
}

exit
