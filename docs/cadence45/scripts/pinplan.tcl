
if {[catch {

    puts "\n===== RESTORE FLOORPLAN ====="

    setGenerateViaMode -auto true

    restoreDesign \
        checkpoints/02_floorplan.enc.dat alu8_pipeline

    setMultiCpuUsage -localCpu 4

    set left_pins {}

    foreach bus {in_a in_b} {
        for {set i 0} {$i < 8} {incr i} {
            lappend left_pins [format {%s[%d]} $bus $i]
        }
    }

    set right_pins {}

    for {set i 0} {$i < 8} {incr i} {
        lappend right_pins [format {out_result[%d]} $i]
    }

    lappend right_pins \
        out_valid out_zero out_carry out_overflow

    set top_pins {clk rst_n}

    set bottom_pins {in_valid}

    for {set i 0} {$i < 3} {incr i} {
        lappend bottom_pins [format {in_op[%d]} $i]
    }

    set all_pins [concat \
        $left_pins $right_pins \
        $top_pins $bottom_pins]

    set actual_pins [dbGet top.terms.name]

    foreach pin $all_pins {
        if {[lsearch -exact $actual_pins $pin] < 0} {
            error "Missing port: $pin"
        }
    }

    puts "Verified pin count: [llength $all_pins]"

    puts "\n===== PLACE INPUT PINS ====="

    editPin -pin $left_pins \
        -side LEFT -layer Metal3 \
        -spreadType SIDE -snap TRACK -fixedPin

    puts "\n===== PLACE OUTPUT PINS ====="

    editPin -pin $right_pins \
        -side RIGHT -layer Metal3 \
        -spreadType SIDE -snap TRACK -fixedPin

    puts "\n===== PLACE CLOCK AND RESET ====="

    editPin -pin $top_pins \
        -side TOP -layer Metal4 \
        -spreadType SIDE -snap TRACK -fixedPin

    puts "\n===== PLACE CONTROL PINS ====="

    editPin -pin $bottom_pins \
        -side BOTTOM -layer Metal4 \
        -spreadType SIDE -snap TRACK -fixedPin

    puts "\n===== GLOBAL POWER CONNECTION ====="

    globalNetConnect VDD -type pgpin -pin VDD -inst *

    globalNetConnect VSS -type pgpin -pin VSS -inst *

    puts "\n===== DESIGN CHECK ====="

    checkDesign -all

    puts "\n===== SAVE PIN PLAN ====="

    saveDesign checkpoints/03_pinplan.enc

    puts "\n===== V4.4 PIN PLAN COMPLETED ====="

} err]} {

    puts "\n===== PIN PLAN FAILED ====="

    puts $err

    puts $::errorInfo
}

exit
