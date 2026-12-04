# Six floating gate-rail monitors

Use one domain circuit directly at each of the six UCC5350MCDR gate tiles. A separate logic-side collector returns one active-high ALL_RAILS_GOOD to the primary arm latch. Six monitor domains plus the collector require 294 fitted references, including connectors. The two native schematics pass RunMat ERC and design review. The electronics are a ground-fixture design. Assembly, isolation layout, calibrated thresholds and physical dropout time are pending. [Domain schematic](domain.circuit) · [Collector schematic](collector.circuit) · [Quantity BOM](fixture-bom.csv) · [Domain ERC](domain-erc.json) · [Collector ERC](collector-erc.json)

## Connections

| Assembly and connector | Pin 1 | Pin 2 | Pin 3 |
|---|---|---|---|
| Domain JGATE | VP at that gate driver | VE at that gate driver | Same MOSFET Kelvin source |
| Domain JPWR | Isolated regulated +5 V for this monitor | Floating return at the same Kelvin source | — |
| Domain JLOG | Primary 3.3 V | Primary GND | That domain’s GOOD out |
| Collector J_UH, J_UL, J_VH, J_VL, J_WH, J_WL | Primary 3.3 V | Primary GND | Corresponding JLOG.3 |
| Collector JOUT | Primary 3.3 V | Primary GND | ALL_RAILS_GOOD to primary JP.7 |

Reserve six independently floating 4.75–5.25 V monitor supplies, each referred only to its own Kelvin source. Each source must withstand the clamped bus working voltage and planned transients to all other domains and logic ground. Keep U_P, U_N, U_S, U_REF and all sense networks at the driver end. Run each Kelvin return adjacent to its signal. Identify and key JGATE and JLOG at build; their assignments and common modes differ. The high-side detector supply referred to +VBUS in the independent protection monitor is a separate domain. [Primary latch interface](../../protection/README.md)

## Local thresholds

Three TLV1702AIDGKR dual open-collector comparators evaluate six conditions. Any bad condition sinks DOMAIN_OK. The 4.7 kΩ pull-up to the local 5 V also serves the TPS3808G50DBVR open-drain reset. Power-up must wait for the rail supervisor’s open-CT delay, 12–28 ms at the specified test conditions. The REF3425IDBVR ties ground-sense and ground-force to the local Kelvin point and output-sense to output-force at the 1 µF reference capacitor. [Comparator pins](https://www.ti.com/product/TLV1702) · [Reference pins](https://www.ti.com/product/REF3425) · [Supervisor](https://www.ti.com/product/TPS3808)

| Window | Native low threshold | Native high threshold | Sense circuit |
|---|---:|---:|---|
| VP to source | 12.20250 V | 12.40550 V | 10 kΩ bottom arms; tops 38.3 kΩ + 510 Ω and 39.2 kΩ + 422 Ω. Two 220 pF C0G capacitors to Kelvin source. |
| VE to source | −1.59584 V | −1.29808 V | Average VE and the 2.5 V reference using two 10 kΩ resistors. Reference the two comparators to 10 kΩ over 45.3 kΩ + 10 kΩ and 10 kΩ over 31.6 kΩ + 10 kΩ. Apply a 330 pF C0G to the average node. |
| VP minus VE | 13.45000 V | 14.20100 V | For each bound, compare the VP divider to the VE divider with its lower leg returned to REF. Both 10 kΩ legs and both series top networks must match the specified values. Tops are 53.6 kΩ + 200 Ω and 56.2 kΩ + 604 Ω. |

The BOM uses Vishay TNPU0603 code H/Z, ±0.02% initial tolerance and ±5 ppm/K, followed by fixture calibration. The acceptance budget is ±0.04% **effective individual ratio resistors** across the declared fixture temperatures, including drift and measurement uncertainty. In the absence of individual calibrated values, accept the entire assembled divider only through traceable equivalent ratio measurements over that range. The nominal grade plus 75 K of worst-case TCR alone permits 0.0575%, beyond this budget. Record traceable four-wire resistance or ratio results, REF2V5 error ≤0.10% including drift, and installed comparator equivalent error ≤4.5 mV. Do not rely on exact nominal trip values to accept the module. [Vishay tolerance/TCR combinations and order codes](https://www.vishay.com/docs/28779/tnpue3.pdf) · [Parent tolerance calculation](../monitor_model.m) · [Terminal-window results](../monitor-thresholds.csv)

At +12.30/−1.45 V, the dividers draw 0.877 mA from the positive gate rail and send 0.319 mA into the negative gate rail per domain, or about 0.0675 W total split-rail load across six. For the electronics, screen 5 mA per floating 5 V monitor through 5.25 V and 1.3 mA per 3.3 V isolator output: approximately 0.158 W and 0.026 W respectively across six, before converter losses. TI specifies up to 100 µA per comparator channel over temperature, 95 µA quiescent for REF34xx, and up to 2.4 mA input-side ISO77xx current under the listed 5 V static test. The nominal 0.424 mA reference output draw and a maximum 1.12 mA pull-up under fault enter the 5 mA allocation. Verify actual mixed-supply behavior and each lightly loaded converter’s input power and efficiency. [RunMat connectivity and load checks](pin-audit.txt)

## Failure and timing checks

The default-low ISO7710FDR sends GOOD high only while local monitoring is powered and healthy. A removed domain or an open JLOG.3 defaults low through its collector-side 100 kΩ pull-down. The SN74HC21DR requires each group of three GOOD bits and a permanently high fourth input; SN74LVC1G08DBVR combines the two groups. Collector JOUT.3 and primary JP.7 each pull down locally. A short from an output to 3.3 V can mask that individual channel. Bench proof must include each domain separately. [Default-low isolation behavior](https://www.ti.com/product/ISO7710) · [Four-input gates](https://www.ti.com/product/SN74HC21) · [Output gate](https://www.ti.com/product/SN74LVC1G08)

With gate energy disconnected, calibrate both DC ramp directions per boundary against the measured Kelvin voltages. The signed VP and VE windows overlap the span check under normal operation. Independently inject the correct polarity at each span comparator input and observe DOMAIN_OK low to prove both paths. Then disconnect each JLOG and JPWR in sequence, apply positive and negative rail sag/rise and reference failure stimuli, and observe ALL_RAILS_GOOD and the most distant IN−, including during driver primary and monitor supply ramps. Capture the transient at the physical gate source. The parent tolerance model gives 12.16060–12.24445 V lower positive trip, 12.36287–12.44819 V upper positive trip and a 13.39711 V minimum lower span pickup. Its assumed 3.0 µs from span crossing to gate-current extinction bounds a 13.2 V floor only for downward slew no faster than 0.066 V/µs. Confirm that latency and slew on the real fixture, including local comparator, isolator, collector, latch and gate. The unfiltered span detector complements the individual RC-filtered channels. Fast faults can cross both a trip and an absolute gate rating before switching stops; steady comparator thresholds cannot establish transient protection. [Pin audit and directed verification](pin_audit.m) · [Primary cutoff screening](../../protection/study.txt)

Reproduce the local checks from this folder:

```sh
runmat --offline check domain.circuit --json
runmat --offline check collector.circuit --json
runmat --offline - < pin_audit.m
```
