# Double-pulse coupon physical design brief

**This is a 44-component planning drawing for a separate, current-limited laboratory fixture.** It locates the two transistor packages, split supplies, gate clamps, DC link, shunt, force terminals and probe references on a proposed 116 × 86 mm outline. The schematic passes native ERC. Copper routing and manufacturing release are pending a complete fixture protection design. The circular actuator PCB is a separate assembly. [Two-sheet review PDF](coupon-layout-plan.pdf) · [Native schematic](pulse_coupon.circuit) · [Schematic PDF](pulse_coupon-schematic.pdf) · [ERC report](erc.json)

## Dimensions and insulation

Coordinates are millimetres from the lower-left board corner on a component-side view. Positive rotation is anticlockwise. U1 and Q1/Q2 use their native package origins. Header positions are row centres. The planned pin order increases along local +X, subject to mating-harness review. The M4 locations reserve 18 × 18 mm for top access. Each terminal's eight holes share one potential. The minimum measured spacing between the 44 planned courtyard envelopes is 0.410 mm at D1/Q1. The minimum edge margin is 7.480 mm. The land patterns and the selected press-fit process require at least 1.60 mm of finished board through the terminal region and Ø1.475 ±0.050 mm finished holes. [Position and assumed courtyard table](coupon-positions.tsv) · [Native dimension checks](coupon-placement-check.txt) · [Terminal drawing](https://www.we-online.com/components/products/datasheet/7460307.pdf)

The TI UCC21520DW's recommended high-isolation land pattern has 1.65 × 0.60 mm lands on 1.27 mm pitch with 9.75 mm between row centres. The facing copper edges are 8.10 mm apart. The plan reserves the corresponding X27.95 to X36.05 band through every prospective copper layer, including the region under the part. High- and low-side outputs have 3.21 mm between the nearest **active** copper edges at pins 14 and 11. NC13 and NC12 retain physical lands in between. Keep those lands off all nets. Mask tolerances, contamination conditions, PCB material, test overvoltage, instrument connections and the actual clearance/creepage paths across every boundary still require review. [TI DW0016B package and isolation layout](https://www.ti.com/lit/ds/symlink/ucc21520.pdf)

Each SS14-E3/61T has the banded cathode at pad 1. The selected copper spans 5.28 mm overall with 1.75 × 1.80 mm pads and a 1.78 mm inner gap. Vishay calls for at least 1.52 × 1.68 mm and a maximum 1.88 mm gap. Q1 and Q2 TO-220 pins are gate, drain and source from 1 to 3; each mounting tab shares its drain potential. Any common metal fixture needs verified, separately insulated mounting interfaces. [Editable coupon footprints](coupon_packages.circuit) · [Vishay SS14 lands](https://www.vishay.com/docs/88746/ss12.pdf) · [Power-device footprints](power_packages.circuit)

## Probe references and prospective copper

The probe-pair table gives both measurement contacts independently. Touch the VGS and VDS probes to package leads with short, matched differential tips. For shunt measurements, take two independent tracks from the inner edges of the two resistor lands. J9 gives access to those sense pickups. Fix the bus-probe reference at the ceramic lands so a bus-harness loop does not enter the switching measurement. The J7–J11 headers are for continuity and slower commissioning measurements. Record probe common-mode rating, rejection across the measured bandwidth, connection-loop geometry and deskew before integrating VDS × ID. [Probe coordinates](coupon-probe-pairs.tsv) · [Fixture acceptance sequence](../coupon.md)

At the routed layout stage, keep the DC ceramic–Q1–Q2–shunt return loop compact. Connect each 47 kΩ resistor to its own gate and source lead. Route each isolated midpoint directly back to the corresponding source lead, with a separate path from the force-current return. Lay each clamp next to the gate it protects and pair gate drive with its return. The isolated HS supply midpoint follows the switch node. The LS midpoint follows the source lead above RS1. Connect the independent +12 V and −1.5 V supplies only to their corresponding gate domain. The proposed U1 output centres are 22.36 mm in a straight line from their corresponding transistor gate pins. This limits how short a paired gate loop can be, and the final routing study has authority to reduce that distance. The proposed footprints show where these routes start and end. Extract the completed gate and commutation loops before any energized test.

## Fixture release dependencies

| External interface | What needs a frozen design or measurement |
|---|---|
| Bus source and absorber at J1/J2 | Supply part, source/sink current limits, permanent absorption path, overvoltage clamp, precharge/discharge, accessible-energy limits and safe verified discharge. A 470 µF bus capacitor stores approximately 0.685 J at 54 V before external capacitance. |
| Pulse reactor and fault energy | Measured L(I), DCR, saturation current, insulation and thermal limit. A nominal 300 µH stores 19.6 mJ at 11.432 A and 60 mJ at 20 A. Size the fixture against the fault current, accessible supply energy and disconnect latency. |
| Pulse and trip controller at J4 | Frozen latch, independent maximum pulse duration, overcurrent/overvoltage thresholds and latency, hard power disconnect, manual rearm and fail-inhibited brownout behavior. Confirm DISABLE is pulled high on any loss of permissive. |
| J5/J6 and measurement equipment | Isolated split-supply ratings, sink and start-up behavior, fixture/harness insulation, interlock/keying, shrouding, ground ownership and differential-probe limits. Include the high-side common-mode transient. |
| PCB and assembly | Rated dielectric/material system, fabrication tolerances, protection from exposed live terminals, return copper, PCB parasitics, thermal mounting, test-point drill/mating detail and independent ERC/DRC of the fully routed board. |

Inductor energy and charge-drain time alone do not set a safe pulse or establish the MOSFET's short-circuit capability. The full fixture determines inhibition, absorption and operator protection. [RunMat coupon study and thresholds](../coupon.md)

## Reproduction

Run the following commands in this directory. The first builds the native footprints, calculates all 946 reference-pair separations and writes the placement and probe coordinate tables. The last two read those tables and draw the sheets.

```sh
runmat --offline build_coupon_plan.m > coupon-placement-check.txt
runmat --offline draw_coupon_placement.m
runmat --offline draw_coupon_probes.m
```

The engineering PDF combines the two vector pages. [Geometry and checks](build_coupon_plan.m) · [Placement drawing source](draw_coupon_placement.m) · [Probe drawing source](draw_coupon_probes.m)
