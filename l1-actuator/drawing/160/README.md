# 160:1 actuator assembly · 3D integration drawing

This strain-wave bench concept is an earlier layout. The current model uses a three-stage planetary gearbox and circular rear electronics bay. [Current configuration](../160-planetary/README.md)

This RunMat assembly brings the Kollmorgen **TBM2G-11526C**, **160:1 strain-wave reducer**, custom two-face spring brake, shaft encoder, motor/brake PCB and bench cooling together in one view. The arm drives through the motor, input shaft, wave generator, flexspline and output adapter. With brake power removed, the B0 brake reacts parked output load through the reducer and the common fixture.

## View or download

- [Color assembly overview](export/actuator_160_overview.pdf) · [Technical A3 views](actuator_160_views.pdf)
- [Assembled 3D model with color](export/actuator_160_color.glb) · [Exploded 3D model with color](export/actuator_160_exploded_color.glb)
- [Exact assembled STEP AP242](export/actuator_160.step) · [Assembled render](export/actuator_160.png) · [Exploded render](export/actuator_160_exploded.png) · [Controller-side render](export/actuator_160_controller_side.png)

RunMat checked **405 solids** with **zero overlapping pairs** and zero errors or warnings. This geometric check covers the nominal assembled solids. Bearing clearances under load, heat flow and runout require separate verification. [Native check record](export/assembled-check.json)

## Coordinate system and component sources

The shaft axis is **Z**. The machined mounting face at the rear of the brake housing is Z = 0. Positive Z points toward the joint output. The fixture lies beneath the axis at Y = −94 mm. The assembled PCB sits beside the mechanical stack and faces toward +Y. Dimensions below are in millimetres.

| Group | Model definition |
|---|---|
| Spring-applied brake | The original nominal applied B0 assembly uses the Ø142 housing, dual friction faces, six compression springs, 608-turn coil, rotor and optical-probe stations. The main body spans Z = 0 to 64.38. The fasteners and witnesses project beyond these planes. [Actual brake CAD and interfaces](../../brake-mechanical/cad/interfaces.md) |
| Encoder | The AS5047P board, its chip and the shaft magnet appear behind the brake. The board shape, support and magnet here reserve a provisional installation volume. Confirm the magnet field, gap, alignment and package mounting for the real sensor. [Electrical encoder interface](../../pcb/bench-interface.md#encoder-head-and-motor-temperature) |
| Frameless motor | The model uses the TBM2G-11526C catalog envelopes. Station Z = 83 positions the nominal 44.39 mm maximum length. Rotor magnets, end turns and the lead board are representative. The rotor mounting bore is Ø57.535 nominal within the published Ø57.52–57.55 range. [Motor dimensions and sources](motor/motor.md) |
| 160:1 reducer | The industrial CSG-40-160-2A-GR supplies reference interfaces. Its 135 mm outer diameter and 53 mm axial envelope start at Z = 150. The input interface is Ø14 H7. The fixed spline, flexspline and wave generator are envelope models. The bore, bolting, registration and lubricant on a flight reducer require written supplier data. [Harmonic Drive geometry and ratings](https://www.harmonicdrive.net/_hd/content/documents1/CSG-CSF_Component.pdf) |
| Bearing supports and output | The stepped shaft, rotor carrier, separated bearing supports and Ø72 output adapter are nominal integration geometry. The spindle has a hollow center. Design bearing fits, wave-generator retention, input key, output retention, gear preload and load ratings before machining. |
| Controller | The verified 137 × 158 mm EVT-A PCB gives the footprint placement and six mounting holes. Capacitors, connector lugs, headers, the two driver sections and the separate isolated clamp and plate are 3D envelopes. RunMat schematic and layout sources retain the real pin and copper definitions. [Controller geometry](controller/README.md) · [Layout](../../controller/controller.circuit.layout) |
| Other bench equipment | The fixture includes the NUCLEO-G474RE and both parallel coil dump-resistor envelopes. Position, harness routing, grounding and chassis clearances require a detail drawing. Power supplies and the mechanical torque fixture connect externally. [Bench power](../../pcb/bench-power.md) · [Brake wiring](../../brake/README.md) |

At the same assumed 75% static transfer, 220 N·m requires **1.833 N·m** at the motor shaft and **8.08 A RMS-equivalent**. The corresponding shaft proof target at 2× output torque is 3.667 N·m. The earlier brake uses a 4.889 N·m proof target from its 120:1 baseline. Keeping that geometry here retains the existing proof target for the brake article. 160:1 adds reflected inertia and requires a fresh blackout and thermal check with the actual gear. [RunMat ratio comparison](../../analysis/reducer/README.md)

## 3D model use

The assembled STEP gives nominal solid geometry for fit and routing work. The color GLB exports keep the native glTF vertices and meshes and add display materials. The exploded view moves groups purely for illustration. The 3D views use engineering integration envelopes where manufacturing details are open, especially the shaft/keys, stator retention, gear internals, bearings, heat rejection and cable routing. PCB gate and brake validation remains in the project design review. [Open engineering items](../../analysis/README.md)

From this directory, RunMat builds the integration geometry using `runmat --offline - < build_integration.m`. Then check and export with the workspace root set to the project folder so the brake and other cross-folder references resolve.

```sh
runmat --offline check actuator_160.assembly --interference --root ../.. --json
runmat design export actuator_160.assembly --format step --root ../.. --out export
runmat design export actuator_160.assembly --format gltf --root ../.. --out export
runmat design export actuator_160_exploded.assembly --format gltf --root ../.. --out export
```

The exact mesh render uses `runmat --offline render_views.m`. For colored orbitable copies, run `runmat --offline - < color_viewer.m`. Regenerate the overview SVG using `runmat --offline - < annotate_assembly.m`. The two A3 sheets use the orientation-only `actuator_160_sheet_frame.assembly` and `actuator_160_exploded_sheet_frame.assembly` wrappers and the editable [RunMat drawing](actuator_160_views.drawing).
