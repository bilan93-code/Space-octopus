# Issue 2C carrier with embedded copper inserts

This Ø138 mm six-layer power section implements the custom C110 conductor geometry used by the revised thermal study. The carrier has six individually energized drain inserts and six force-electrode inserts serving three high-side shunts. **The powered thermal prototype depends on these embedded parts, controlled isolation and successful coupon tests.** The ordinary plated-through board in the parent directory serves as an electrical reference. Each revision has separate artwork and a separate switching-loop estimate. [PCB layout](power_carrier.circuit.layout) · [Schematic](power_carrier.circuit) · [Installed assembly STEP](mechanical/step/insert_power_tiles.step) · [Dimensional insert drawing](insert-detail.pdf) · [Thermal analysis](../../thermal/README.md)

The complete three-phase power section has **56 footprints, 29 nets, 164 routed tracks, 69 vias and 20 pours**. The six additional FC footprints on the component side represent real drain-collector copper with solder paste and mask openings suppressed so the existing MOSFET land controls soldering at the bore. THQ and THR denote the electrically exposed cooler faces on the bottom. FC, TH, gate witness and sense-tail footprints are board features. All 56 footprints are included in the placement table and the ECAD outputs. [Native ERC](power-erc.json) · [Native DRC](power-drc.json) · [XY table](placements.csv) · [Engineering artwork](review-exports/)

## Copper and fabrication changes

- Remove the six conventional 0.32 mm thermal vias at each of six drain sites and the six 0.32 mm holes at each of the six force electrodes. Seventy-two overlapping via holes are removed. Three 0.28 mm upstream tie vias and six 0.34 mm phase-W equalization vias are added outside the insert volumes.
- On each WSK25125L000DEA, extend the two rotated front force lands to **2.03 × 3.64 mm**. The current stud is 1.20 × 3.34 mm on pads 1 and 4. Pads 2 and 3 retain their independent Kelvin connections. At each polarity the cold-side head unites a 3.40 × 2.10 mm pressure-face outline with its offset force-stud projection. Core and polarity mirror about the shunt datum. For phase W rotate both shapes 180°.
- On each MOSFET pad 2, keep the Ø1.40 mm drain bore. The upper C110 cross-section begins at the drain solder land, narrows to 1.60 mm, expands to 7 mm, then reaches the 8 × 8 mm collector. It joins a 5 × 5 mm buried middle section and an 8 × 8 mm back head. The main board’s other 12 gate/source lead bores retain their positions.
- Forty-two additional internal-layer copper exclusions preserve nominal clearance around the embedded metal on all four inner layers. They include extra conservative keepaways outside some occupied depth intervals. Dedicated same-net drain tracks may exit two short drain-neck keepaways. A separate signed-clearance analysis checks every other net across all actual metal depths, including each solved copper region, track, pad and via.
- Reroute the U and V low-source power connections clear of the upper collectors. Shift both full-width W commutation crossbar branches to the south of the FET row and taper the high-source departure. For 6.5 mm the W terminal feed runs on the front layer before six vias transfer current to the 3.70 mm inner branch. The phase terminal and high/low shunt references retain the original connector pin map. [Source for insert and clearance geometry](build_insert.m) · [Critical reroutes](route_insert.m) · [Native pocket coordinates](inserts.csv)

The conventional Gerber, IPC-2581, ODB and plated-drill data describe copper connectivity and exposed surfaces. The twelve embedded metal parts and three distinct laminate cavity depths require the engineering drawing and installed STEP as separate fabrication inputs. The STEP uses exact nominal mating faces. Agree pocket relief, registration accuracy, bond-line, pressing process, edge encapsulation, finish, press-fit retention, solder-planarity and bare-board isolation with the specialty fabricator. Check an actual coupon for low-resistance attachment to the drain barrel and shunt lands, dielectric withstand and measured heat flow. [Individual shunt and drain solids](../../thermal/cooling-hardware/README.md) · [Installed native assembly](mechanical/insert_power_tiles.assembly) · [Machining geometry drawing](insert-detail.pdf) · [All six Gerber layers](review-exports/gerber/)

## Checks and electrical effects

Both standalone ERC and physical DRC returned **zero errors and zero warnings**, with no unrouted connections. The additional RunMat geometry audit compared the metal against 24,805 copper primitives and found a minimum nominal cross-net gap of **0.250000 mm**. Another 5,556 drill-to-metal comparisons placed the nearest unrelated conventional bore **0.713141 mm** away. The six individually matching drain bores pass intentionally through the collectors. The nominal assembled board, six populated gate tiles, all 12 inserts and three aligned laminate layers contain **158 solid bodies**, with 133 bounding-box candidates and **zero intersecting pairs**. Dielectric thickness, electrical creepage on the complete system and as-built tolerances require separate qualification. [Metal audit results](metal-audit.txt) · [Per-piece clearances](metal-clearances.csv) · [Interference report](installed-fit.json)

| Phase | Forward copper | Front projection with straight return chord | Front path over solved In1 ground | Largest gap on one segment | Mixed-spacing conductor estimate | Remaining under 24 nH | Copper drop at 11.432 A |
|---|---:|---:|---:|---:|---:|---:|---:|
| U | 53.07 mm | 541 mm² | 58.73% | 8.85 mm | 10.56 nH | 13.44 nH | 63.55 mV |
| V | 51.67 mm | 531 mm² | 57.83% | 8.85 mm | 10.34 nH | 13.66 nH | 59.89 mV |
| W | 43.02 mm | 248 mm² | 73.47% | 3.24 mm | 7.62 nH | 16.38 nH | 52.88 mV |

The calculation uses actual trace geometry and samples the exported In1 ground shape at ≤0.10 mm intervals. For this sensitivity the effective return distance is 0.23 mm where the centreline overlays ground, and 1.40 mm over a gap. A 12 nH total would leave only **1.44/1.66/4.38 nH** for all other commutation path components and effects. The conductor model excludes the package paths, actual shunt and ceramic impedances, the detailed return switching between planes and the frequency-dependent induced currents in the inserts. The full powered fixture needs measurements on U, V and W in both current directions. The switching study uses its own calibrated source/lead reference and should reconcile those terms explicitly. [Native segment audit](measure_power.m) · [Geometry](power-paths.csv) · [Gerber coverage](reference-coverage.csv) · [Model budget](budget.csv) · [Current path drawing](power-paths.pdf)

The 85°C copper model uses a 63 µm effective thickness. It yields 5.559/5.238/4.625 mΩ on the U/V/W local forward traces and 0.909/1.212/2.894 mΩ on their phase-terminal branches. The at-current losses reported in the CSV correspond to a constant instantaneous 11.432 A. Determine RMS currents and conduction intervals separately for the commanded torque. The metal geometry provides a path toward the thermal resistances used in the study. Remaining bond, insulation and contact margins are a hardware acceptance condition. [Thermal material and contact model](../../thermal/cooling-hardware/README.md) · [Power/heat study](../../thermal/README.md)

## Reproduction

Run from this directory with RunMat 0.7.2 and a compiled checkout of the same RunMat Circuit library for the standalone volumetric clearance cross-check. The peer directory supplies the verified ordinary board. A clean generation reproduced the checked PCB byte-for-byte. [Layout digest](regenerated-layout.sha256)

```sh
runmat --offline build_insert.m
runmat --offline route_insert.m
sha256sum -c regenerated-layout.sha256
runmat --offline check power_carrier.circuit power_carrier.circuit.layout --json
runmat --offline design export power_carrier.circuit.layout --format fabrication --preset full --include-through-hole --bom-ungrouped --bom-columns designators,quantity,value,package,mpn,manufacturer --no-zip --revision CARRIER-POWER-INSERT-ISSUE2C --out review-exports
runmat --offline measure_power.m
runmat --offline reference_coverage.m
runmat --offline screening_budget.m
runmat --offline installed_fit.m
runmat --offline check mechanical/insert_power_tiles.assembly --interference --json
runmat --offline design export mechanical/insert_power_tiles.assembly --format step --out mechanical/step
runmat --offline insert_drawing.m
./audit-copper.sh /absolute/path/to/runmat
```
