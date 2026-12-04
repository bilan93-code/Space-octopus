# Study 2 · Coupled actuator thermal performance

**Continuous powered holding and low-speed motion need a better heat path for the released parking brake.** With the local mounting plate maintained at 45 °C, the model puts the brake winding at 86.37 °C under 220 N·m powered hold and 87.80 °C while moving at 1 rpm. The normal-operation thermal interlock may open at 85 °C. With the spring brake carrying a stationary load, the motor and brake coil are both off. Treat the calculated operating points above the thermostat threshold as projected temperatures if uninterrupted. A trip will change the physical operating state. [Steady and transient results](study.txt) · [Brake thermal interlock](../../results/brake-thermal-cutoff.txt)

## Results for the current heat-path assumptions

These are conditional steady-state temperatures in °C. The table shows the largest value per component over locked electrical angles. It assumes sustained release, without repeated pull-in pulses. “Local 45” fixes the physical common plate at 45 °C. “Remote 45” imposes 45 °C beyond a trial 0.20 K/W interface. In the latter case the local mounting plate rises above the original 45 °C local design condition. That case screens an installation error or insufficient heat rejection at system level.

| Boundary and operating state | Hottest winding | Brake coil | Hottest MOSFET junction | Hottest shunt | PCB lump | Driver junction | Local plate | Heat rejected |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Local 45, spring parked | 45.00 | 45.00 | 45.16 | 48.02 | 48.02 | 48.02 | 45.00 | 3.11 W |
| Local 45, powered hold | 80.25 | 86.37 | 52.88 | 75.15 | 56.45 | 73.30 | 45.00 | 44.34 W |
| Local 45, moving | 71.80 | 87.80 | 49.04 | 67.28 | 56.77 | 73.62 | 45.01 | 52.47 W |
| Remote 45, powered hold | 90.47 | 96.77 | 62.02 | 84.32 | 65.61 | 82.46 | 54.07 | 45.33 W |
| Remote 45, moving | 83.52 | 100.11 | 59.82 | 78.13 | 67.60 | 84.45 | 55.73 | 53.64 W |

The remote-case 1° angle sweep places the hottest modeled winding at 60 electrical degrees and 90.475 °C. With a −20 °C remote sink, the corresponding maximum is 15.487 °C. Cold coil resistance, low-temperature semiconductor response, gearbox breakaway and static torque transfer still need measurements on the assembled actuator. [Angle and integration refinement](transient-summary.txt)

Starting at hot parked equilibrium, the model applies a 30-minute full-torque motor hold, 30 minutes at 1 rpm and one hour parked. At the remote boundary the first one-minute sample reaching 85 °C on the brake is at minute 43. The modeled motor winding remains under 100 °C in this transient. Representative heat capacities drive the rate of temperature change. A short hold test cannot establish indefinite thermal equilibrium. [Temperature chart](transient.svg) · [One-minute CSV](transient.csv)

## Engineering model

Eighteen thermal nodes represent the three motor winding sectors, shared stator/brake housing, gearbox, brake coil, six IRLB4030 MOSFET junctions, three 10 mΩ shunts, PCB, DRV8353 die and local baseplate. All heat leaves through specified conduction paths. There is no assumed airflow or radiative cooling. The motion case routes 23.04 W mechanical power to the load at 220 N·m and 1 rpm. Gear inefficiency heats the gearbox, with 0.010 N·m additional motor-side brake drag and a 0.5 W speed-dependent housing loss allocation. Spring parking dissipates supporting electronics power only. The active motor at standstill requires the brake released to deliver programmable torque; heat from both sources shares the housing.

| Model input | Nominal assumption and meaning |
|---|---|
| Thermal network | Each U/V winding sector to stator 2.13 K/W, W phase 8% higher as an assembly sensitivity. 12 K/W between each pair of sectors. Stator to plate 0.50 K/W. Equal-sector mean path would be 2.13/3 + 0.50 = 1.21 K/W, chosen to reproduce the Kollmorgen fixture's mean resistance. The actual winding-to-ambient fixture and the proposed installed housing have different boundaries. |
| Gear and brake | Gear to plate 0.8 K/W and to housing 1.5 K/W. Brake coil to shared housing 7.0 K/W. The 7.5 K/W standalone brake datum includes the nominal 0.5 K/W housing path. The earlier 81.86 °C screen assumed motor/gear heat did not warm this path. |
| Drive and PCB | Each isolated upright drain tab has a nominal 2 K/W junction-to-plate path, with 35 K/W junction-to-PCB in parallel. Each shunt to PCB is 15 K/W, driver to PCB 12 K/W, PCB to plate 2 K/W. These paths need direct measurement. The layout-specific sheet study separately tests whether thermal spreading and contact near each component can support the board assumption. Its mount-only case fails. [Spatial PCB results](../pcb-thermal/results.txt) · [Actual assembly and isolated-tab interfaces](../../pcb/physical-board.md) |
| Heat capacity | Per winding sector 50 J/K, housing 300, gear 550, brake coil 180 (approximately the 0.467 kg copper mass), each MOSFET 1.5, each shunt 0.55, board 68, driver 0.45 and plate 820 J/K. These first-order estimates are for soak times. Determine actual (C) and local thermal lag experimentally. |
| Torque and current | 120:1 reduction, 0.75 torque transmission, 0.2268 N·m/A RMS worst hot winding constant, 0.083 Ω line-to-line +10% at 25 °C and 0.00393/K copper temperature coefficient. Each effective winding sector gets its instantaneous phase-current square for a locked rotor, averaged at 20 Hz electrical in motion. Phase-to-motor-sector mapping and cyclic heat sharing must be identified on the actual winding and installation. |
| Inverter losses | 54 V, 20 kHz, worst published inductance tolerance, existing peak-to-peak bound 5.769 A and half-ripple-squared per phase. On-resistance starts at 4.5 mΩ and increases by 0.8%/K to reproduce the existing 1.8× hot allocation at 125 °C. Switching overlap is 450 ns total; dead time, reverse recovery, output capacitance and charge pump follow the drive study. A 75:25 split of commutation heat between the two devices tests fixed polarity. Shunt power uses individual PWM duty and 75 ppm/K positive TCR allowance. The copper/contact allocation is 5 mΩ/phase at 85 °C with copper TCR. It is not a three-dimensional extraction of common-bus heating. [Drive loss calculation](../../models/drive.m) · [Copper/path dimensions](../../models/pcb_copper.m) |
| Controls and auxiliaries | 2 W on the main board plus 1 W downstream brake controls with 90% assumed brake-rail efficiency. Converted coil power incurs additional heat allocated to the plate. The guarded release-current limit is 0.63 A. Population sensitivity uses 0.699 A and the associated slow-return heating. [Brake current and energy study](../brake-driver/coil-transient.txt) |
| Design screens | Motor hottest sector ≤100 °C. Brake normal operation below 85 °C (82 °C engineering target). FET/driver junctions ≤125 °C, shunt bodies ≤105 °C and board lump ≤95 °C are trial design ceilings. Qualify all actual derated limits and temperatures, especially local capacitor, connector and driver-board hotspots. |

The steady calculation solves the heat-conductance matrix with linear, temperature-dependent electrical heat generation. Every reported operating case checks heat rejection against total dissipation and checks positive thermal stiffness where the stability sweep is run. Locked angles progress in 5° steps with a 1° refinement. The transient uses implicit Euler with 1 s steps. At one-minute reporting intervals, 1 s and 2 s integrations differ by less than 0.035 K. The thermal model cannot resolve individual PWM pulses, fine winding strands, adhesion layers or switch-die transient hotspots. The hardware thermostat acts at its attached case. A coil temperature at or above 85 °C means a credible nuisance-trip risk; the sensor could also lag the winding hotspot. Both sides of the safety margin must be measured.

## Acceptable installed thermal paths

The brake-driver study revised the cycling loss. For two attempts per minute, add 0.655 W of average winding heat for guarded current endpoints (8.25 J per pickup plus 11.39 J during pull-to-hold decay). The winding budget at 100 °C becomes 5.295 W. At the full comparator population corner use 0.699 A hold peak and another 0.726 W (9.07 J plus 12.71 J per cycle). That electrical study gives 6.438 W at the hot reference. The coupled model updates winding loss with its solved temperature. Confirm contact wetting, temperature correlation and cutoff delay on the installed thermostat. [Driver energy calculation](../brake-driver/coil-transient.txt) · [Threshold solutions and independent reinsertion checks](limits.txt)

The table gives the **largest permissible winding-to-shared-housing resistance** in K/W for a brake-temperature target of 82 °C. These are allowable heat-path values conditional on the network, electrical corners and local contacts. The cruise case governs. A thermostat change alone would not meet the thermal target.

| Remote 45 °C to local plate | Guarded coil, nominal transmission / switching | Guarded coil, adverse drive corner | Full coil population, adverse drive corner |
|---|---:|---:|---:|
| Regulated local 45 °C | 5.006 | 4.692 | 3.786 |
| 0.10 K/W | 3.912 | 3.291 | 2.612 |
| 0.20 K/W | 2.796 | 1.859 | 1.411 |

The adverse case uses 70% torque transmission, twice the switching-overlap loss and 6 K/W per electrically isolated FET-to-plate path. A candidate measured plate-to-sink path ≤0.10 K/W and coil-to-housing path ≤2.30 K/W predicts 76.79 °C peak brake and 92.45 °C peak motor with the guarded current limits. At the full comparator population corner it predicts 79.99 °C brake, 93.11 °C motor, and 69.60 W heat rejection in motion. Those numbers use the adverse drive corner. The highest local plate temperature is 51.96 °C, so a separate system requirement holding that mounting face to 45 °C would require a colder remote sink. The 0.699 A population case also exceeds the intended current-control band. [Independent temperature and power traces for both operating modes](endpoint.txt)

Measure the installed parameters before accepting the 220 N·m operating point. On instrumented prototype hardware, apply known motor-winding heat per phase, brake heat alone and both concurrently. Measure plate temperature at each mating face and at the remote sink, housing near the winding, the brake winding hotspot and thermostat body, all six MOSFET cases, shunt terminals and driver land. Fit the temperature-rise matrix and thermal time constants, reserving separate thermal-vacuum runs for model validation. Measure both torque directions, worst static rotor positions and 1 rpm hot motion. Establish when a transfer to spring parking is possible without losing the commanded torque function.

## Physical interpretation and FEA

Kollmorgen gives a fixture thermal resistance of 1.21 K/W and warns of extra derating when slow rotation prevents uniform heat distribution. The older twofold standalone hotspot screen estimated 93.93 °C for sustained hold. The new network resolves sector/sector conduction explicitly. Its lower 80.25 °C local-plate estimate depends on that coupling and the actual installed contacts. The earlier conservative result remains relevant until a fixed-angle hot-soak identifies these conductances. [Datasheet pp. 46–47](https://www.kollmorgen.com/en-us/products/catalogs/tbm2g-frameless-selection-guide#page=46) · [Installation manual §1.4](https://www.kollmorgen.com/sites/default/files/2023-08/TBM2G_Installation-ge-en-it-sp-fr_0.pdf#page=37) · [Earlier actuator screen](../../results/actuator-notes.md)

A checked and planned native thermal FEA study covers the custom brake's actual winding envelope with a declared effective conductivity and fitted contact conductance. The corresponding RunMat analytical annulus closes a 2.136 W inner / 2.779 W outer heat split at 4.915 W total input. This reproduces the isolated 7.0 K/W trial path and does not measure it. It also excludes heating of the shared housing by other hardware. Solver admission and field-solve status are documented with the FEA studies. [Native model and status](../fea/README.md) · [Analytical annulus result](../fea/boundary-calculations.txt)

## Reproduction

Run these commands from this folder. They require RunMat 0.7.2 and execute locally.

```sh
runmat --offline thermal.m > study.txt
runmat --offline limits.m > limits.txt
runmat --offline endpoint.m > endpoint.txt
runmat --offline transient.m > transient-summary.txt
```

The last command also produces the CSV and SVG. [Network and dissipation model](solve_point.m) · [Steady and sensitivity sweep](thermal.m) · [Heat-path thresholds](limits.m) · [Transient and refinement](transient.m)
