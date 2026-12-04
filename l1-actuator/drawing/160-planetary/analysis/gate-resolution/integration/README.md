# Motor and brake electrical assembly

The 15-sheet RunMat circuit connects the six local gate drivers and six rail adapters to the three-phase bridge, phase-current front end and independent fault board. The existing 67-component custom-brake control circuit retains all 37 brake nets. The hierarchy defines electrical connectivity across assemblies. The circular power section, six interchangeable driver tiles and six small rail adapters have their own layout sources. The full assembly does not yet have a single released placement, wiring drawing, 3D fit or combined manufacturing package. [Integrated schematic PDF](drawings/motor_gate_revision-schematic.pdf) · [Editable system circuit](motor_gate_revision.circuit) · [Connection audit](connection-check.txt)

| Interface | Connections |
|---|---|
| J7 to the controller | Pins 3–8 carry UH, UL, VH, VL, WH and WL. Pin 10 carries the active-low timer break permit. Pins 19, 21 and 23 return phase U, V and W ADC signals. |
| JP to the independent detector | Pins 1–9 are logic 3.3 V, logic ground, other fault high, physical enable, KILL high, timer permit, all six rails healthy, supervised arm pulse and logic ground. |
| JCMD | Pins 1–6 monitor the six raw timer outputs before any gate inhibition. Pins 7–9 are logic ground. |
| JH | Pins 1–6 are the three upstream/downstream Kelvin pairs. Pins 7–9 are upstream VBUS. This connector and its floating shunt detector can sit tens of volts above logic ground. |
| JARM, JMON | The normally open supervised arm button connects JARM.1 to .2. Monitor collector JOUT connects pin-for-pin to JMON. Pins 1–3 are logic 3.3 V, logic ground and aggregate rail health. |
| Driver J1 and J2 | Each tile uses J1 for logic 3.3 V, raw PWM, active-high KILL and logic ground. Its J2 takes an isolated positive rail, negative rail and local MOS source. |
| Driver J3 | Gate and source pickups at the corresponding MOSFET package. The dedicated gate-return paths and physical contact budgets appear in the layout. |
| Three low-side shunts | The three phase feedback paths use individual Kelvin returns, three OPA320 differential channels and a buffered shared reference. The ADC and comparator taps have independent functions. |
| Brake supply | The custom brake retains its separate, externally protected 24 V feed and interlock connections. |

The assembly check reports zero rule errors. The review also reports 34 schematic text overlaps from the automatic page layout and six bypass warnings in the floating detector domain. Its supply return is named VBUS at system level. The explicit connection audit follows both ends of those local bypass capacitors to FLOAT5 and to their VBUS-referenced return. The same audit checks all six fitted resistor/capacitor populations, off-state returns, hard inhibits, ADC connections and all brake part numbers. Use the native source and individual module drawings when a label overlaps. [Integrated check findings](erc.json) · [Floating detector schematic](../protection/trip_frontend.circuit) · [Phase acquisition](../controls/phase-csa/phase-csa.circuit)

## Regeneration

The generator reads the project's original motor/brake design and the revised local circuits. It replaces the central gate driver and its charge-pump parts, retains the motor and brake interfaces suited to the revised topology, and integrates the added sheets.

```sh
runmat --offline - < compose.m
runmat --offline check motor_gate_revision.circuit --json > erc.json
runmat --offline - < check_connections.m > connection-check.txt
runmat --offline design export motor_gate_revision.circuit --format pdf --out drawings
```
