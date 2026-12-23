
if {[catch {

    puts "\n===== RESTORE POWER PLAN ====="

    setGenerateViaMode -auto true

    restoreDesign checkpoints/04_powerplan.enc.dat alu8_pipeline

    setMultiCpuUsage -localCpu 4

    puts "\n===== IDENTIFY DOUBLE HEIGHT CELLS ====="

    source scripts/double_height_cells.tcl

    puts "Double-height library types: [llength $double_cells]"

    puts "\n===== CHECK ORIGINAL NETLIST ====="

    set bad 0

    foreach inst [dbGet top.insts] {

        set cell [dbGet $inst.cell.name]

        if {[lsearch -exact $double_cells $cell] >= 0} {

            puts "Existing incompatible instance: [dbGet $inst.name] $cell"

            incr bad
        }
    }

    if {$bad > 0} {
        error "Original netlist contains incompatible cells"
    }

    puts "\n===== RESTRICT OPTIMIZATION CELLS ====="

    foreach cell $double_cells {

        set libcells [get_lib_cells -quiet */$cell]

        if {[sizeof_collection $libcells] > 0} {

            setDontUse $cell true

            puts "Restricted: $cell"
        }
    }

    reportDontUse

    puts "\n===== STANDARD CELL PLACEMENT ====="

    setPlaceMode -place_global_place_io_pins false
    setPlaceMode -place_global_ignore_scan true
    setPlaceMode -place_global_cong_effort high

    placeDesign

    puts "\n===== TIE CELL INSERTION ====="

    setTieHiLoMode -cell {TIEHI TIELO} \
        -maxFanout 8 -maxDistance 20

    addTieHiLo

    puts "\n===== PRE CTS OPTIMIZATION ====="

    optDesign -preCTS

    puts "\n===== RECONNECT POWER ====="

    globalNetConnect VDD -type pgpin -pin VDD -inst *
    globalNetConnect VSS -type pgpin -pin VSS -inst *

    puts "\n===== CHECK DOUBLE HEIGHT INSTANCES ====="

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
        error "Double-height placement problem remains"
    }

    puts "\n===== CHECK PLACEMENT ====="

    checkPlace reports/preCTS_fixed/placement.rpt

    reportDesignUtil

    puts "\n===== VERIFY TIMING ====="

    timeDesign -preCTS \
        -outDir reports/preCTS_fixed \
        -prefix alu_setup

    puts "\n===== VERIFY POWER CONNECTIVITY ====="

    verifyConnectivity -type special -net VDD

    verifyConnectivity -type special -net VSS

    puts "\n===== VERIFY POWER DRC ====="

    verify_drc -check_only special \
        -ignore_trial_route \
        -report reports/preCTS_fixed/special_drc.rpt

    puts "\n===== SAVE NEW CHECKPOINT ====="

    saveDesign checkpoints/06_preCTS_fixed.enc

    puts "\n===== PLACEMENT RECOVERY COMPLETED ====="

} err]} {

    puts "STAGE STOPPED: $err"

    puts $::errorInfo
}

exit
