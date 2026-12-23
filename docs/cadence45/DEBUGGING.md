# Physical Design Challenges and Debugging

## 1. Technology Library Compatibility

The initial timing and physical libraries required compatibility
investigation before transistor-level physical verification.

The final implementation used the GSCLIB045 v4.4 reference library.

## 2. Synthesis Configuration

The final Genus flow disabled the use of scan sequential cells
for non-DFT synthesis.

This was an implementation without scan insertion.

## 3. Placement Legality

Double-height cell types were identified and restricted during
placement and subsequent optimization.

The corrective placement stage used legal standard-cell types
and checked for incompatible instances.

## 4. Power Planning

Power rings, vertical stripes and standard-cell rails were created
using Innovus automatic power planning and special routing.

The implementation used VDD and VSS supply nets.

## 5. Clock Tree Synthesis

Clock buffers and inverters were selected from compatible library
cells.

CCOpt processed 32 constrained clock sinks. The original CTS
report shows zero clock-tree buffers and zero clock-tree inverters.

The configured targets were 50 ps skew and 150 ps maximum
transition. These are target settings, not measured final values.

## 6. Timing Closure

Post-CTS and post-route optimization were used to address setup
and hold timing requirements.

The final reported setup and hold results were positive at both
analyzed library corners.

## 7. GDSII Generation

Innovus exported the routed design and merged the standard-cell
GDS library using a compatible stream-out layer map.

The foundry/reference library data is not distributed here.

## 8. LVS Debugging

The initial PVS LVS mismatch involved supply identification,
device classification and physical-only filler handling.

Explicit power and ground definitions and NMOS/PMOS device
mapping were used.

A separate comparison CDL excluded 476 verified empty filler
instances connected only to VDD and VSS.

The original reference CDL, physical filler placement and GDSII
geometry were preserved.

The final reported LVS result was MATCH, with zero parameter
mismatches and zero blackboxed cells.

## Limitations

This document describes the educational implementation debugging
process. It is not a substitute for manufacturing-qualified
physical verification or production signoff.

IR drop, electromigration, DFT and production-qualified RC
extraction are outside the completed scope.
