# Cadence Implementation Reference

## Requirements

- Cadence Genus
- Cadence Innovus
- Cadence Tempus
- Cadence Conformal
- Cadence PVS
- Authorized access to GPDK045 and GSCLIB045 v4.4
- Python and Bash

## Library Configuration

Set LIB44 to the directory containing the compatible
GSCLIB045 timing, LEF, GDS and CDL library files.

The technology library is not distributed with this project.

## Script Organization

The implementation scripts are preserved as a reference
for the successfully completed original implementation.

They use paths relative to the implementation working
directory, which was directly below the repository root.

## Implementation Sequence

| Stage | Script |
|---|---|
| Synthesis | synthesis.tcl |
| Synthesis launcher | run_synthesis.tcl |
| MMMC setup | mmmc.tcl |
| Design import and floorplan | init_floorplan.tcl |
| Pin placement | pinplan.tcl |
| Power planning and placement | power_place.tcl |
| Placement correction | fix_placement.tcl |
| Clock tree synthesis | cts.tcl |
| Post-CTS optimization | postCTS_opt.tcl |
| Routing | routing.tcl |
| Post-route timing | postroute_sta.tcl |
| Final design export | finalize_design.tcl |
| Independent STA | final_tempus.tcl |
| Formal equivalence | final_lec.do.in |
| GDS stream-out | streamout.tcl |
| GDS consistency checking | check_gds.py |
| Reference CDL preparation | create_lvs_cdl.py |
| LVS source preparation | prepare_lvs_source.py |
| LVS device mapping | lvs_device_mapping.rul |

## Reproduction Notes

- Generate the required local working directories.
- Supply the correct LEF, Liberty and PDK files.
- Generate the required CCOpt configuration.
- Provide a compatible GDS stream-out layer map.
- Replace __LIB44__ in the Conformal templates.
- Run each stage in the appropriate Cadence application.
- Use fresh Innovus sessions when restoring checkpoints.
- Review timing and physical verification results
  after each relevant stage.

The portable script copies have not been independently
validated as a complete unattended flow.

The original implementation was completed using
the college Cadence installation and locally available PDK.

## Verification Limitations

Power estimates use default switching activity.

Production-qualified RC extraction, DFT, IR drop and
electromigration verification are outside the scope of
this implementation.
