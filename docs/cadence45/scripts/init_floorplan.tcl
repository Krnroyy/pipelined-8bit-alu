
if {[catch {

    set PROJECT [pwd]

    set LIB44 $::env(LIB44)

    source scripts/site.tcl

    set init_top_cell alu8_pipeline

    set init_verilog [list $PROJECT/outputs/alu_synth.v]

    set init_lef_file [list \
        $LIB44/lef/gsclib045_tech.lef \
        $LIB44/lef/gsclib045_macro.lef]

    set init_mmmc_file $PROJECT/scripts/mmmc.tcl

    set init_pwr_net VDD

    set init_gnd_net VSS

    setMultiCpuUsage -localCpu 4

    puts "\n===== INITIALIZE DESIGN ====="

    init_design

    setDesignMode -process 45

    puts "\n===== IMPORTED DESIGN ====="

    puts "Instances: [llength [dbGet top.insts.name]]"

    puts "Ports: [llength [dbGet top.terms.name]]"

    puts "Placement site: $core_site"

    puts "Available sites: [dbGet head.sites.name]"

    puts "Technology layers: [dbGet head.layers.name]"

    report_analysis_views

    saveDesign checkpoints/01_import.enc

    puts "\n===== CREATE FLOORPLAN ====="

    floorPlan -site $core_site \
        -d 55.8 56.2 5 5 5 5

    puts "\n===== FLOORPLAN INFORMATION ====="

    puts "Die box: [dbGet top.fPlan.box]"

    puts "Core box: [dbGet top.fPlan.coreBox]"

    puts "Placement rows: [llength [dbGet top.fPlan.rows]]"

    puts "\n===== CHECK DESIGN ====="

    checkDesign -all

    puts "\n===== SAVE FLOORPLAN ====="

    saveDesign checkpoints/02_floorplan.enc

    puts "\n===== V4.4 FLOORPLAN COMPLETED ====="

} err]} {

    puts "\n===== STAGE FAILED ====="

    puts "Error: $err"

    puts $::errorInfo
}

exit
