# Earth–Moon L1 robotic joint · ground engineering prototype

The proposed motor-drive revision uses six local isolated gate drivers and a new circular power carrier behind the motor. Its report records the current switching, sensing, timing and thermal results, and which artwork can be used for a ground prototype. [Revised PCB design and decision](drawing/160-planetary/analysis/gate-resolution/README.md)

The joint design targets ±220 N·m at the output, from standstill to 1 rpm. The custom spring-applied brake parks a stationary load with the motor and brake coil off. When a task requires a controlled force at zero speed, the brake releases and the motor supplies torque. The current controller combines both drivers on a six-layer Ø138 mm board behind the motor, with a 160:1 planetary reducer. The earlier rectangular EVT-A and 120:1 studies are archived engineering baselines. No physical prototype has been built or tested. [Current circular PCB and engineering decision](drawing/160-planetary/PCB-REVIEW.md)


## Engineering studies and drawings

The latest gate-drive study covers both switching directions, the six gate-return paths, minimum PWM pulses, transistor and package voltages, continuous switching-loss allowances and a resistor/clamp trial. The current motor PCB remains on hold for powered operation. [Gate-drive decision and physical acceptance tests](drawing/160-planetary/analysis/gate-followup/README.md)

The switching, thermal and brake studies listed below this paragraph include the earlier rectangular EVT-A engineering baseline. The current circular PCB uses its own artwork, parts list and engineering review. Review the gate-drive, current-sense, thermal-path and blackout findings before deciding how to populate or revise a test board. [Analysis review](analysis/README.md) · [Two-sheet actuator drawing](drawing/actuator-assembly.pdf) · [Hardware test record](verification/bench-records/README.md)

The current 160:1 configuration uses a three-stage planetary gearbox and a circular, axially rear-mounted controller. [Planetary and circular-controller drawings](drawing/160-planetary/README.md)

## Prototype deliverables

| Item | Design and build files |
|---|---|
| Current circular motor and brake PCB | [Design decision and review files](drawing/160-planetary/PCB-REVIEW.md) · [Editable schematic](drawing/160-planetary/electronics/controller.circuit) · [Editable board](drawing/160-planetary/electronics/controller.circuit.layout) · [Procurement BOM](drawing/160-planetary/electronics/bom.tsv) |
| Earlier rectangular EVT-A | [Archived schematic](controller/controller.circuit) · [Archived fabrication data](controller/EVT-A-fabrication.zip) |
| PCB installation and commissioning | [Single-board assembly](controller/assembly.md), [motor and MCU harness](pcb/bench-interface.md), [brake connector pinouts](brake/README.md), [power supplies and cold plate](pcb/bench-power.md), [gate-drive and current-sense tests](verification/gate-and-sense.md) |
| Custom electromagnetic friction brake | [Design and coil winding](brake-mechanical/design.md), [shop build sheet](brake-mechanical/build-sheet.md), [dimensioned section](brake-mechanical/exchange/brake-section.svg), [general arrangement](brake-mechanical/exchange/brake_general-1.pdf), [applied STEP](brake-mechanical/exchange/brake_applied.step), [released STEP](brake-mechanical/exchange/brake_released.step), [travel sensors](brake-mechanical/cad/travel-witness.md) |
| Sizing | [Motor, gearing and thermal calculations](results/actuator-notes.md), [brake force, coil and power](brake-mechanical/sizing.txt), [guide, key and rivet loads](results/brake-load-path.txt), [drive model results](results/drive.txt) |
| Controls and verification | [FOC reference](models/foc-interface.md), [brake transfer sequence](models/brake-sequence.md), [power-loss motion model](brake-mechanical/power_loss.m), [digital test results](verification/digital-verification.md), [bench test protocol](verification/TEST-PROTOCOL.md), [L1 qualification evidence required](verification/flight-evidence.md) |

The two-face brake has six springs and a 608-turn release winding. Sizing gives 7.04 N·m of static shaft torque at a friction coefficient of 0.20, compared with a 4.889 N·m shaft proof target that includes a factor of two for the assumed transmission. Release uses 1.60 A for up to 250 ms, then 0.60 A from a regulated 24 V supply. Measured vacuum friction, travel and winding temperature govern acceptance. The spring brake captures a stationary load after engagement. In a blackout an overhauling load can move while current decays and torque builds.

The earlier 120:1 power model predicts 3.11 W parked, 76.98 W moving at full load and 17.89 W average over the assumed duty cycle at nominal coil resistance. The hot-coil estimate is 18.24 W average. Two maximum-duration pickups per minute can add up to 0.392 W. These estimates include a 1 W brake-control allocation and assume 90% brake rail conversion efficiency. Ground instrumentation and spacecraft housekeeping use additional power. [Brake power model](brake-mechanical/sizing.txt)

## Operating assumptions

The selected axis represents slow payload handling with 1 m effective reach. Canadarm2's 2 cm/s loaded ground-controlled tip speed corresponds to 0.191 rpm for this single-axis geometry. The top continuous joint speed is 1 rpm. Our 60% parking, 20% full-load motion and 20% inhibited/parked schedule is a sizing scenario. During contact-force control a commanded 220 N·m at standstill requires the motor to remain active. Five years service in the Earth–Moon L1 region, a mounting-plate range of −20 to +45 °C, and a 100 °C maximum winding-hotspot target are engineering assumptions. Flight radiation, thermal boundary conditions, launch spectra, actuator loads, grounding and allowable board interfaces require spacecraft integration data. [Canadian Space Agency operating speeds](https://www.asc-csa.gc.ca/eng/iss/canadarm2/canadarm-canadarm2-canadarm3-comparative-table.asp)

The TBM2G-11526 C winding motor has ten pole pairs. The current model uses a 160:1 three-stage planetary transmission. The low estimate for the hot torque constant is 0.2268 N·m/A RMS. With 0.75 assumed effective static torque transfer, the motor needs approximately 8.083 A RMS equivalent, and one phase can carry 11.432 A at a fixed rotor angle. At 1 rpm, the separate moving-transfer assumption of 0.94 per stage gives 7.30 A RMS. Calibrate torque per amp with the installed reducer in both directions. [Kollmorgen motor selection guide](https://www.kollmorgen.com/en-us/products/catalogs/tbm2g-frameless-selection-guide#page=46) · [Current operating-point analysis](drawing/160-planetary/analysis/round-input/README.md)

The new PCB uses a DRV8353S gate driver, six IRLB4030PbF MOSFETs, shunt feedback and bipolar window comparators. A NUCLEO-G474RE supplies the bench controller and a motor-mounted absolute encoder supplies initial rotor angle. The RunMat control models exercise the mathematics, state transitions and protection thresholds. A validated real-time target image, calibration, fixture and motor are still required for physical operation. Integrated angular position and passive hold after loss of rotor registration require separate load-side reference sensing.

For flight, the motor, reducer, brake, controller and their materials need mission-specific qualification. The ground PCB uses commercial parts and an external Nucleo. Manufacturing includes an assembler review of the press-fit holes, thermal vias and driver stencil.

## Reproduce the local calculations

Run from the root of this folder using RunMat 0.7.2.

```sh
runmat --offline - < models/requirements.m
runmat --offline - < models/actuator.m
runmat --offline - < models/drive.m
runmat --offline - < models/dc-link.m
runmat --offline - < models/protection.m
runmat --offline - < brake-mechanical/custom_brake.m
runmat --offline - < brake-mechanical/load_path.m
runmat --offline - < brake-mechanical/power_loss.m
runmat check controller/controller.circuit
runmat check controller/controller.circuit.layout
runmat check pcb/drive.circuit
runmat check pcb/drive.circuit.layout
runmat check models/bus-front-end.circuit
```

For the transform and state-machine fixtures, change to `models` and execute `runmat --offline test_foc.m` and `runmat --offline test_brake_sequence.m`. For the measured hold acceptance scorer see [the test protocol](verification/TEST-PROTOCOL.md).

Engineering calculations, circuit and board checks, and exports use local RunMat. This work invoked no cloud finite-element mesh or solve, no RunMat Agent and no RunMat MCP. Expected direct RunMat credits are zero for these operations. Codex usage and prototype procurement are separate. [RunMat pricing](https://runmat.com/pricing)
