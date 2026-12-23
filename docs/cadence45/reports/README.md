# Verified Cadence Implementation Results

This document summarizes numerical evidence from 26 original
reports generated for the final GSCLIB045 v4.4 non-scan
implementation of alu8_pipeline.

The raw commercial tool reports are retained privately.
Internal hostnames, library paths, rule-deck details and
proprietary report contents are not distributed here.

## Tool Versions

| Tool | Version |
|---|---|
| Genus | 20.11-s111_1 |
| Innovus | 20.14-s095_1 |
| Tempus | 20.20-p001_1 |
| Conformal | 20.20-s200 |
| PVS | 20.11-s024 |

## Synthesis Results

Source: Genus area, power and timing summary reports.

| Metric | Result |
|---|---:|
| Cell count | 263 |
| Cell area | 579.690 um2 |
| Estimated power | 106.156 uW |
| Setup WNS | +1.4856 ns |
| TNS | 0 ns |
| Failing endpoints | 0 |
| Max transition violations | 0 |
| Max capacitance violations | 0 |
| Max fanout violations | 0 |

Synthesis operating conditions: 1.08 V, 125 C.

## Final Placement and Routing

Source: Innovus final placement and verification reports.

| Metric | Result |
|---|---:|
| Placed instances | 789 |
| Fixed instances | 476 |
| Unplaced instances | 0 |
| Placement violations | 0 |
| Routing DRC violations | 0 |
| Geometry violations | 0 |
| Setup glitch violations | 0 |

## Innovus Post-Route Timing

| Metric | Setup | Hold |
|---|---:|---:|
| Worst slack (ns) | +0.946 | +0.023 |
| TNS (ns) | 0.000 | 0.000 |
| Violating paths | 0 | 0 |
| Reported paths | 76 | 76 |

## Independent Tempus Timing

| Library corner | Setup slack | Hold slack |
|---|---:|---:|
| Slow | +0.946 ns | +0.276 ns |
| Fast | +1.461 ns | +0.022 ns |

The worst reported slow setup path was from in_valid
to a_s1_reg[3]/D.

Required time: 2.833 ns.
Arrival time: 1.887 ns.
Setup slack: +0.946 ns.

The worst reported fast hold path was from
valid_s1_reg/Q to out_overflow_reg/D.

Required time: 0.099 ns.
Arrival time: 0.121 ns.
Hold slack: +0.022 ns.

### Timing Constraint Limitations

Both Tempus check_timing reports contain:

- 22 no-drive-assertion warnings.
- One missing input delay assertion for rst_n.

External input driving-cell assumptions and reset arrival,
recovery and removal coverage require further review.

Positive reported timing slack does not establish complete
production timing constraint coverage.

## Parasitic Annotation

Both slow and fast Tempus runs reported:

| Metric | Result |
|---|---:|
| Total real nets | 348 |
| Annotated real nets | 348 |
| Annotation percentage | 100% |
| Unannotated nets | 0 |
| Resistance elements | 5489 |
| Capacitance elements | 5616 |
| Coupling capacitance elements | 3584 |

Complete annotation does not establish production-qualified
parasitic extraction accuracy.

## Clock Tree Synthesis

Source: Innovus CCOpt clock-tree and skew-group reports.

| Metric | Result |
|---|---:|
| Clock sources | 1 |
| Constrained sinks | 32 |
| Unconstrained sinks | 0 |
| Clock-tree buffers | 0 |
| Clock-tree inverters | 0 |
| Leaf wire length | 158.660 um |
| Clock slew violations | 0 |
| Clock maximum capacitance violations | 0 |
| Clock fanout violations | 0 |

CCOpt completed with no inserted clock-tree buffers or inverters
in the reported CTS configuration. The 50 ps skew and 150 ps
transition settings were optimization targets, not measured
final values.

## Final Power Estimate

Source: Innovus post-route power report.

| Metric | Result |
|---|---:|
| Supply voltage | 1.08 V |
| Target frequency | 333.33 MHz |
| Primary input activity | 0.2 |
| Sequential element activity | 0.2 |
| Internal power | 79.55895 uW |
| Switching power | 38.14381 uW |
| Leakage power | 0.02728 uW |
| Total reported power | 117.73003 uW |

No user-supplied activity file was used.

## Conformal Logical Equivalence

| Metric | Result |
|---|---:|
| Equivalent primary outputs | 12 |
| Equivalent DFF points | 32 |
| Total equivalent points | 44 |
| Unmapped points | 0 |

The library-reading stage reported an undriven or absent-output
cell warning with ten occurrences. The final reported design
comparison nevertheless returned 44 equivalent points
and no unmapped points.

## PVS Design Rule Checking

| Metric | Result |
|---|---:|
| Executed DRC rule checks | 572 |
| Reported DRC results | 0 |

Eight rule-processing warning messages were present.

The run reported zero DRC violations, not zero warning messages.

## PVS Layout Versus Schematic

| Metric | Layout | Schematic |
|---|---:|---:|
| Top-level pins | 36 | 36 |
| Original device count | 3560 | 3526 |
| Filtered device count | 3560 | 3526 |
| Reduced device count | 1539 | 1539 |
| Reduced nets | 893 | 893 |

Final comparison result: MATCH.

- Parameter mismatches: 0.
- Mismatched instance subtypes: 0.
- Blackboxed cells: 0.
- The verified empty filler-instance handling and explicit
  supply/device mappings are described in DEBUGGING.md.

The extraction report lists zero ERC rule checks.
Comprehensive ERC verification is not claimed.

## Scope

These are numerical results from an educational ASIC
implementation, not fabricated silicon measurements or
production-qualified signoff.

The complete original reports have been retained privately.
This document is a derived result summary, not an original
commercial EDA report.
