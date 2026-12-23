
if {[catch {

    puts "\n===== RESTORE POST CTS DESIGN ====="

    setGenerateViaMode -auto true

    restoreDesign checkpoints/08_postCTS_opt.enc.dat alu8_pipeline

    setMultiCpuUsage -localCpu 4

    puts "\n===== DESIGN BEFORE ROUTING ====="

    puts "Instances: [llength [dbGet top.insts.name]]"

    puts "Nets: [llength [dbGet top.nets.name]]"

    puts "\n===== CHECK PLACEMENT ====="

    checkPlace reports/routing/pre_route_placement.rpt

    puts "\n===== RESTORE CELL RESTRICTIONS ====="

    source scripts/double_height_cells.tcl

    foreach cell $double_cells {

        set libcells [get_lib_cells -quiet */$cell]

        if {[sizeof_collection $libcells] > 0} {
            setDontUse $cell true
        }
    }

    puts "\n===== CONFIGURE ROUTING ====="

    setNanoRouteMode -routeWithTimingDriven true

    puts "\n===== GLOBAL AND DETAILED ROUTING ====="

    routeDesign

    puts "\n===== SAVE ROUTED CHECKPOINT ====="

    saveDesign checkpoints/09_routed.enc

    puts "\n===== SIGNAL CONNECTIVITY ====="

    verifyConnectivity -type regular

    puts "\n===== POWER CONNECTIVITY ====="

    verifyConnectivity -type special -net VDD

    verifyConnectivity -type special -net VSS

    puts "\n===== ROUTING DESIGN RULE CHECK ====="

    verify_drc -check_only all \
        -report reports/routing/all_drc.rpt

    puts "\n===== SIGNAL ROUTING DRC ====="

    verify_drc -check_only regular \
        -report reports/routing/signal_drc.rpt

    puts "\n===== POWER ROUTING DRC ====="

    verify_drc -check_only special \
        -report reports/routing/power_drc.rpt

    puts "\n===== RC EXTRACTION ====="

    setExtractRCMode \
        -engine postRoute \
        -effortLevel low

    extractRC

    puts "\n===== POST ROUTE SETUP TIMING ====="

    timeDesign -postRoute \
        -outDir reports/routing \
        -prefix alu_setup

    puts "\n===== POST ROUTE HOLD TIMING ====="

    timeDesign -postRoute -hold \
        -outDir reports/routing \
        -prefix alu_hold

    puts "\n===== DESIGN UTILIZATION ====="

    reportDesignUtil

    puts "\n===== POWER REPORT ====="

    report_power > reports/routing/power.rpt

    puts "\n===== SAVE ROUTED DESIGN WITH PARASITICS ====="

    saveDesign -rc checkpoints/10_routed_RC.enc

    puts "\n===== ROUTING COMPLETED ====="

} err]} {

    puts "ROUTING STAGE FAILED: $err"

    puts $::errorInfo
}

exit
