# Populated controller and thermal mounting

The native assembly places the 156 components of the unified motor/brake PCB into an illustrative ground-fixture mount. Each primary occurrence carries its electrical reference designator. The RunMat generator reads component origins, side, package and rotation directly from the unified layout. It adds leads, insulators, header contacts and capacitor lids as separate occurrences where useful in an assembly view. [Native assembly](controller_module.assembly) · [STEP AP242](controller_module.step) · [Generator](build_controller.m) · [Electrical definition](../../../controller/controller.circuit.layout)

| Interface | Local geometry, mm |
|---|---|
| Coordinate frame | Origin is the projection of the board's lower-left corner onto the underside of the plate. +X follows the PCB's right edge direction, +Y points toward the row of motor FETs and +Z exits the component face. |
| PCB and fixings | Board spans X 0–137 and Y 0–158. Board underside Z12.00 and component face Z13.80. Six Ø3.20 mounting openings lie on X4.50 and 132.50 at Y4.50, 82.50 and 153.50. Six 7 mm tall, Ø7.6 standoffs carry the board on its mounting-hole annuli. |
| Illustrative cold plate | X −6 to 143, Y −6 to 165 and Z0 to 5. Overall module envelope is X −6 to 143, Y −6 to 165 and Z0 to 55.8. The 5 mm plate, margins and 7 mm standoff height are assumptions for the integration model. Specify a mission heat-rejection interface after thermal and structural testing. |
| Motor contacts | J1 positive bus (10,142), J2 return (10,120), J3 phase U (47.5,132), J4 phase V (73.5,132), J5 phase W (99.5,132). Wire access is along +Z to M4 axes at Z24.3. |
| Brake coil | BR_J2 is a vertical two-pin mating interface. At the top of the shroud the contact axes are (68.5,64,22.3) and (72.46,64,22.3). BR_J7 travel-witness pin 1 is at (52.5,6), BR_J6 control pin 1 is at (18.5,6). |
| Encoder and temperature | J8 six-way rotor encoder header is centred at (107.5,86). J9 motor temperature is centred at (123,86). Mating pins end at Z21.8. |
| Three underside contacts | Shunts X34–116/Y138–147, gate drive X64–83/Y111–123, brake power X46–107/Y49–65. Each illustrative 6.5 mm shoe rises from the plate to a 0.5 mm insulating contact fit. Nominal effective conductances from the existing board study are 0.90, 0.30 and 0.45 W/K respectively. Qualify through-board collection, dielectric withstand, solder clearance and preload. [Contact study](../../../analysis/pcb-thermal/README.md) |
| Motor FET clamp | Q1–Q6 share a lead row at Y153. Six individual dielectric pads separate the live tabs from the common heat spreader. The rail joins a plate-supported upright just outside the Y158 PCB edge. Check the physical clamp pressure, retention, electrical creepage and dielectric strength with actual parts. |

The three motor bus capacitors show nominal Ø16 × 40 bodies and a 2 mm installation allowance. The land library reserves Ø16.5 × 42. Terminal models show the 9 × 9 × 10.5 body and a smooth representation of the M4 thread. The upright TO-220 envelopes use the motor footprint's 10.67 × 4.83 package footprint and its 20.7 mm installed height. Heights and local body details for small packages, brake TO-220s, shrouds, pin lengths, component colours and heat-spreader fittings are representative. The part models omit trace artwork, screw threads, solder joints, wire lugs, keepouts, insulation compression and harness bend relief. Compliance, thermal qualification and manufacturing use require the detailed board package and measured hardware. [Board installation](../../../controller/assembly.md) · [Motor hardware notes](../../../pcb/physical-board.md)

RunMat regenerated 43 prototypes and checked 288 physical occurrences with zero errors, warnings or overlapping pairs at nominal geometry. The assembly and reference coordinates support integration review. [Native check](controller-check.json)

From this folder, run the following in RunMat.

```sh
runmat --offline build_controller.m
runmat --offline check controller_module.assembly --interference --root ../../..
runmat --offline design export controller_module.assembly --format step --root ../../.. --out .
```
