
if {[catch {

    puts "\n===== RESTORE CTS CHECKPOINT ====="

    setGenerateViaMode -auto true

    restoreDesign checkpoints/07_CTS.enc.dat alu8_pipeline

    setMultiCpuUsage -localCpu 4

    puts "\n===== RESTORE CELL RESTRICTIONS ====="

    source scripts/double_height_cells.tcl

    foreach cell $double_cells {

        set libcells [get_lib_cells -quiet */$cell]

        if {[sizeof_collection $libcells] > 0} {
            setDontUse $cell true
        }
    }

    puts "\n===== DESIGN BEFORE OPTIMIZATION ====="

    set before [llength [dbGet top.insts.name]]

    puts "Instances before optimization: $before"

    puts "\n===== CONFIGURE HOLD OPTIMIZATION ====="

    setOptMode -holdTargetSlack 0.020

    puts "\n===== AUTOMATIC HOLD FIXING ====="

    optDesign -postCTS -hold \
        -holdVioData reports/postCTS/remaining_hold.rpt

    puts "\n===== DESIGN AFTER OPTIMIZATION ====="

    set after [llength [dbGet top.insts.name]]

    puts "Instances after optimization: $after"

    puts "Net instance increase: [expr {$after - $before}]"

    puts "\n===== RECONNECT POWER AND GROUND ====="

    globalNetConnect VDD -type pgpin -pin VDD -inst *

    globalNetConnect VSS -type pgpin -pin VSS -inst *

    puts "\n===== CHECK STANDARD CELL COMPATIBILITY ====="

    set bad 0

    foreach inst [dbGet top.insts] {

        set cell [dbGet $inst.cell.name]

        if {[lsearch -exact $double_cells $cell] >= 0} {

            puts "Incompatible: [dbGet $inst.name] $cell"

            incr bad
        }
    }

    puts "Incompatible instances: $bad"

    if {$bad > 0} {
        error "Optimization introduced incompatible cells"
    }

    puts "\n===== CHECK PLACEMENT ====="

    checkPlace reports/postCTS/placement.rpt

    reportDesignUtil

    puts "\n===== SETUP TIMING ====="

    timeDesign -postCTS \
        -outDir reports/postCTS \
        -prefix alu_setup

    puts "\n===== HOLD TIMING ====="

    timeDesign -postCTS -hold \
        -outDir reports/postCTS \
        -prefix alu_hold

    puts "\n===== CLOCK TREE REPORT ====="

    report_ccopt_clock_trees \
        -file reports/postCTS/clock_trees.rpt

    report_ccopt_skew_groups \
        -file reports/postCTS/skew_groups.rpt

    puts "\n===== POWER CONNECTIVITY ====="

    verifyConnectivity -type special -net VDD

    verifyConnectivity -type special -net VSS

    puts "\n===== POWER DRC ====="

    verify_drc -check_only special \
        -ignore_trial_route \
        -report reports/postCTS/special_drc.rpt

    puts "\n===== SAVE OPTIMIZED CHECKPOINT ====="

    saveDesign checkpoints/08_postCTS_opt.enc

    puts "\n===== POST CTS OPTIMIZATION COMPLETED ====="

} err]} {

    puts "STAGE FAILED: $err"

    puts $::errorInfo
}

exit
