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

## RTL and Implementation Provenance

The Cadence implementation uses the baseline RTL in
`rtl/alu8_pipeline.sv`, with top module `alu8_pipeline`.

The synthesis script and final Conformal reference both use
this baseline RTL rather than an experimental ALU variant.

## Timing Configuration

- Clock period: 3.0 ns.
- Clock uncertainty: 0.1 ns.
- Maximum input and output delays: 1.2 ns.
- Minimum input and output delays: 0.0 ns.
- Independent setup and hold analysis using slow and fast libraries.
- Signal-integrity-aware timing analysis with propagated clocks.
- OCV and CPPR configuration.
- One initial RC corner at 25 C.
- Post-route extraction using low extraction effort.

The SDC specifies input transition 0.1 and output load 0.01.
Their units must be interpreted using the active Liberty/tool units.

The active-low asynchronous reset is excluded from the input
data-delay group. External reset arrival and recovery/removal
coverage require separate review.

## Comparison with OpenROAD

The two flows use the same baseline RTL, but different process
technologies, libraries, timing assumptions and extraction models.

Cadence synthesized cell area, final die area and OpenROAD routed
cell area are different metrics and are not directly interchangeable.

The Cadence target frequency is 333.33 MHz. A separate maximum
frequency sweep was not established for this implementation.

## Evidence and Reproduction Status

The reported results are retained from the original local Cadence run.
The repository currently contains implementation scripts and layout
screenshots, rather than the complete raw commercial EDA reports.

The portable script copies have not been independently rerun.

[Implementation challenges and debugging](DEBUGGING.md)

## Verified Report Evidence

[Detailed numerical results from the original Cadence reports](reports/README.md)

The evidence summary includes synthesis, placement,
independent timing, parasitic annotation, power, CTS,
Conformal and PVS verification results.

It also documents the original timing-constraint and
rule-processing warnings without distributing raw proprietary
EDA report contents.
