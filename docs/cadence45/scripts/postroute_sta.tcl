
if {[catch {

    puts "\n===== RESTORE ROUTED DESIGN ====="

    setGenerateViaMode -auto true

    restoreDesign checkpoints/10_routed_RC.enc.dat alu8_pipeline

    setMultiCpuUsage -localCpu 4

    puts "\n===== CONFIGURE OCV AND CPPR ====="

    setAnalysisMode \
        -analysisType onChipVariation \
        -cppr both

    puts "\n===== CONFIGURE RC EXTRACTION ====="

    setExtractRCMode \
        -engine postRoute \
        -effortLevel low

    extractRC

    puts "\n===== ENABLE SIGNAL INTEGRITY ====="

    setDelayCalMode -SIAware true

    puts "\n===== POST ROUTE SETUP ANALYSIS ====="

    timeDesign -postRoute \
        -outDir reports/postRoute_STA \
        -prefix alu_setup

    puts "\n===== POST ROUTE HOLD ANALYSIS ====="

    timeDesign -postRoute -hold \
        -outDir reports/postRoute_STA \
        -prefix alu_hold

    puts "\n===== VERIFY TIMING REPORTS ====="

    if {[llength [glob -nocomplain reports/postRoute_STA/alu_setup*.summary*]] == 0} {
        error "Setup timing summary missing"
    }

    if {[llength [glob -nocomplain reports/postRoute_STA/alu_hold*.summary*]] == 0} {
        error "Hold timing summary missing"
    }

    puts "\n===== POWER REPORT ====="

    report_power > reports/postRoute_STA/power.rpt

    puts "\n===== SAVE CHECKPOINT ====="

    saveDesign -rc checkpoints/11_postRoute_STA.enc

    puts "\n===== POST ROUTE STA COMPLETED ====="

} err]} {

    puts "STAGE FAILED: $err"

    puts $::errorInfo
}

exit
