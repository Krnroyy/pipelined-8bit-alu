
if {[catch {

    puts "\n===== RESTORE POST ROUTE DESIGN ====="

    setGenerateViaMode -auto true

    restoreDesign checkpoints/11_postRoute_STA.enc.dat alu8_pipeline

    setMultiCpuUsage -localCpu 4

    puts "\n===== DESIGN BEFORE FILLER INSERTION ====="

    set before [llength [dbGet top.insts.name]]

    puts "Instances before fillers: $before"

    puts "\n===== INSERT STANDARD CELL FILLERS ====="

    addFiller \
        -cell {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} \
        -prefix FILLER \
        -doDRC \
        -markFixed

    set after [llength [dbGet top.insts.name]]

    puts "Instances after fillers: $after"

    puts "Fillers inserted: [expr {$after - $before}]"

    puts "\n===== CHECK FILLER PLACEMENT ====="

    checkFiller

    puts "\n===== RECONNECT POWER AND GROUND ====="

    globalNetConnect VDD -type pgpin -pin VDD -inst *

    globalNetConnect VSS -type pgpin -pin VSS -inst *

    puts "\n===== CHECK FINAL PLACEMENT ====="

    checkPlace reports/final/placement.rpt

    puts "\n===== VERIFY SIGNAL CONNECTIVITY ====="

    verifyConnectivity -type regular

    puts "\n===== VERIFY POWER CONNECTIVITY ====="

    verifyConnectivity -type special -net VDD

    verifyConnectivity -type special -net VSS

    puts "\n===== VERIFY FINAL ROUTING DRC ====="

    verify_drc -check_only all \
        -report reports/final/routing_drc.rpt

    puts "\n===== VERIFY GEOMETRY ====="

    verifyGeometry -report reports/final/geometry.rpt

    puts "\n===== SAVE FILLED DESIGN ====="

    saveDesign checkpoints/12_filled.enc

    puts "\n===== CONFIGURE FINAL TIMING ANALYSIS ====="

    setAnalysisMode \
        -analysisType onChipVariation \
        -cppr both

    setDelayCalMode -SIAware true

    setExtractRCMode \
        -engine postRoute \
        -effortLevel low

    extractRC

    puts "\n===== FINAL SETUP TIMING ====="

    timeDesign -postRoute \
        -outDir reports/final \
        -prefix alu_setup

    puts "\n===== FINAL HOLD TIMING ====="

    timeDesign -postRoute -hold \
        -outDir reports/final \
        -prefix alu_hold

    puts "\n===== FINAL POWER REPORT ====="

    report_power > reports/final/power.rpt

    puts "\n===== FINAL UTILIZATION ====="

    reportDesignUtil

    puts "\n===== EXPORT LOGICAL NETLIST ====="

    saveNetlist outputs/final/alu_final.v

    puts "\n===== EXPORT PHYSICAL NETLIST ====="

    saveNetlist \
        -phys \
        -includePowerGround \
        -excludeLeafCell \
        outputs/final/alu_final_physical.v

    puts "\n===== EXPORT DEF ====="

    defOut -floorplan -netlist -routing \
        outputs/final/alu_final.def

    puts "\n===== EXPORT SPEF ====="

    rcOut -spef outputs/final/alu_final.spef \
        -rc_corner RC_INITIAL

    puts "\n===== EXPORT TIMING CONSTRAINTS ====="

    file copy -force \
        constraints/alu45.sdc \
        outputs/final/alu_final.sdc

    puts "\n===== SAVE FINAL DATABASE ====="

    saveDesign -rc checkpoints/13_final_export.enc

    puts "\n===== CHECK EXPORTED FILES ====="

    foreach f {
        alu_final.v
        alu_final_physical.v
        alu_final.def
        alu_final.spef
        alu_final.sdc
    } {

        set path outputs/final/$f

        if {[file exists $path] && [file size $path] > 0} {

            puts "FOUND: $path [file size $path] bytes"

        } else {

            error "Missing or empty file: $path"
        }
    }

    puts "\n===== FINAL DESIGN EXPORT COMPLETED ====="

} err]} {

    puts "STAGE FAILED: $err"

    puts $::errorInfo
}

exit
