# Reducer selection at 220 N·m

The CSG-40 data below relate to the earlier strain-wave comparison. The corrected configuration uses a three-stage planetary and has its own stage and load analysis. [Current planetary design](../../drawing/160-planetary/README.md)

120:1 was the first screened ratio that satisfied the prototype's 12 A RMS continuous drive allocation. For a joint capped at 1 rpm, 160:1 is the stronger candidate for powered zero-speed torque and lower motor heating. The comparison uses the TBM2G-11526C hot lower-bound torque constant of 0.2268 N·m/A RMS and separate trial values of 75% for moving efficiency and static torque transfer. At standstill, the latter is a torque-per-current assumption. [Motor data and installation conditions](../../results/actuator-notes.md)

| Quantity at 220 N·m | 100:1 | 120:1 | 160:1 |
|---|---:|---:|---:|
| Motor speed at 1 rpm output | 100 rpm | 120 rpm | 160 rpm |
| Hold current, RMS-equivalent | 12.93 A | 10.78 A | 8.08 A |
| Worst continuously energized leg | 18.29 A | 15.24 A | 11.43 A |
| Calculated motor copper loss at 100 °C | 29.66 W | 20.60 W | 11.59 W |
| Motor rotor inertia reflected to joint | 3.55 kg·m² | 5.11 kg·m² | 9.09 kg·m² |
| Minimum motor-shaft brake proof, 2× output load | 5.87 N·m | 4.89 N·m | 3.67 N·m |
| CSG-40 industrial rated torque at 2,000 input rpm | 345 N·m | 382 N·m | 382 N·m |

The higher ratio reduces copper loss by 9.01 W at the assumed stationary torque transfer, and requires one-third more input revolutions for the same output travel. With 110 kg·m² of other output-referred inertia, energy at 1 rpm rises from about 0.631 to 0.653 J. At lower payload inertia, the added reflected inertia is a larger share of the total. The new ratio changes the sliding-brake torque seen at the output as well as the inertia. Recheck power-loss travel, transient torque, and absorption energy using measured reducer torque transfer and brake engagement. Parked with the mechanical brake applied, both ratios allow motor and coil power to be switched off. [Prior blackout study](../brake/README.md)

The supplier's 120:1 and 160:1 CSG-40 gears share rated and average torque values of 382 and 586 N·m. The repeated peak ratings are 802 and 841 N·m. The catalog's efficiency curves start at 500 input rpm, above the 120–160 input rpm here, and use conventional grease. At 500 input rpm, approximate rated-load graph readings are 82% and 79% at 20 °C for 120:1 and 160:1, and 71% and 66% at 0 °C. These readings are typical for the industrial lubricant, precede the catalog's below-rated-load correction, and are outside the joint's running speed. Its limited applications specifically include space and vacuum. The CSG comparison is a ground reference. A flight choice needs measured low-speed loss, bidirectional torque transfer, breakaway and dynamic backlash, and wear and lubricant evidence for the actual qualified configuration. [Harmonic Drive tables 038-1, 043-4 and 046–047](https://www.harmonicdrive.net/_hd/content/documents1/CSG-CSF_Component.pdf)

The RunMat comparison reuses the 18-node actuator thermal model to compare full input power and steady heating. It uses the proposed heat paths, a 45 °C remote sink, 20 kHz PWM and the same 0.5 W unmeasured speed-dependent loss allocation for each moving case. It estimates 76.55 W input at 120:1 and 63.26 W at 160:1 when both reach 75% moving efficiency. 160:1 breaks even at 62.86% against 120:1 running at 75% in this model. The break-even value depends on these common assumptions. A measured 70% is a comparison target for 160:1 against 120:1 at assumed 75%, with room for losses that vary with speed. The minimum static transfer to equal 120:1 hold current in this comparison is 56.25%. [RunMat comparison](ratio_trade.m) · [Results](results.txt)

From this folder, run `runmat --offline ratio_trade.m`.
