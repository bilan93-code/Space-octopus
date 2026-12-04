# Local gate driver tile and carrier fit

The proposed ground prototype uses **one isolated gate tile per MOSFET**. It brings the UCC5350MCDR output, active Miller clamp, local bias capacitors and gate-source capacitor to the two outer leads of the IRLB4030PbF. The 14.5 × 28.4 mm four-layer tile has 19 placed references, including three solder interfaces. Its 75 Ω turn-on path contains 6.812 mm of horizontal copper. The direct active clamp has 5.182 mm. On the released circular controller the remote gate driver alone required 15.44–56.37 mm of forward copper. The tile is an independently routed board for a **new carrier**. Fitting six requires different MOSFET positions, thermal contacts, phase interconnections, interlock logic and six local isolated rail feeds. [Editable gate schematic](gate_tile.circuit) · [Editable PCB](gate_tile.circuit.layout) · [Route drawing](gate-tile-routes.pdf) · [Existing gate paths](../../gate-followup/layout/README.md)

The three-phase companion carrier now has a routed standard construction and an alternative construction with twelve embedded C110 cooling inserts. The latter has an installed three-stage laminate, full routed copper and a separate commutation budget. [Routed carrier](../carrier-power/README.md) · [Thermal prototype carrier](../carrier-power/copper-insert/README.md)

## Installed components and interfaces

| Ref | Fitted item | Function |
|---|---|---|
| U1 | TI UCC5350MCDR in SOIC-D | Pins 1/2/3/4 are VCC1, IN+, IN− and GND1. Pins 5/6/7/8 are VCC2, OUT, active CLAMP and VEE2. |
| RON / ROFF / RGS | Yageo RC1206FR-0775RL / RC0805FR-076R8L / RC0805FR-0747KL | 75 Ω turn-on, 6.8 Ω diode-assisted turn-off, 47 kΩ local gate-to-source. |
| D1 / D2 | Vishay SS14-E3/61T, SMA | D1 anode at G, cathode toward ROFF/OUT. D2 anode at VEE2, cathode at G. Cathode is footprint pad 1. |
| C7 | KEMET **C1206C333J5GACTU**, 33 nF ±5%, 50 V C0G, EIA 1206 | Direct gate-to-package-source capacitor. Each 0.50 mm copper branch measures 2.778 mm, entirely on the top face. The 2.80 mm separation of the capacitor pad centers belongs to the component. |
| C2 / C3 | Murata GRM21BR71H104KA01L / GRM21BR71E225KA73L | 100 nF/50 V and 2.2 µF/25 V from isolated VCC2 to VEE2 at U1. |
| C4 / C5 | Murata GRM21BR71H104KA01L / GRM31CR71A226KE15L | 100 nF/50 V and 22 µF/10 V from MOSFET source pickup to VEE2. |
| C6 | Murata GRM32ER71E226KE15L | 22 µF/25 V from local positive rail to MOSFET source pickup. Validate effective capacitance at applied DC bias and temperature. |
| C8 | Murata GRM1885C1H102JA01D, 1 nF ±5%, 50 V C0G, EIA 0603 | Directly between U1.7 CLAMP and U1.8 VEE2 to control IC-side release ringing. Its 0.40 mm wide traces run 1.804 mm on each side entirely on F.Cu. |
| C1 / R1 / R2 | 100 nF primary bypass and two 10 kΩ RC0805FR-0710KL resistors | R1 pulls IN+ to GND1 and R2 pulls IN− to VCC1 on the IC side of J1, retaining local inhibition if the command harness is disconnected. |
| J1 / J2 / J3 | Primary four-pad solder interface / isolated three-pad bias interface / G–S through-hole solder taps | J1 1–4 are VCC1, PWM, active-high INHIBIT and GND1. J2 1–3 are VPOS, VEE and source midpoint. J3 1–2 are the direct G and S pickups. |

KEMET's C0G selection table and Newark's order record identify the selected 33 nF capacitor. The supplier’s commercial component data and these footprint checks support an engineering build. The design model still requires measured impedance including mounting ESL, gate-probe loading and the IRLB4030 common-source lead. The negative rail and positive rail requested for the reviewed operating corner are **−1.65…−1.26 V** and **+12.15…+12.45 V**, respectively, including instantaneous fixture droop and overshoot at the tile relative to the transistor source. The independent extreme values give 13.41–14.10 V differential. Apply the source setpoints and reservoir requirements in the [bias study](../bias/README.md). [Selected C7 order code](https://www.newark.com/kemet/c1206c333j5gactu/cap-0-033-f-50v-5-c0g-np0-1206/dp/74M0300) · [KEMET C0G component documentation](https://search.kemet.com/component-documentation/download/datasheet/C1206C333J5GACTU) · [TI UCC5350](https://www.ti.com/lit/ds/symlink/ucc5350.pdf) · [Vishay SS14 family](https://www.vishay.com/docs/88746/ss12.pdf)

## Actual copper paths and parasitic limits

| Conducting path | Routed XY | Vertical transfer | Return through local C4 | Combined XY |
|---|---:|---:|---:|---:|
| U1.7 active CLAMP to G | 5.182 mm | 0 | 4.769 mm plus one 0.805 mm transfer | **9.951 mm** |
| U1.6 through RON to G | 6.812 mm | 0 | 4.769 mm plus one 0.805 mm transfer | **11.582 mm** |
| G through D1 and ROFF back to U1.6 | 17.363 mm | 0.390 mm | 4.769 mm plus one 0.805 mm transfer | **22.133 mm** |

The comparison closes each path to U1.8 using source-to-C4.1 and C4.2-to-VEE2 copper. During turn-on the positive charge originates at VCC2. Its complete supply circuit additionally includes the bypass network and the local positive-to-source reservoir. Pin 5 and pin 8 reach C2 through 2.073 and 3.070 mm of copper, respectively, and one 0.805 mm transfer on each side. At C3 those distances are 4.073 and 5.070 mm. The independent power return bypasses the tile. The tile contributes **zero motor load current by design** and includes no drain power conductor. The shared source between MOSFET die, package lead and the external G/S bond remains in the electrical model. On the proposed carrier the tile may collect G/S on lead extensions passing a 3.6 mm standoff. These tails add private gate-loop impedance. The power-source current branches at the carrier pad, so the shared segment is the die-to-carrier connection below that pickup. At 5.08 mm wire spacing, an illustrative 0.75–1.0 mm effective lead diameter and 3.6 mm active length give about 3.3–3.7 nH for that exposed two-wire tail alone under the long-wire approximation; the short nonuniform geometry requires calibration. The six old loops were 38.51–124.91 mm. The active clamp’s signed planar area using pad-to-pad component chords is 14.985 mm², compared with about 392/339 mm² for the W high/low routed loops on the earlier board. [Path and layer-transition detail](gate-paths.csv) · [Direct net-by-net measurements](measure_tile.m)

The local copper supports testing an upper target of 15 nH for the complete driven gate network and a 2–8 nH clamp branch. The current model also sweeps the 3–8 nH common-source term and carrier commutation inductance. Those are acceptance and sensitivity conditions. Trace lengths do not establish numerical inductance, sink impedance or peak die voltage. The native board rules cover connectivity and geometry. Measure the installed impedance with the mounted switch, gate capacitor, isolated supply and intended cold-plate clamp. Measure both switch polarities, Miller injection, current tails, thermal transfer, timing and DC-link commutation on the assembled power carrier. The carrier’s DC-link copper, shunts, commutation ESL and host control still require their own physical design and qualification. [Switching study](../switching/) · [Clamp model](../clamp/)

## Mechanical integration and fabrication

Top view at J3 uses `(0,0)` for gate, `(2.54,0)` for the centered drain-clearance bore and `(5.08,0)` for source, all in mm. J3 uses 1.40 mm plated solder holes. The center 2.00 mm nonplated clearance is routed in the edge-profile artwork. Its diameter alone cannot qualify insulation from an uncentered live drain leg. Provide an insulated sleeve or a restrained, proved stack at the center lead. Control the gate and source pickup length; the electrical model uses short, defined trims. Exposed solder wires and their mechanical strain relief need a fixture. The native board is 0.84 mm nominal, comprising four 35 µm copper layers with 0.16/0.38/0.16 mm dielectrics. The board design enforces a 3.40 mm all-layer no-copper barrier under the isolation body. The manufacturer land pattern has a 3.85 mm gap between copper pad banks. Surface contamination, the enclosure, harness terminations and the environment determine system dielectric withstand. This part selection is for ground testing. [Six-cell floorplan](six-cell-floorplan.svg) · [Native tile assembly](mechanical/gate_tile_assy.assembly) · [STEP model](mechanical/step/gate_tile_assy.step)

At the released FET lead centers the adjacent tiles overlap by 2.5 mm. The new floorplan re-spaces the six drain centers and preserves 0.80 mm minimum planar separation across six tile rectangles plus the seven candidate shunt/comparator/fault regions. These rectangles clear a Ø138 mm rim by at least 5.742 mm. Native 3D interference checks include the six laminates and package body envelopes. Solder, TO-220 leads, tab clamps, support, wiring, carrier layer routing and the rest of the 156-device original controller are outside that geometry. The modeled tile volume runs from −2.29 to +3.54 mm about the laminate underside. [Coordinates and radial checks](six-cell-fit.csv) · [Six-tile native interference check](mechanical-fit.json)

On the opposite carrier face, six 8 × 8 mm drain heat contact regions are centered 8 mm from their respective lead rows. Three 9.5 × 6 mm regions lie under the respective high-side shunts. They are at least 7.00 mm apart and 4.00 mm from every lead axis. Achieving ≤6.5 K/W each at the six FET contacts and ≤8 K/W each at the three shunts requires the carrier’s copper, controlled plated paths and measured dielectric interfaces. Electrically separate the shunt Kelvin and force lands through the thermal interface. The full phase current must pass the selected high-side shunt and its fast protection circuit; post-shunt bus bypasses change its coverage. [Cold-face coordinates](carrier-heat-reservations.csv) · [Native clearance calculation](cold-face-fit.txt) · [Thermal model](../thermal/) · [Protection study](../protection/)

The manufacturing-review export includes the four Gerber copper layers, solder mask, paste, drill, profile, IPC-356, IPC-2581, ODB++, fabrication drawing, assembly drawings, placement and BOM. Assembly solder tails are project-defined geometry. The supplementary bias board, power stages, aggregate inhibit, isolated-supply-good, external fault reset and PCB-level two-channel power shutdown are separate integration elements. The high-impedance gate/source and supply measurement setups require matched, calibrated differential probes. [Fabrication drawing](review-exports/drawing/gate_tile-fab-drawing.pdf) · [Manufacturing BOM](review-exports/assembly/gate_tile-bom.csv) · [PCB check](tile-drc.json) · [Schematic check](tile-erc.json)

## Reproduction

Run in this directory with RunMat 0.7.2. `build_tile.m` defines the component pin map, land patterns and placements; `routing-copper.inc` holds the verified routing including the local current paths. `rebuild.m` produces the complete native controller tile. The optional `route_local.m` exposes the explicit gate, clamp and source conductors separately for new route studies. [Native editable gate schematic PDF](schematic-pdf/gate_tile-schematic.pdf)

```sh
runmat --no-jit --offline - < build_tile.m
runmat --no-jit --offline - < rebuild.m
runmat --offline check gate_tile.circuit --json
runmat --offline check gate_tile.circuit.layout --json
runmat --no-jit --offline - < measure_tile.m
runmat --no-jit --offline - < build_fit.m
runmat --offline check mechanical/six_tiles.assembly --interference --json
runmat --no-jit --offline - < heat-reservations.m
runmat --no-jit --offline - < draw_tile.m
```
