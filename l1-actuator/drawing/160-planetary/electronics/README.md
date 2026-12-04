# Circular rear controller

All 156 motor-drive and brake components fit on one **Ø138 mm, six-layer PCB**, concentric with the **Ø142 mm cold plate**. The populated integration model includes both sets of power switches, shunts, three bulk capacitors, five M4 bus and phase terminals, signal headers and all six underside gate resistors plus the C6 driver bypass. The Nucleo real-time controller remains external. [Component-face plan](placement-review.svg) · [Native 3D assembly](round_controller.assembly) · [STEP AP242](round_controller.step) · [Placement table](placement.tsv)

The native courtyard check puts the nearest footprint courtyard 3.84 mm inside the circular edge. Reserving an 18 × 18 mm access square around each M4 terminal leaves a minimum 1.79 mm to the edge. There are 149 front-side and seven rear-side component placements. [Placement measurements](fit-report.txt)

**Prototype routing is complete.** The circular schematic connects 501 assigned lands on 101 named nets. The native board has 1,334 tracks, 369 plated vias and eight copper pours. RunMat passed its compilation, electrical rule, schematic-to-board and physical design checks with zero errors, zero warnings and zero open connections. The round-specific procurement BOM includes the TLV3011BIDBVR comparator at BR_U2 and the 13.3 kΩ 1% threshold resistor at BR_R26. [Native layout](controller.circuit.layout) · [Native checks](routing-drc.json) · [Schematic](controller.circuit) · [Procurement BOM](bom.tsv) · [Gerber and drill review set](review-exports)

## Installed geometry

| Interface | Local geometry in mm |
|---|---|
| Origin and envelope | Origin at the centre of the plate's rear-mounting face. The local component face points +Z. The assembly spans X/Y ±71.0 and Z0 to 55.8. In the complete joint the module is rotated 180° about Y, with local Z0 at world Z−40. |
| Laminate and plate | Round 138 mm solid-disc laminate, board underside Z12.0 and top Z13.8. The 142 × 5 mm plate starts at Z0. Six 7 mm tall supports meet the underside. Plate thickness, clamp force and flatness are engineering assumptions. |
| Mounting openings | Six Ø3.2 holes on a Ø126 bolt circle, starting on +X and repeated every 60°. Their copper keepouts have radius 4.35. Six additional Ø5.4 cutouts pass isolated clamp-support hardware through the board. The nominal Ø4.6 posts have 0.4 radial assembly clearance to those cutouts, and the copper keepouts have radius 3.45. |
| Housing | A Ø148 rear enclosure bore gives 3 mm nominal radial clearance to the plate and 5 mm to the PCB. With the proposed cap inner face at world Z−104, the tallest capacitor has 8.2 mm nominal axial clearance. Check insulation, solder height, fastener projections, harness/optical bend allowances and launch retention on the installed stack. |
| DC and phases | J1 positive at (−49,15) and J2 return at (−48,−7). J3 U at (−37,40), J4 V at (0,51), J5 W at (37,40). M4 terminal upper surfaces are at Z24.3. Each terminal reserves a local 18 × 18 top-access square. Select and check actual lug crimp barrels, cable direction, tools and supports. |
| Brake coil | BR_J2 pin 1 at (2,−19), pin 2 at (5.96,−19). Mating shroud top Z22.3. The two travel-witness contacts use BR_J7 and the brake supervisor harness uses BR_J6. |
| Sensors and controller | J8 encoder header centred at (44,−18), J9 motor temperature at (43,−22). J7 signal/control header centred at (32,−3). Header contact tips Z21.8. |

The mechanical laminate uses a true circle. The ECAD outline uses 240 equal chords at radius 69 mm, with a maximum inward deviation of 0.00592 mm. Mounting and thermal cutouts use 64 chords. Specify the finished diameters and fabrication tolerances on release.

## Half-bridge placement and heat paths

U1's centre is at (0,13). U-phase Q1/Q2 are at (−24,20)/(−12,20), V-phase Q3/Q4 at (12,20)/(24,20) and W-phase Q5/Q6 at (−6,−1)/(6,−1). Each gate resistor sits 4.5 mm in −Y from its transistor's gate land. Each gate-source pull-down is on the underside close to its transistor. The farthest MOSFET gate land lies 27.45 mm in a straight line from the driver centre. Actual inductance will depend on paired gate/return routing, vias and shared source inductance. [Dimensional check](fit-report.txt)

The tabs for each pair contact a separate heat-spreader rail via separate insulating pads. Two Ø4.6 metal posts per rail pass through board clearances and conduct heat to the cold plate. Motor-shunt shoes below RS1–RS3, the U1 shoe and the brake-shunt shoe provide five insulated contact sites. Size the contact loads, through-board heat paths, spreading resistance and dielectric withstand for this board. The preceding rectangular board's thermal result does not establish a temperature for the circular board. The thermal, electrical and mechanical fixtures require separate isolation and calorimetric testing. RunMat checked 299 solid occurrences and found zero overlapping pairs. [Mechanical interference check](mechanical-check.json)

## Copper and prototype verification

The six-layer stack uses 70 µm copper on F.Cu and B.Cu, and 35 µm on each of the four inner layers. In1.Cu carries the motor return. In2.Cu distributes the motor DC bus. In3.Cu carries broad phase conductors and local signal routes. In4.Cu has a separate brake-return pour in the southern part of the board. The two returns meet at the off-board harness star. All eight plated lands under each M4 terminal carry the same potential.

Each low-side shunt has a separate 0 Ω sense pickup on either end. Their F.Cu traces meet the inside edges of the shunt lands. The positive and negative Kelvin nets reach the gate-driver current-sense pins separately. The six insulated FET tabs conduct to the cold plate through their three paired clamps. The twelve gate-driver exposed-pad vias are Ø0.55/0.25 mm. The power-return end of each shunt has eight Ø0.68/0.35 mm vias. Review fill, plating, stencil and heat transfer with the fabricator and assembler.

The 100 nF VM bypass C6 sits on the back at (7.5, 11.5), 180°. The VM-to-capacitor route is approximately 7.45 mm. Its local ground land reaches a Ø0.55/0.25 mm plated via at (8.675, 11.400), 0.364 mm from pad centre. The nearest edge of its 0805 body clears the nominal U1 contact shoe by 2.5 mm. C14 positive connects its six-via bank to the main bus sheet through a 4.82 mm × 1.20 mm In3.Cu trace and one Ø0.70/0.30 mm plated via. Measure bus and local VM impulse voltage at the respective capacitor lands during switching.

The W-phase switching node passes beneath the U2 comparator area. Its two parallel phase conductors occupy B.Cu and In3.Cu. In1.Cu provides a motor-return reference. Parasitic coupling into the high-impedance threshold nets depends on overlap, plane voids and the assembled slew rate. Capture both threshold pins, the shunt signals and nFAULT during maximum slew and gate-drive fault injection. [Power-route analysis](../analysis/round-power) · [Fabrication and return-path measurements](../analysis/round-fabrication/measurements.md)

The capacitor bank serves three local ceramic loops. The calculated bank ripple is 3.206 A RMS in the rated 1 rpm case and 5.525 A RMS at the 12 A RMS board stress point. At 40% of bank current, one can sees 2.21 A RMS at the stress point against a 2.20 A catalog rating. Equivalent series impedance and ripple sharing require measurement across temperature, including an ESR/ESL sweep for the parallel combination. Acceptance at the stress point depends on capacitor and shunt temperatures, phase margin and drive switching waveforms.

The first article needs a current-limited bus, the external controller and independent safety fixture. Instrument gate-source voltages at the transistor leads, phase overshoot, shunt settling, brake-trip delay, driver and capacitor temperatures, and DC bus ripple. Hold-torque and motion testing establish actuator capability. Environmental testing establishes margin for vacuum, radiation and launch loads.

Manufacturing inputs and assembler process conditions are recorded with the round-specific fabrication audit. [Round assembly process](../analysis/round-fabrication/assembly-process.md)

The generic SMD body heights, vertical header pin lengths and detailed heatsink fittings are integration envelopes. The modeled capacitor uses a nominal Ø16 × 40 can with 2 mm mounting allowance. The ECAD reserve extends to Ø17.1. Detailed ECAD land symbols and native pad assignments remain authoritative for electrical design.

## Reproduce

From this directory, the placement solver writes a separate placement-only layout. The routing rebuild combines that verified native placement and fixed round-specific copper. The checked-in copper is editable RunMat design source.

```sh
runmat --offline place_round.m
runmat --offline rebuild_routed.m
runmat --offline check controller.circuit.layout --json > routing-drc.json
runmat --offline build_round.m
runmat --offline review_fit.m > fit-report.txt
runmat --offline check round_controller.assembly --interference --root ../../.. --json > mechanical-check.json
runmat --offline design export round_controller.assembly --format step --root ../../.. --out .
```
