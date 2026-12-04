# Output backlash screen · 160:1 planetary actuator

The RunMat model estimates **0.3116° of full output reversal play** at nominal geometry. That is about **18.70 arcmin**, or **5.44 mm of total tangential travel at 1 m radius**. This assumes rigid gears, fixed rings, centered couplings and full traversal of each clearance in the reversal. Shaft keys and output fits, planet journals and bearing clearances, friction and preload, elastic deflection, thermal distortion and wear remain outside this geometric estimate. [RunMat output](backlash-results.txt)

| Source | Full reversal contribution at the joint |
|---|---:|
| Stage 1 sun/planet/ring meshes | 0.00477° |
| Stage 2 sun/planet/ring meshes | 0.02387° |
| Stage 3 sun/planet/ring meshes | 0.09549° |
| First interstage hex | 0.03125° |
| Second interstage hex | 0.15624° |
| **Total** | **0.31163°** |

For a held sun and fixed ring, the two full pitch-line gaps along one planet path add, and the carrier reversal is that sum divided by the combined sun and ring pitch radii. The three planets share the same nominal phase. Stages 1 and 2 are reflected by the reduction downstream. Each 16.00 mm across-flats male hex can rotate within a centered 16.08 mm across-flats female socket. The model calculates both-flank travel from first vertex contact with a socket flat. The later hex contributes about half the predicted joint play because only the final 6.4:1 stage attenuates it. [Gear and hex CAD source](../planetary/build_planetary.m)

The earlier simulations checked tooth fit and separation through rotation. The new calculation uses the pitch-line tolerances in that CAD and reflects reversal play through the complete train. The provisional 0.10° drift criterion in the hold test applies during a steady load plateau. Assign a specific directional lost-motion requirement for the joint's pointing and reversal performance. [Tooth sweep](../planetary/mesh-sweep.txt) · [Existing loaded-hold procedure](../../../verification/TEST-PROTOCOL.md)

## Measure the assembled actuator

- Reference a calibrated independent angular measurement to the output flange and the fixed gearbox housing. Record input-shaft angle, signed output torque and fixture flex on the same timebase. Hold the input with a monitored mechanical lock on the restrained fixture. Hold the spring brake released and verify full release. Isolate torque-producing motor power.
- Sweep torque slowly in both directions. Use safe low probe loads first, such as ±2.2, ±11 and ±22 N·m where the fixture and drag permit. Fit the settled branches of output angle minus input angle divided by 160 against output torque. Their zero-torque intercept separation estimates geometric deadband, and their slopes measure torsional compliance. Report raw lost motion at named torques, hysteresis, repeatability and uncertainty. Seating friction and rig flexibility also belong in the record.
- Repeat across output angular positions and representative cold, hot, vacuum and worn conditions. To distinguish brake slip from gearbox take-up, repeat separately with the input lock released and the brake applied. Monitor both shaft angles and any residual motion after unloading. A motor-side sensor alone cannot establish output backlash.

From this directory, run `runmat --offline - < backlash.m`.
