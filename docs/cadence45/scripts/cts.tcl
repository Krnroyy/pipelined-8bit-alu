
if {[catch {

    puts "\n===== RESTORE CORRECTED PLACEMENT ====="

    setGenerateViaMode -auto true

    restoreDesign checkpoints/06_preCTS_fixed.enc.dat alu8_pipeline

    setMultiCpuUsage -localCpu 4

    puts "\n===== BEFORE CTS ====="

    puts "Instances: [llength [dbGet top.insts.name]]"

    puts "\n===== RESTORE CELL RESTRICTIONS ====="

    source scripts/double_height_cells.tcl

    foreach cell $double_cells {

        set libcells [get_lib_cells -quiet */$cell]

        if {[sizeof_collection $libcells] > 0} {
            setDontUse $cell true
        }
    }

    puts "\n===== SELECT LEGAL CLOCK CELLS ====="

    set buffers {}
    set inverters {}

    foreach cell [lsort -unique [dbGet head.libCells.name]] {

        if {[lsearch -exact $double_cells $cell] >= 0} {
            continue
        }

        if {[regexp {^(CLK)?BUFX(1|3|4|6|8|12)$} $cell]} {

            if {[sizeof_collection [get_lib_cells -quiet */$cell]] > 0} {
                lappend buffers $cell
            }
        }

        if {[regexp {^(CLK)?INVX(1|2|3|4|6|8|12)$} $cell]} {

            if {[sizeof_collection [get_lib_cells -quiet */$cell]] > 0} {
                lappend inverters $cell
            }
        }
    }

    puts "CTS buffers: $buffers"
    puts "CTS inverters: $inverters"

    if {[llength $buffers] == 0 || [llength $inverters] == 0} {
        error "Required clock cells not found"
    }

    puts "\n===== CONFIGURE CLOCK TREE ====="

    set_ccopt_property buffer_cells $buffers

    set_ccopt_property inverter_cells $inverters

    set_ccopt_property target_skew 50ps

    set_ccopt_property target_max_trans 150ps

    puts "\n===== GENERATE CLOCK TREE SPECIFICATION ====="

    create_ccopt_clock_tree_spec \
        -file scripts/alu_ccopt.spec

    source scripts/alu_ccopt.spec

    puts "\n===== CLOCK TREE SYNTHESIS ====="

    ccopt_design -cts

    puts "\n===== AFTER CTS ====="

    puts "Instances: [llength [dbGet top.insts.name]]"

    puts "\n===== CHECK CELL COMPATIBILITY ====="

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
        error "CTS introduced incompatible cells"
    }

    puts "\n===== RECONNECT POWER ====="

    globalNetConnect VDD -type pgpin -pin VDD -inst *

    globalNetConnect VSS -type pgpin -pin VSS -inst *

    puts "\n===== CLOCK TREE REPORT ====="

    report_ccopt_clock_trees \
        -file reports/CTS/clock_trees.rpt

    report_ccopt_skew_groups \
        -file reports/CTS/skew_groups.rpt

    puts "\n===== CHECK PLACEMENT ====="

    checkPlace reports/CTS/placement.rpt

    puts "\n===== POST CTS SETUP TIMING ====="

    timeDesign -postCTS \
        -outDir reports/CTS \
        -prefix alu_setup

    puts "\n===== POST CTS HOLD TIMING ====="

    timeDesign -postCTS -hold \
        -outDir reports/CTS \
        -prefix alu_hold

    puts "\n===== POWER CONNECTIVITY ====="

    verifyConnectivity -type special -net VDD

    verifyConnectivity -type special -net VSS

    puts "\n===== SAVE CTS CHECKPOINT ====="

    saveDesign checkpoints/07_CTS.enc

    puts "\n===== CTS COMPLETED ====="

} err]} {

    puts "CTS FAILED: $err"

    puts $::errorInfo
}

exit
