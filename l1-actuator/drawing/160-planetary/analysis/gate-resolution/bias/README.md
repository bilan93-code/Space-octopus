# Floating driver supplies and bench interlock

Each of the six gate tiles needs its own positive and negative source-referenced bias. The bench arrangement uses twelve independently adjustable, current-limited, four-quadrant outputs. Each pair shares a midpoint only at that MOSFET's source pickup. A high-side midpoint switches with its phase. Bonding it to chassis or to another source would bypass the isolation. The logic side uses a common 3.3 V supply. Each monitor has its own isolated 5 V supply. The separate high-side shunt detector references the upstream DC bus. [Tile circuit and terminals](../layout/README.md) · [Health-monitor connections and parts](monitor/README.md) · [Detector primary and floating supplies](../protection/README.md)

## Voltages at the driver

The selected switching study covers instantaneous VCC2 of **+12.15 to +12.45 V** and VEE2 of **−1.65 to −1.26 V**, measured at the driver relative to that transistor's Kelvin source. The calibrated bench setpoint must sit inside a smaller interval because the capacitors, leads and source impedance move the terminal voltages. The calculation includes ±15 mV per output for source error, drift and differential measurement uncertainty combined. Choose **+12.327 V and −1.538 V**. Across 120 synthetic cases and 352 native port-current combinations, the installed-network envelope is **+12.16467 to +12.44493 V** and **−1.62697 to −1.28321 V**. The narrowest remaining instantaneous positive-rail margin is 5.07 mV beyond the stated uncertainty. Make the first powered measurements on the isolated gate fixture with the main bridge bus disconnected. [Setpoint and instantaneous extrema](window.txt) · [Paired threshold calculation](monitor_model.m)

The local adapter connects directly to the tile's three solder stations on 3.30 mm pitch. JF receives POS, NEG and SRC from the isolated outputs. JX mates to tile J2 in the same order. CP and CH connect positive to source. CN connects negative to source. Each tile also carries its two 22 µF nominal reservoirs and a bypass pair directly across the driver supply. The modeled effective capacitances at bias, including temperature and tolerance, can be much lower than their markings. [Adapter electrical design](rail_adapter.circuit) · [Routed two-layer adapter](rail_adapter.circuit.layout) · [Native ERC and DRC](adapter-check.json)

## Feed and transient calculations

RunMat solves the complex admittance matrix of the two coupled supply paths at each harmonic, then transforms the result to periodic terminal voltages. The common return has its own resistance and inductance. Installed corners 5 and 6 include up to 0.60 Ω and 700 nH per feed, plus 0.08 Ω and 180 nH in the source return. Each adapter's added 1 µF branch uses 0.55 µF effective on positive and 0.82 µF on negative, both at 24 mΩ ESR. The modeled installed loop ESL spans 2.2 to 6 nH. At the upper feed corner the two 22 µF parts use 9 and 10 µF effective, respectively. These bounds apply at the driver's pins. Longer leads, alternate insulation, connector extensions or poorer capacitors change them. [Full impedance network](rail_response.m)

The synthetic study covers 12 and 20 kHz, 300–865 nC edge charge, fast concurrent disturbances, one 54 V common-mode transition with an assumed 50 pF coupling per rail, and removal of reservoirs as a negative control. The numerical checks include current conservation and temporal refinement. Specify isolated sources capable of both sourcing and sinking at least 50 mA continuously per rail. The local capacitors carry the fast ampere-scale pulses. The rail model also includes constant monitor loading of 1.05 mA on positive and 0.40 mA on negative in addition to the driver. [Synthetic sweep](rail-sweep.csv) · [Numerical checks](rail-check.txt) · [Effective branch values](rail_response.m)

A separate replay reads signed current at both supply ports of each of the two active native gate-driver models. It evaluates both supply networks and carrier frequencies. Between captures, the port current returns to the initial DC condition through a 50 ns linear segment. The capture itself retains the native event timestamps. This is one-way replay into the feed network. It establishes consistency of the switching-voltage envelope with the modeled load and circuit. Coupled supply nonlinearities, hot cable impedance and the actual load still require measurement. [Waveform inventory](selected-check.txt) · [Raw terminal results](selected-traces.csv) · [Driver model and waveforms](../clamp/)

Each domain continuously monitors positive, negative and differential span locally. The two rail dividers have modeled time constants of 1.72 and 1.65 µs. The span monitor is taken as direct for this ripple screen. The six healthy outputs must agree before supervised manual arming. Trip thresholds account for comparator offset, reference tolerance and resistor drift. Each rail can cross its physical switching limit faster than an external monitor can shut down. For slow undervoltage loss the design requires an end-to-end response within 3 µs and a falling span no faster than the stated slew budget. A sudden rail short falls outside that timing argument. [Threshold and slew budgets](monitor-check.txt) · [Trace-by-trace filter results at the replay reference setpoints](monitor-live.csv) · [Fixture schematics and connectors](monitor/README.md)

## Reproduce with RunMat 0.7.2

Run these commands from this directory. The shell runner distributes independent files. All electrical calculations use RunMat.

```sh
runmat --offline - < monitor_model.m > monitor-check.txt
runmat --offline - < rail_sweep.m > rail-check.txt
bash run_observed.sh
runmat --offline - < window.m > window.txt
runmat --offline check rail_adapter.circuit.layout --json
```
