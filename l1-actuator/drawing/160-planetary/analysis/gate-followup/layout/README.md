# Gate drive and source return on the Ø138 mm controller

**Measure Q6 and Q5 first, in opposite current polarities.** The W low-side device Q6 has 124.91 mm of in-plane gate output and source-return copper. Its gate drive and return run a mean 8.89 mm apart by the nearest-return metric. Q5 has the largest single separation, 17.25 mm. On the released artwork all six gates use 4.7 Ω in series and 47 kΩ gate-to-source. The highest actual die VGS still requires hardware measurements on all six switches. [Six plan views](gate-paths.svg) · [Ordered vertices](gate-path-vertices.csv) · [Released board](../../../electronics/controller.circuit.layout)

| Switch | DRV8353S output / off-return pins | Forward mm | Return mm¹ | Total mm | Forward / return via transitions | Mean / peak nearest return, mm |
|---|---|---:|---:|---:|---:|---:|
| Q1 U high | GHA 6 / SHA 7 | 50.58 | 26.72 | 77.30 | 4 / 1 | 4.34 / 7.48 |
| Q2 U low | GLA 8 / SPA 9 | 37.70 | 24.01 | 61.71 | 3 / 2 | 3.66 / 9.37 |
| Q3 V high | GHB 15 / SHB 14 | 15.44 | 23.07 | 38.51 | 2 / 1 | 4.50 / 7.38 |
| Q4 V low | GLB 13 / SPB 12 | 36.15 | 41.81 | 77.96 | 2 / 2 | 2.20 / 5.08 |
| Q5 W high | GHC 16 / SHC 17 | 47.93 | 41.98 | 89.91 | 2 / 2 | 8.38 / 17.25 |
| Q6 W low | GLC 18 / SPC 19 | 56.37 | 68.54 | 124.91 | 2 / 5 | 8.89 / 13.82 |

¹ The high-side return runs from SH directly to the respective source through-hole. For the low side, the calculation adds three measured runs. The QFN-to-zero-ohm paths are 18.57, 34.07 and 60.70 mm in U/V/W. The 0.21 mm-wide branches from the zero-ohm links to the shunt lands measure 1.60, 1.60 and 1.70 mm. The power conductors from those lands to the low MOSFET source run 3.845, 6.145 and 6.145 mm. These stems carry both motor and gate return currents. The calculation excludes the straight chord within the shunt land, through the zero-ohm and gate resistor packages, and the MOSFET lead/driver internal metallization. Source-pad current spreading and the three-lead TO-220 common source add unknowns. The CSV lists vertical transfer depths separately. [Geometric results](gate-loops.csv) · [RunMat extraction](trace_loops.m)

## Which nodes to probe

- **High-side pull-down.** GHx sinks to SHx when commanding that MOSFET off. Measure differential G–S directly at the device and GHx–SHx as close to the QFN as accessible. A third measurement from the TO-220 source pin to the SHx fan-out separates board return bounce from the driver output. Q1/Q3/Q5 pick up the device source on B/In3/In3 respectively. The 47 kΩ gate-source resistors are local passive paths. The selected driver's strong pulldown operates only for TDRIVE around the complementary edge. TI gives a typical 2 A strong pulldown and 150 kΩ hold-off characteristic. Actual sink impedance varies with voltage and driver state. High-side turn-on draws charge from the VCP/VDRAIN charge supply. The frozen C2 placement, the gate driver and the bus/commutation loop enter that event. [TI DRV8353S, §§7.5 and 8.3.1.4](https://www.ti.com/lit/ds/symlink/drv8353.pdf)
- **Low-side pull-down.** GLx sinks to SPx. SPx is both a gate-drive reference and the positive shunt-amplifier input. Q2/Q4/Q6 connect through their source lead, source trace, upstream RS1/RS2/RS3 copper land, local RK1P/RK2P/RK3P zero-ohm jumper, and KS_U_P/KS_V_P/KS_W_P copper. SNx pins 10/11/20 sense the opposite shunt land. The DC shunt drop is 114.32 mV at 11.432 A and 200 mV at 20 A. A measurement against board ground includes this burden and its return bounce. Compare directly measured device G–S with GLx–SPx, the source pin–SPx difference, and a separate SPx–SNx measurement. VGLS and its C3 bypass supply low-side turn-on. A TO-220 lead measurement still includes the inaccessible lead-to-die source inductance when interpreting die voltage. [TI pin table and CSA sections](https://www.ti.com/lit/ds/symlink/drv8353.pdf) · [Infineon IRLB4030PbF](https://www.infineon.com/assets/row/public/documents/24/49/infineon-irlb4030-datasheet-en.pdf)
- **Pin stress.** TI specifies a recommended switch-node slew ≤2 V/ns. Absolute maximum GHx–SHx is −0.3 to +16 V. Absolute maximum SPx/SNx is ±1 V continuous and ±5 V for 200 ns relative to GND. GLx has −1 V continuous and −5 V for 200 ns as lower limits relative to GND, with an upper limit of VGLS+0.3 V. Check actual transients at the driver under both current polarities and respect TI's other rail-relative limits. The project’s +0.50 V off-gate rebound screen is a separate engineering margin at the device. [TI DRV8353S, §§7.1 and 7.3](https://www.ti.com/lit/ds/symlink/drv8353.pdf)

## What the geometry supports

Each route uses the connected track endpoints and plated vias on the released 70/35/35/35/35/70 µm copper stack. The six independently calculated forward lengths agree with the prior extraction within 0.0001 mm. For a proximity comparison, RunMat samples the ordered forward conductor in 3D at intervals of 0.25 mm or less and finds the nearest point on any segment of the corresponding return. Chip-pad chords close the two resistor footprints in that calculation and the plot. About 94% and 95% of the Q5 and Q6 forward paths lie more than 1 mm from their returns. Signed projected area magnitudes are 392 and 339 mm². Projected self-crossing can cancel lobes, especially on Q4. The geometry highlights devices and probe locations. Inductance and peak gate voltage depend on mutual coupling, planes, pads, component leads, active-state driver impedance and current distribution. [Board paths](gate-loops.csv) · [Existing plane-gap screen](../../round-fabrication/return-path-results.txt)

For a new board, reserve one paired OUT/source-return corridor per switch, beginning with both W devices. Keep In1 ground continuous. A provisional north-side B/In4 broadside pair using 0.16 mm dielectric and 1.2 mm copper width gives 2.51–5.86 nH for a 15–35 mm uniform section under the long, wide parallel-sheet approximation. The 25 mm section is 4.19 nH. Set a provisional geometric target of ≥90% longitudinal overlap, short fanouts and adjacent transition pairs. Recheck actual fit, shunt Kelvin matching, feedback stability, phase-to-logic coupling and clearances for the revised layout. A gate/source paired route cannot eliminate the original three-lead MOSFET’s common lead. Reducing the shared stem requires bringing the shunt upper land to the source lead, or a switch/driver/current-sense architecture with an independent Kelvin-source connection. Moving SP to the FET alone would introduce the power-stem voltage into the current measurement. [Sensitivity and first-order assumptions](eco_budgets.m) · [Numerical budgets](eco-budgets.txt)

An extra 0.1 V from shared-source inductance corresponds to 1.0, 0.4 or 0.1 nH at 0.10, 0.25 or 1.0 A/ns power-current slew. An extra 0.1 V from a 0.3 A gate-current change in 8 or 20 ns corresponds to 2.67 or 6.67 nH. Measure both slopes. The two expressions involve different currents and signs. Calibrate a dedicated gate/source impedance coupon with the actual package and via arrangement, and compare the old/new boards under the same divider, gate-probe loading and commutation conditions. [Budget calculation](eco-budgets.txt)

## Can geometry alone meet the rebound screen?

At 54 V and 11.432 A, native switching sweeps with the installed 4.7 Ω resistors and 150/300 mA drive gave +1.681 V off-gate rebound at assumed Lcomm/Lshared/Lgate = 24/3/30 nH. Changing only Lgate to 5 nH gave +1.685 V. Changing all three to 10/1/5 nH gave +1.303 V. At 50/300 mA the same 10/1/5 nH case gave **+0.529 V** with the 0.9 nF Miller model and **+0.624 V** with 1.5 nF. Both exceed +0.50 V. The optimistic 0.29 nF Miller case at 24/1/5 nH gave +0.450 V. A 15–35 mm coupled pair can consume several nH before package and fanouts, so the 5 nH case is a demanding whole-loop assumption. These sweeps establish the need to combine layout improvements with device/driver changes or measured gate-margin evidence. The transient cell fixes load current and drives a low-side transition with an off-state upper device; the separate polarity study addresses the opposite commutation. [Input cases](geometry-inputs.csv) · [Computed outputs](geometry-results.csv) · [Full native decks](geometry-cases/g08/cell.circuit)

## Reproduction

Run in this directory using RunMat 0.7.2. The board used for this analysis has SHA-256 `7c20fd4f9a2aad97bddf141ebea12cc305d7ab37e106196083b6006a0b5fd98c`.

```sh
runmat --offline - < trace_loops.m
runmat --offline - < draw_gate_paths.m
runmat --offline - < eco_budgets.m
sh run-geometry.sh
```
