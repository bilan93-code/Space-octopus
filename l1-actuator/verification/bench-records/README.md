# Prototype hardware evidence record

Use one record per board, motor, brake and fixture configuration. Copy the CSV and retain the serials, PCB revision, model revision, firmware build, calibrations, fixture drawing, probe setup, temperatures, raw traces and operator signoff with the record. The supplied record is blank and the tests are pending a fabricated prototype, programmed target and connected equipment. Follow the detailed procedure before energizing a test article. [Test protocol](../TEST-PROTOCOL.md) · [Gate and sense tests](../gate-and-sense.md) · [Brake qualification](../../brake-mechanical/verification.md)

| Stage | Record the evidence |
|---|---|
| Before test 1 | Bare-board IPC-D-356 cross-check, insulation and assembled visual check. Board serial, initial rail resistances and ground/return isolation. Safe-state observations on power-up, reset, connector disconnection and E-stop with no motor or main bus. |
| 1. Switching and protection | Gate and drain waveforms and simultaneous shunt/ADC-aperture traces for each leg, both current directions, all test levels and temperature extremes. Record fault injection, hardware-only shutdown, actual stored fault energy, permissible energy and rearm behavior. First establish fixture and switch safe-operating-area bounds. |
| 2. Full-load output and heating | At zero speed record each sign and phase-angle plateau using the existing RunMat hold scorer. At 1 rpm acquire independent signed shaft torque, speed, all main and auxiliary input power and temperature until equilibrium, for both directions and the bounding supply/cooling conditions. Keep board-level junction and winding limits separately. |
| 3. Brake proof and release | Prove shaft torque outside the reducer so that the reducer does not see the 2× proof load. Log both signs at each qualified corner. Record current, simultaneous voltage and position, winding temperature, independent travel witnesses, clamp energy and duration to stable release. |
| 3. Power-loss envelope | For each tested inertia, signed overrunning load and entry speed, capture actual full-power loss, time until effective brake torque, total travel, peak sliding torque and total friction heat. The fixture owner enters the permitted travel and allowable energy for the particular fixture before testing. Establish safe test limits in restrained, low-energy increments. |

## Numeric summary

The CSV has fixed test IDs. Use one CSV per worst-case or marked condition. For continuous criteria, use the adverse observation after collecting the underlying repetitions and traces. Use absolute expanded measurement uncertainty in the same units as the measurement. Leave a field blank until the real measurement or fixture-specific limit is available. The RunMat scorer reports an open field as pending and an adverse one as failed. Record observations such as chatter, missing coverage and unexpected movement in the physical test record.

From this folder, run `runmat --offline score_record.m` here after filling `measurement-record.csv` with the measured summary. Save the scored output and original raw data together. The separate [hot-hold scorer](../TEST-PROTOCOL.md#scoring-a-measured-hot-hold) establishes coverage across electrical angles and both directions from the full measured record.
