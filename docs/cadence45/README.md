# Cadence 45 nm Physical Design

## Design Overview

- Design: 8-bit pipelined ALU
- Top module: alu8_pipeline
- Technology: GPDK045 / GSCLIB045 v4.4
- Target clock period: 3 ns
- Target frequency: 333.33 MHz
- Implementation: Standard-cell ASIC without scan insertion

## EDA Tools

| Tool | Purpose |
|---|---|
| Cadence Genus | Logic synthesis |
| Cadence Innovus | Physical design and optimization |
| Cadence Tempus | Static timing and signal integrity analysis |
| Cadence Conformal | Logical equivalence checking |
| Cadence PVS | DRC and LVS |

## Implementation Flow

1. RTL synthesis
2. Design import
3. Floorplanning
4. IO pin placement
5. Power planning
6. Standard-cell placement
7. Clock tree synthesis
8. Post-CTS optimization
9. Detailed routing
10. RC extraction
11. Post-route timing verification
12. Filler insertion
13. GDSII generation
14. DRC and LVS verification

## Implementation Results

| Parameter | Result |
|---|---:|
| Technology node | 45 nm |
| Target frequency | 333.33 MHz |
| Die width | 55.80 um |
| Die height | 56.24 um |
| Die area | 3138.192 um2 |
| Synthesized cell area | 579.690 um2 |
| Synthesized instances | 263 |
| Final non-filler instances | 313 |
| Filler instances | 476 |
| Total physical instances | 789 |
| Two-input NAND instances | 51 |
| Estimated synthesis power | 106.156 uW |
| Estimated post-route power | 117.730 uW |

## Post-Route Timing

| Corner | Setup Slack | Hold Slack |
|---|---:|---:|
| Slow | +0.946 ns | +0.276 ns |
| Fast | +1.461 ns | +0.022 ns |

All reported setup and hold checks passed at the
target clock period.

## Physical Verification

- DRC: 0 reported violations
- LVS: MATCH
- Logical equivalence: 44/44 points equivalent
- LVS parameter mismatches reported: 0
- LVS blackboxed cells: 0

## LVS Debugging

The initial LVS mismatch involved device classification,
supply identification and physical-only filler instances.

The successful comparison used explicit VDD/VSS supply
definitions and NMOS/PMOS device-type mapping rules.

A separate comparison CDL excluded 476 verified empty
filler instances connected to VDD and VSS.

The original reference CDL, GDSII geometry and physical
filler placement were preserved.

## Limitations

Power is estimated using default switching activity.

The implementation uses an educational technology kit.
Production-qualified parasitic extraction, IR-drop analysis,
electromigration verification and DFT were not completed.

This project is an educational RTL-to-GDSII implementation,
not a manufacturing-qualified tapeout.

## Licensing

Proprietary PDK data, standard-cell geometry and internal
EDA databases are not included in this documentation.

## Implementation Screenshots

[View physical design screenshots](SCREENSHOTS.md)

[View implementation script reference](RUN.md)
