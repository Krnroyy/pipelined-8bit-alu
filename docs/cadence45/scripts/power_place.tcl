
if {[catch {

    puts "\n===== RESTORE PIN PLAN ====="

    setGenerateViaMode -auto true

    restoreDesign \
        checkpoints/03_pinplan.enc.dat alu8_pipeline

    setMultiCpuUsage -localCpu 4

    puts "\n===== GLOBAL POWER CONNECTION ====="

    globalNetConnect VDD -type pgpin -pin VDD -inst *

    globalNetConnect VSS -type pgpin -pin VSS -inst *

    puts "\n===== GENERATE POWER RINGS ====="

    addRing \
        -nets {VDD VSS} \
        -type core_rings \
        -follow core \
        -layer {top Metal5 bottom Metal5 left Metal6 right Metal6} \
        -width 0.8 \
        -spacing 0.4 \
        -offset 0.5

    puts "\n===== GENERATE POWER STRIPES ====="

    addStripe \
        -nets {VDD VSS} \
        -layer Metal6 \
        -direction vertical \
        -width 0.6 \
        -spacing 0.4 \
        -set_to_set_distance 15 \
        -start_from left \
        -start_offset 5

    puts "\n===== CONNECT STANDARD CELL RAILS ====="

    sroute \
        -connect corePin \
        -nets {VDD VSS} \
        -corePinLayer Metal1 \
        -corePinTarget {ring stripe} \
        -allowJogging 1 \
        -allowLayerChange 1 \
        -layerChangeRange {Metal1 Metal6} \
        -crossoverViaLayerRange {Metal1 Metal6} \
        -targetViaLayerRange {Metal1 Metal6}

    puts "\n===== POWER NETWORK DRC ====="

    verify_drc \
        -check_only special \
        -ignore_trial_route \
        -report reports/powerplan/special_drc.rpt

    set fp [open reports/powerplan/special_drc.rpt r]

    set drc_report [read $fp]

    close $fp

    if {![regexp -nocase {No DRC violations were found} $drc_report]} {
        error "Power routing DRC requires review before placement."
    }

    puts "\n===== SAVE POWER PLAN ====="

    saveDesign checkpoints/04_powerplan.enc

    puts "\n===== POWER PLANNING COMPLETED ====="

    puts "\n===== CONFIGURE PLACEMENT ====="

    setPlaceMode -place_global_place_io_pins false

    setPlaceMode -place_global_ignore_scan true

    setPlaceMode -place_global_cong_effort high

    puts "\n===== AUTOMATIC STANDARD CELL PLACEMENT ====="

    placeDesign

    puts "\n===== TIE HIGH AND TIE LOW CELLS ====="

    setTieHiLoMode \
        -cell {TIEHI TIELO} \
        -maxFanout 8 \
        -maxDistance 20

    addTieHiLo

    puts "\n===== PRE-CTS TIMING OPTIMIZATION ====="

    optDesign -preCTS

    puts "\n===== RECONNECT POWER AND GROUND ====="

    globalNetConnect VDD -type pgpin -pin VDD -inst *

    globalNetConnect VSS -type pgpin -pin VSS -inst *

    puts "\n===== PLACEMENT VERIFICATION ====="

    checkPlace reports/preCTS/placement.rpt

    reportDesignUtil

    puts "\n===== PRE-CTS TIMING REPORT ====="

    timeDesign \
        -preCTS \
        -outDir reports/preCTS \
        -prefix alu_setup

    puts "\n===== VERIFY POWER CONNECTIVITY ====="

    verifyConnectivity -type special -net VDD

    verifyConnectivity -type special -net VSS

    puts "\n===== POST-PLACEMENT POWER DRC ====="

    verify_drc \
        -check_only special \
        -ignore_trial_route \
        -report reports/preCTS/special_drc.rpt

    puts "\n===== PLACEMENT SUMMARY ====="

    puts "Total instances: [llength [dbGet top.insts.name]]"

    puts "\n===== SAVE PLACED DESIGN ====="

    saveDesign checkpoints/05_preCTS.enc

    puts "\n===== POWER AND PLACEMENT STAGE COMPLETED ====="

} err]} {

    puts "\n===== STAGE STOPPED ====="

    puts "ERROR: $err"

    puts $::errorInfo

}

exit
