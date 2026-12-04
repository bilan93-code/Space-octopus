# 160:1 planetary actuator · circular rear controller

The proposed motor-drive revision uses six local isolated gate drivers and a new circular power carrier behind the motor. Its report records the current switching, sensing, timing and thermal results, and which artwork can be used for a ground prototype. [Revised PCB design and decision](analysis/gate-resolution/README.md)

The Kollmorgen **TBM2G-11526C** drives a **three-stage fixed-ring planetary gearbox**. The round controller sits on the same axis behind the motor, spring brake and shaft encoder. Its component side faces the removable rear cover. The bearing brackets and common foundation shown are engineering fixture geometry.

The circular PCB review covers artwork, switching and brake protection, heat flow, board strain, prototype assembly data and hardware test gates. [Current controller review](PCB-REVIEW.md)

## View the model

- [Current full actuator with revised rear board and restraints, 3D model](export/actuator_with_rear_pcb.glb) · [Current populated PCB view](export/rear_pcb_candidate.png) · [Current rear PCB STEP](export/rear_pcb_candidate.step)
- [Color overview](export/actuator_planetary_overview.pdf) · [Two-sheet technical drawing](actuator_planetary_views.pdf)
- [Installed service 3D model](export/actuator_planetary_view.glb) · [Exploded 3D model](export/actuator_planetary_exploded_view.glb) · [Closed assembly STEP AP242](export/actuator_planetary_closed.step)
- [Assembled service render](export/actuator_planetary.png) · [Rear controller view](export/actuator_planetary_rear_pcb.png) · [Output stage gear mesh](export/planetary_stage3.png)

## Axial stack

Z is the shaft axis and positive Z points toward the joint output. Z = 0 is the brake rear datum. Stations and diameters below are nominal millimetres.

| Group | Position and intent |
|---|---|
| Circular rear electronics bay | Ø156 housing with an Ø148 bore. Cover extends from Z −108 to −104. The controller's cold-plate reference is at Z −40, with the tall components facing aft. PCB disk Ø138 and circular cold plate Ø142 share the shaft centerline. The forward flange conducts heat from the plate into the annular housing. |
| Encoder chamber | Z −36 to −10 envelope. The AS5047P sensor head and magnet keep their own mount and sensing gap. The PCB disk is aft of both so the shaft ends ahead of the PCB. |
| Spring-applied brake | The established Ø142 B0 housing and the unpowered brake model span Z 0 to 64.38 for the main body. Bolts and the two travel witnesses project beyond these planes. [Brake design and interfaces](../../brake-mechanical/cad/interfaces.md) |
| Motor | Z 83 to 127.39 nominal maximum catalog motor envelope. The stepped shaft and carrier continue through the motor to the planetary input. [Motor geometry](../160/motor/motor.md) |
| Planetary reducer | Z 150 to 263, outer ring Ø150. Nominal Ø14 input interface. All three annular ring gears react to the stationary housing. The sun takes the input and the carrier supplies output at each stage. |
| Output | Bearing registration around the nominal Ø80 final carrier, followed by a Ø32 pilot concept and Ø62 output bolt circle. Bearing fits, retention and available output load require detailed design. |

The rear board has its own RunMat schematic, circular artwork, physical interface model and bench-prototype BOM. See the current review for routing status, copper inspection, the custom brake protection parts, capacitor retention, switching losses and measured hardware requirements. [Electronics](electronics/README.md) · [Prototype decision](PCB-REVIEW.md)

## 160:1 kinematics

The simple planetary reduction for each fixed ring is \(1+N_r/N_s\). Each stage has three uniformly spaced planets. The table gives the tooth counts and nominal speeds when the joint output is 1 rpm.

| Stage | Sun / each planet / ring | Ratio | Input → output speed |
|---|---:|---:|---:|
| 1 | 24 / 36 / 96 | 5:1 | 160 → 32 rpm |
| 2 | 24 / 36 / 96 | 5:1 | 32 → 6.4 rpm |
| 3 | 30 / 66 / 162 | 6.4:1 | 6.4 → 1 rpm |

**5 × 5 × 6.4 = 160.** At 220 N·m, a 94% moving-efficiency assumption for each stage gives 83.1% aggregate moving efficiency, 1.655 N·m input torque and 4.70 W of gearbox heat. Those are model inputs and outputs, pending measured performance. The separate 75% static transfer screen still gives 8.08 A RMS-equivalent motor current and a 3.667 N·m brake-shaft proof target at 2× output torque. The original brake's geometry and independently specified proof procedure remain the brake reference. [RunMat planetary calculations](analysis/results.txt) · [Brake test procedure](../../brake-mechanical/verification.md)

## Digital verification

The circular controller places 156 components with 501 assigned pads on 101 electrical nets. The 400 open connections recorded in the initial placement are the starting point for the routing study. The final artwork, independent manufacturing checks and installed rear-bay engineering revision are documented in the [circular controller review](PCB-REVIEW.md). The earlier full-actuator illustrations show the original PCB mounting arrangement. A native interference check of the full-height five-solid output-stage gear mesh also returned zero overlapping pairs. The planetary study checked the tooth contours at 121 indexed positions per stage. The actuator mounting-envelope check uses 411 solids with the gearbox represented by its housing and input and output interfaces. It reports zero overlapping pairs. These checks cover nominal geometry. The detailed boolean check of every assembled gearbox tooth and fixture pair is separate. Gear contact under load and electrical reliability require separate verification. [Controller placement record](electronics/fit-report.txt) · [Gear geometry and phase checks](planetary/README.md) · [Rear bay dimensional clearances](export/packaging-check.txt) · [Mounting envelope interference check](export/mount-clearance-check.json)

The nominal rigid reversal budget is 0.312° at the output, including gear meshes and the two interstage couplings. Calibrated output reversal measurements remain pending. [Backlash analysis and bench procedure](analysis/backlash.md)

## Design release dependencies

The gear teeth and bearings require a materials, strength and tolerance design, and the final-stage inner clearance, fatigue, low-speed lubrication and load-sharing assumptions require measurement. A power-loss stop must use measured planetary backdrive transfer, inertia and actual brake torque onset. Keep the separately fused 24 V brake supply and external paired dump resistors connected in the ground test fixture. Keep encoder and witness routes apart from the motor phase bundle and use a defined chassis and DC-return bond. Install debris separation between the brake mechanism and electronics. [Bench power](../../pcb/bench-power.md) · [Brake harness and dump bank](../../brake/README.md) · [Prior blackout sensitivity](../../analysis/brake/README.md)

## Regeneration

From this directory, RunMat builds the housing and integration using the following local command. Use the project root for cross-folder component references.

```sh
runmat --offline - < build_integration.m
runmat check actuator_planetary_closed.assembly --root ../.. --interference --json
runmat design export actuator_planetary_closed.assembly --format step --root ../.. --out export
runmat design export actuator_planetary.assembly --format gltf --root ../.. --out export
runmat design export actuator_planetary_exploded.assembly --format gltf --root ../.. --out export
```
