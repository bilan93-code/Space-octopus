# Independent three-phase bridge trip

**A hardware trip and a manual restart interlock are defined for the proposed six-driver carrier. The 48 V hard-short case remains open.** At 54 V, 25 mΩ and 12 nH, a prospective RL fault reaches 2.05 kA by the screened turn-off time. The IRLB4030PbF absolute pulsed-current ceiling is 730 A. The model omits MOSFET current saturation and possible semiconductor failure; the 2.05 kA figure is available circuit current, not a measured drain current. An isolation transformer or current-limited source ahead of charged local capacitors cannot establish a safe hard-short test by itself.

The native detector schematic contains three bidirectional comparators, floating-domain fault isolation and a hardwired command monitor. Its physical assembly and a shared carrier routing are still pending. Room-temperature industrial component selections and generic lands require vendor land-pattern, isolation and thermal review before fabrication. [Detector circuit](trip_frontend.circuit) · [Component list with MPNs](components.csv) · [Native checks](trip-erc.json)

## Wiring and coverage

| Connector on the detector | Pin assignment |
|---|---|
| JH from carrier JH | 1/2 = U upstream/downstream Kelvin, 3/4 = V upstream/downstream Kelvin, 5/6 = W upstream/downstream Kelvin. 7–9 = upstream VBUS reference. |
| JP from carrier JP | 1 = logic 3.3 V, 2 = logic GND, 3 = other fault (high trips), 4 = physical drive-enable loop (low trips), 5 = KILL_H out (high trips), 6 = TIMER_PERMIT out (low trips TIM1 BKIN), 7 = independent all-rail proof (low trips), 8 = normally-open manual button to logic 3.3 V (high when pressed), 9 = logic GND. |
| JCMD from carrier JCMD | 1–6 = UH, UL, VH, VL, WH, WL primary PWM **before any inhibits**. 7–9 = logic GND. |
| JPWR | 1 = floating regulated 5.0 V ±5%, 2 = its return. Source needs at least 110 mA and working isolation above the maximum clamped bus-to-logic voltage. Bond the return to upstream VBUS at the carrier sense-reference station. |
| JTEST | Momentarily connect pin 1 to pin 2 on the floating side to initiate a trip. Both pins are near +VBUS relative to logic. |

Mount the shunt networks adjacent to the high-side MOSFETs. JH represents short, closely coupled Kelvin interconnects. JH, JP and JCMD carry different potentials and share an unkeyed header footprint in the draft; the built assembly needs physical connector coding and verified orientation. The +VBUS-referenced return is named GND_FLOAT_VBUS in the circuit. Connecting it to GND_LOGIC would short the two domains.

The carrier contains three Vishay WSK25125L000DEA. Use each part’s I1/E1 at the supply end and E2/I2 at the MOSFET end. Project pad numbers 1/2/3/4 designate I1/E1/E2/I2. Every high-frequency DC-link capacitor must be on the I1 side. The only power connection after each shunt is to the associated high-side drain. Parallel downstream bypass copper or capacitance creates an unmeasured short path. Low-side-only freewheeling, below-threshold overlap, an externally driven phase and an already-shorted device require the separate carrier controls, current sources and load-path analysis. Opening gate commands cannot clear a welded drain-to-source short. [Vishay shunt, pages 1–3](https://www.vishay.com/docs/30108/wsk2512.pdf)

## Pickup and arming

Each TLV3602DGKR compares its drain-Kelvin signal, attenuated by 499 Ω / 499 Ω, with two thresholds derived from the upstream Kelvin terminal. The two divider legs use 499 Ω and 499 Ω + 34 Ω in opposite orders. Nominal pickup is ±32.95 A. The estimated settled corner spans 22.72–43.60 A magnitude, incorporating rail tolerance, shunt tolerance/TCR, resistor mismatch, full comparator offset, hysteresis, bias and an additional 1 mV allocation. The latter needs installed measurement. The nominal 820 pF C0G from VMON to upstream Kelvin gives 204.6 ns of equalization, corresponding to 1.02 nH at 5 mΩ. The manufacturer’s shunt-family range is 0.5–5 nH. At 5 nH the modeled 13.19 A normal transfer in 50 ns can appear as 58.68 A. Tune each installed equalizer to measured shunt/land response. The circuit uses continuous observation throughout PWM transitions. No digital blanking is included. [TI comparator, tables 5-2 and 6.5](https://www.ti.com/lit/ds/symlink/tlv3602.pdf) · [Vishay precision divider family](https://www.vishay.com/docs/28779/tnpue3.pdf) · [Normal-edge results](normal-edges.csv)

A CD74HC30 collects the six healthy comparator states, the 4.65 V floating-rail supervisor and the test permissive. ISO7710D, the default-high variant, carries an active-high hard trip into the logic domain. On the primary side, a 3.07 V supervisor holds restart inactive for nominally 572 ms using a 100 nF timer. The SN74LVC1G74 sole arm flip-flop clears asynchronously on high-side trip, JP3 fault, any simultaneous high/low command pair, loss of enable, rail proof or primary power-on clearance. Q-bar asserts KILL_H to all six UCC5350MCDR IN− pins. Q drives the active-low TIM1 break permission. Every tile requires a local pull-up at IN− and pull-down at IN+, even while the logic connection is removed. [TI supervisor](https://www.ti.com/lit/ds/symlink/tps3808.pdf) · [TI isolator](https://www.ti.com/lit/ds/symlink/iso7710.pdf) · [TI arm flip-flop](https://www.ti.com/lit/ds/symlink/sn74lvc1g74.pdf)

The arm clock passes through the 10 kΩ / 1 µF contact filter and two Schmitt stages. A separate two-NAND release witness requires the raw contact to be released while healthy after a fault. A new arm edge sets Q only while all six actual command taps are low and that witness is present. The witness stores button release only. A trip opens the gate path even if PWM or firmware fails to service an interrupt. JCMD inputs pull up through 100 kΩ so full disconnection appears as pair conflicts. With 10 kΩ installed local IN+ pull-downs, their idle voltage is 0.30 V. A brief conflict shorter than actual gate propagation may escape the fault latch. TIM1 generates the complementary PWM and programmed dead time. In the integrated schematic J7 drives the UCC inputs directly, with the conflict monitor connected in parallel. A newly conflicting command can reach those inputs before the trip propagates. Independent pre-emptive command interlocking would require additional carrier logic and a verified commutation delay. [Interlock verification](interlock.txt) · [Pin audit](pin-audit.txt) · [TI quad AND](https://www.ti.com/lit/ds/symlink/sn74lvc08a.pdf) · [TI three-input OR](https://www.ti.com/lit/ds/symlink/sn74lvc1g332.pdf)

## Fault time and energy

| After threshold reaches an additional 10 mV overdrive | Screening allocation |
|---|---:|
| TLV3602 under the installed ramp and loading | 10 ns |
| CD74HC30, ISO7710D | 27 + 25 ns |
| Ground NOR, asynchronous clear to Q-bar, harness/fan-out | 10 + 10 + 15 ns |
| UCC5350 IN− to OUT and bridge extinction after OUT, 33 nF gate candidate | 100 + 1,200 ns |
| Total after overdrive crossing | **1,397 ns** |

TI specifies the comparator maximum of 4.5 ns under a 50 mV overdrive/underdrive step and its stated load and common mode. The 10 ns small-overdrive target needs direct measurement. The CD74HC30 datasheet specifies 27 ns at 4.5 V/50 pF over −55 to +125 °C. Mixed-voltage isolated logic and the harness/fan-out require installed bounds. The 68 Ω / 6.8 Ω comparison without the extra 33 nF gave up to 596.4 ns from KILL_H to outgoing MOS branch below 50 mA at ±14.1 A/54 V, including 100 ns input-to-OUT. With the new 33 nF ±5% gate capacitor, the 31.35 nF, 15 A commutation already gives 903.45 ns from local OUT fall to the last |ID| above 50 mA. The 16 precursor complementary starts with nominal 68 Ω cover both capacitor endpoints and ±15 A. With 34.65 nF and 68.68 Ω / 6.868 Ω the slowest native MOS branch extinguished at 1,137.4 ns after OUT and VGS fell below +0.5 V at 1,197.4 ns. The final gate population moves to 75 Ω / 6.8 Ω, 33 nF gate–source and 1 nF CLAMP–VEE, with programmed 3.388235 µs dead time. Across 64 final ±15 A hot handoffs, the 75.75 Ω / 6.868 Ω model reached a maximum 1,163.96 ns after OUT before channel current dropped below 50 mA (1,158.16 ns in the 3.388 µs subset). With a 2 ns sample allowance, the 1,200 ns post-OUT screen leaves only 34 ns of margin. Die VGS took as long as 1,223.93 ns to fall below +0.5 V. Hard-short current and pre-fault temperature can change the result. A persistent raw command pair conflict has a separate 95 ns allocation through the command gates, clear and fan-out to KILL_H. [TI NAND](https://www.ti.com/lit/ds/symlink/cd74hc30.pdf) · [Driver](https://www.ti.com/lit/ds/symlink/ucc5350.pdf) · [Unaugmented gate case](../clamp/rows/protect68_p_kill_low.csv) · [31.35 nF, 15 A case](../clamp/rows/w017.pulse) · [34.65 nF precursor case](../clamp/rows/c33_l_1_1600_34.65.row) · [Final 75 Ω hot handoffs](../clamp/hot-handoffs.csv)

For an initial 13.19 A, 54 V, 25 mΩ and 1 nH shunt ESL the prospective results are:

| Fault loop L | Sense crossing | Interruption | Current at interruption | Bus energy supplied |
|---:|---:|---:|---:|---:|
| 12 nH | 8 ns | 1,405 ns | 2,045 A | 111.2 mJ |
| 24 nH | 16 ns | 1,413 ns | 1,667 A | 79.1 mJ |
| 40 nH | 26.5 ns | 1,423.5 ns | 1,278 A | 56.8 mJ |
| 200 nH | 131.5 ns | 1,528.5 ns | 387 A | 17.0 mJ |

The 72 corners combine 42/54 V, 25/60 mΩ, six loop inductances from 12 nH through 50 µH and three shunt ESLs. A 1 ns to 0.5 ns grid refinement moved the threshold crossing by ≤0.5 ns. The apparent-current model is the closed-form response of (Rsh + sLsh)/(1 + sτ) driven by the prospective RL current. At 297/417/697/1,147/1,397 ns post-crossing, 6/12/21/27/27 of the 72 corners respectively exceed 730 A. Even a result below 730 A needs the actual junction-temperature, VDS, current and pulse-duration SOA, repetitive limits and bus overshoot evidence. Source energy is split among wiring, shunt, semiconductor and magnetic storage; it cannot be assigned wholesale to the MOSFET. [Native calculation](study.m) · [All 72 corners](fault-corners.csv) · [Latency sensitivity](latency-sensitivity.csv) · [Infineon absolute ratings and SOA](https://www.infineon.com/assets/row/public/documents/24/49/infineon-irlb4030-datasheet-en.pdf)

CB1–CB3 alone hold 2.056 J at 54 V nominal and 2.467 J at +20% capacitance. As an illustration, if independently calibrated current is exactly 47.602 A at threshold, the 54 V/25 mΩ case needs ≥1.390 µH in the complete local fault loop to remain below 100 A for another 1,397 ns; the actual current-at-trigger varies with shunt ESL. A chosen ceiling requires independent SOA justification. Added source inductance also changes switching overshoot and clamp requirements. [Conditional source limits](source-limits.txt)

The detector dividers consume 0.243 W and six comparator channels up to 0.221 W at 5.25 V. Reserve 0.55 W floating and provisionally 0.8 W total detector supply draw with at least 75% conversion efficiency; measure converter idle draw, 3.3 V logic, rail monitors and fixture loads. The three extra shunts add up to 0.980/1.305 W at 8.083/9.327 Arms each under continuous full duty, half under symmetric 50% high-side occupancy. At stall, check each shunt with the actual current vector, duty, contact temperature and Vishay’s 1 W at 70 °C derating.

## Evidence required before motor-bus energization

1. **With the bus discharged**, use isolated sources to inject known signed Kelvin differentials. Prove each channel independently in both directions. Target 26–40 A equivalent pickup per direction with ≤0.5 A measurement uncertainty and adequate margin to the 20 A commanded stop. Interrupt each Kelvin wire, floating power, local rail proof, and connector separately. Inject a bounded nonzero current or signed sense stimulus during a pre-arm continuity proof: a short between a pair of Kelvin sense wires disguises current as zero, and opening both can collapse both threshold nodes and VMON toward the floating supply. Continuous wire-fault detection is unverified. Repeat slow power ramps and held-button faults. Any fault that leaves a driver enabled holds release.
2. **At logic level**, observe all six drivers’ primary IN− pins and TIM1 BKIN. Test the 64 PWM words, each rail fault and restart with the raw button held across a fault and then released. Apply finite, separately generated overlap pulses to each pair with its gate power disconnected; characterize missed pulse widths across both polarities of device ordering. A sustained 200 ns conflict must latch off without MCU assistance, with ≤95 ns to the most distant IN−. Probe loading, rail-dependent propagation and setup/recovery at rearm enter the timing record.
3. **On an energy-limited coupon**, measure each shunt transfer through its actual force and Kelvin lands using a calibrated wideband reference. Fit R and ESL, select C0G for τ ≈ ESL/R, and verify reverse recovery, Coss and DPT current edges in both directions. Require margin between worst measured normal transients and the smallest measured threshold including uncertainty. Inject a ≥10 mV overdrive ramp at the comparator under representative common mode and confirm ≤97 ns to the furthest IN−. Quantify false positives and missed events. Do not mask failures with blanking.
4. **Before higher energy**, measure the complete commutation-loop impedance and prospective short-circuit current including installed local capacitors. Establish a defensible permissible (VDS, ID, t, TJ) envelope and each switch’s current extinction under bounded pulse energy. Bound shunt pulse stress, turn-off VDS overshoot and clamp energy with the measured current. If the upper confidence limit exceeds the SOA or any absolute rating, constrain energy or change the device/bridge architecture before increasing voltage. The present analysis leaves unrestricted full-bus short testing and continuous protected 220 Nm operation unreleased.

Reproduce from this directory using local RunMat 0.7.2:

```sh
runmat --offline check trip_frontend.circuit --json
runmat --offline - < pin_audit.m
runmat --offline - < interlock.m
runmat --offline - < study.m
runmat --offline - < source_limits.m
```
