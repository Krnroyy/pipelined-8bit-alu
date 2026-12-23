if {[catch {source scripts/synthesis.tcl} err]} {
    puts "SYNTHESIS FAILED: $err"
    puts $::errorInfo
    exit
}
