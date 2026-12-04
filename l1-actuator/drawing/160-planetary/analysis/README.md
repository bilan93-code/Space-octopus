# 160:1 planetary load and geometry screen

The three fixed-ring, sun-input, carrier-output stages give exactly 160:1. At 220 N·m and 1 rpm, the assumed moving efficiency of 94% per stage requires 1.655 N·m at 160 rpm and rejects 4.699 W in the complete reducer. Stage 3 governs the preliminary tooth and pin sizing. The gearset has no measured efficiency, static transfer, load share or endurance rating.

| Stage | Sun / planet / ring teeth | Module / working face, mm | Planet center radius / pin diameter, mm | Sun → carrier speed, rpm | Sun → carrier torque, N·m | Case reaction magnitude, N·m |
|---|---|---|---|---|---|---|
| 1 | 24 / 36 / 96 | 1.25 / 12 | 37.5 / 10 | 160 → 32 | 1.655 → 7.781 | 6.125 |
| 2 | 24 / 36 / 96 | 1.25 / 18 | 37.5 / 12 | 32 → 6.4 | 7.781 → 36.569 | 28.788 |
| 3 | 30 / 66 / 162 | 0.80 / 26 | 38.4 / 16 | 6.4 → 1 | 36.569 → 220 | 183.431 |

The three planets at 120° clear each other by 17.45, 17.45 and 12.11 mm at their ideal outside tooth circles. The assembly phasing quotients are integers (40, 40, 64). The ideal external/internal transverse contact ratios are 1.647/1.932 on stages 1–2 and 1.726/1.942 on stage 3. The equations use a 20° pressure angle, standard full-depth spur teeth and zero profile shift. CAD tooth phase, actual tip/root fillets, cutter interference for the internal teeth, cold and hot backlash, profile corrections, and bearing/pin alignment still require inspection. Both sun and ring counts are divisible by three in every stage, so the three planets mesh in phase. The chosen counts repeat certain tooth pairings. Assembly indexing alone gives no assurance of equal load sharing.

## What the stresses mean

The calculation applies 1.40 times ideal equal-planet load and an additional 1.25 load factor. One tooth pair carries the full peak planet load. A Hertz line-contact estimate uses pitch-point involute curvature, 210 GPa steel modulus, Poisson ratio 0.30 and full face contact. Lewis bending uses the external 20° full-depth approximation for the sun and planet. At the moving design point, the stage-3 peak tangential load is 1,778 N per planet, with 973 MPa external pitch contact pressure and 220 MPa sun bending stress. Uneven face contact and misalignment can raise the local stresses. Case reaction includes stage losses and must reach the fixed structure through the annulus and carrier supports.

For static proof at 440 N·m, the complete train's budgeted holding transfer is 0.75. If split equally across stages, stage 3 sees 1,400 MPa external pitch pressure, 455 MPa sun Lewis stress and a conservative pin load of 7.83 kN. Concentrating the entire budgeted transfer loss in stage 3 raises these to 1,541 MPa, 552 MPa and 9.48 kN. Local friction and the direction of load history determine real static tooth forces. Neither distribution is measured. The separate doubled moving-torque rows in the transcript apply the moving transfer to an equivalent load envelope.

The pin screen uses an ideal simply supported round beam with a centered point load, a support span four millimeters greater than the face width and an upper bound of twice peak tooth normal force. Confirm the actual support separation, planet bearing type, stiffness of each cheek, bearing static rating and seat ovalization. The dynamic ball-bearing rating illustration assumes one bearing per planet carries the full calculated pin load for five years of continuous rotation. Stage 1 accumulates 224.4 million planet revolutions relative to its pin under that assumption. Reassess using the actual load spectrum, bearing/friction-pair geometry, oscillation, lubricant supply and thermal-vacuum tests.

Candidate carburized 9310 steel needs defined case depth, hardness, surface finish, residual stress and traceable material allowables. Rate all meshes and internal tooth roots for fatigue, face load distribution, rim cutouts and microgeometry. Evaluate scuffing and boundary lubrication at low speed, finish and lubricant compatibility, bearing preload, carrier-to-carrier joints, ring retention, housing deflection and the path for external radial/axial loads. The calculations establish loads for those checks. Strength, stiffness, and five-year life remain open.

## Moving, powered hold and brake hold

At 89–98% assumed moving efficiency per stage, the complete train spans 70.50–94.12%. The motor needs 8.600–6.441 A RMS and the reducer rejects 9.642–1.439 W. The independent static transfer cases span 0.55–0.85. At 0.75, powered holding requires 8.083 A RMS equivalent, with a possible stationary phase current of 11.432 A and total motor copper loss of 11.586 W at the assumed hot maximum line-line resistance. At zero speed the mechanical output power is zero. Measure static transfer in both directions and across gear positions, including post-dwell and reversals. Verify winding hot spots at locked electrical angles.

At the same 0.75 static transfer budget, the spring brake must hold 3.667 N·m on the motor shaft for a 440 N·m output proof. The 7.036 N·m brake design estimate gives a 1.919 ratio against that shaft proof, conditional on verifying its friction floor. A static proof does not establish capture energy or arrest displacement during a power loss. Test the complete assembly's brake application delay, backlash take-up, stopping travel and peak transmitted load.

Reproduce the numeric report from this directory using `runmat --offline check planetary.m` and `runmat --offline planetary.m`. [Native model](planetary.m) · [Run transcript](results.txt)
