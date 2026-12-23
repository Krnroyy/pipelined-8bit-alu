
if {[catch {

    puts "\n===== RESTORE FINAL IMPLEMENTATION ====="

    setGenerateViaMode -auto true

    restoreDesign checkpoints/13_final_export.enc.dat alu8_pipeline

    setMultiCpuUsage -localCpu 4

    set gds_library $::env(LIB44)/gds/gsclib045.gds

    puts "\n===== STREAM OUT GDSII ====="

    streamOut outputs/final/alu8_pipeline.gds \
        -mapFile scripts/innovus_gds.map \
        -libName ALU45 \
        -structureName alu8_pipeline \
        -merge [list $gds_library] \
        -units 2000 \
        -mode ALL

    if {![file exists outputs/final/alu8_pipeline.gds]} {

        error "GDS output not generated"
    }

    puts "GDS file size: [file size outputs/final/alu8_pipeline.gds] bytes"

    puts "\n===== GDS STREAM OUT COMPLETED ====="

} err]} {

    puts "STREAM OUT FAILED: $err"

    puts $::errorInfo
}

exit
