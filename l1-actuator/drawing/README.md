# L1 actuator integration drawing

The two-sheet A3 drawing shows how the custom parking brake, Kollmorgen frameless motor, 120:1 strain-wave component set, output support and shared controller connect. Sheet 1 follows torque through the joint. Sheet 2 locates the board, isolated transistor clamp and the three proposed underside thermal contacts. Dimensions govern only the named features. Overall actuator length, bearing selection, shaft fits, arm-flange bolt circle, enclosure and cold-plate outline require final mechanical design. [Engineering drawing, PDF](actuator-assembly.pdf) · [Mechanical sheet, SVG](actuator-sheet-1.svg) · [Controller sheet, SVG](actuator-sheet-2.svg)

The supplemental native CAD drawing places the detailed, spring-applied B0 brake next to annular motor and gear reference volumes. Its front and isometric views use the original brake solids. The two volumes represent the published main component dimensions. Local mounting features, motor leads, solder projections, moving gear profiles and the housing require their own clearances. [Native CAD views, PDF](joint_stack_sheet-1.pdf) · [Editable native assembly](joint_stack.assembly) · [Editable native drawing](joint_stack_sheet.drawing) · [Parameterized envelope](envelope.part)

## Drawing basis

| Item | Source and interpretation |
|---|---|
| TBM2G-11526C | The selection guide shows an armature diameter of 114.96–115.04 mm, a field mounting requirement of 57.52–57.55 mm, A max 44.39 mm, B 26.30 ±0.35 mm and C 35.36 ±0.08 mm. Allow the depicted 3.3 mm local protrusion plus at least 0.25 mm clearance at solder and heat stakes. Obtain a configuration-controlled motor interface drawing for machining. [Kollmorgen, p. 50](https://www.kollmorgen.com/en-us/products/catalogs/tbm2g-frameless-selection-guide#page=50) |
| CSG-40-120-2A-GR | The size-40 CSG chart gives A = 135 h6, B = 53 mm (+0/−0.6), standard V = 14 H7 and W = 5 mm. The three-component reference configuration holds the circular spline stationary, drives the wave generator and takes output from the flexspline in the opposite direction. Keep the housing, bearing, flexspline fastening and lubricant configuration under supplier review. The commercial set supplies a ground reference. [Supplier table and assembly drawing, pp. 40–41](https://www.harmonicdrive.net/_hd/content/documents1/CSG-CSF_Component.pdf) · [Exact model](https://www.harmonicdrive.net/products/component-sets/cup-type/csg-2a/csg-40-120-2a-gr) |
| Detailed custom brake | The program reads applied axial positions for the coil, armature, disc, flexure and hub directly from the native assembly. Diameters and working interfaces follow B0. The shaft-end encoder and bearings are schematic. Independently validate the applied brake torque, optical endpoints, released drag and uncommanded travel. [Applied assembly](../brake-mechanical/cad/brake_applied.assembly) · [Mechanical interfaces](../brake-mechanical/cad/interfaces.md) · [Witnesses](../brake-mechanical/cad/travel-witness.md) |
| Reference stations | On the mechanical section, the brake's rear face defines Z0. The motor begins at Z83 and the gear reference begins at Z150. These illustrative offsets separate the components so all interfaces can be read. They create no assembly-length requirement. M5 screw heads project 10.62 mm behind the brake's rear face and the probe carriers project to Z73.80. Reserve cable access, rear encoder location, bearing supports and diametral installation clearance. |
| Controller and heat rejection | Board outline 137 × 158 mm, six supports, six-layer nominal stack 1.80 mm including masks. The sheet reads the footprints for power terminals, logic headers and the six motor switches directly from the unified layout. The outlined thermal contacts are conductance allocations. The proposed clamp requires voltage isolation and a thermal test on the installed stack. [Controller layout](../controller/controller.circuit.layout) · [Connector guide](../controller/assembly.md) · [Board contact study](../analysis/pcb-thermal/README.md) |
| Service boundary | Earth–Moon L1, five years, continuous 220 N·m at 0–1 output rpm, and −20 to +45 °C mounting plate are the design assumptions. In active hold the motor and control loop maintain torque. With the brake parked, the gear and brake transmit static load. The drawings support prototype integration. Mission use depends on measured ratings, thermal-vacuum performance, life, contamination and radiation evidence. [Sizing and assumptions](../results/actuator-notes.md) · [Qualification evidence](../verification/flight-evidence.md) |

At +45 °C local plate temperature, the baseline coupled model predicts 86.37 °C at the brake coil in powered hold and 87.80 °C at 1 rpm. The earliest thermostat trip is 85 °C. Improve conduction to the local plate and verify the installed heat path below the trip bound before sustained full-load use. [Coupled thermal study](../analysis/thermal/README.md)

## Reproduce

From this directory, the following commands generate the two A3 pages, both SVG views and the supplemental native CAD sheet. The primary drawing writes its vector PDF and the SVGs directly in RunMat. [Editable vector drawing program](actuator_drawing.m)

```sh
runmat --offline actuator_drawing.m
runmat check envelope.part --root ..
runmat check joint_stack.assembly --root .. --interference
runmat check joint_stack_sheet.drawing --root ..
runmat design export joint_stack_sheet.drawing --format pdf --root .. --out .
```

The `--root ..` argument makes the sibling brake geometry available. From the project root, use `runmat --offline check drawing/joint_stack_sheet.drawing --root .`.
