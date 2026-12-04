# 90.9 Ω turn-on resistor and local Miller clamp

**The 90.9 Ω / 10 Ω network closes the earlier 82–100 Ω gap at one operating point. It does not qualify the coupon at continuous 220 N·m.** At 11.432 A, +12.6/−1.35 V, the intrinsic quiet gate reaches +0.451 V and the hard-device energy proxy is 338.10 µJ. This clears +0.50 V by 49 mV and the corresponding adverse-transfer 12 kHz hard limit of 349.40 µJ by 11.30 µJ. At 13.1905 A the same circuit reaches +0.553 V. On the slowest rails it gives 427.00 µJ against a 404.70 µJ hard limit. [Full numerical results](results.csv) · [Thermal limits by phase current](../energy/README.md)

## What the smaller interval resolves

The table shows quiet **die** gate peak and hard-switching energy proxy in µJ. Each cell contains results at **11.432 A / 13.1905 A**, representing static torque transfers of 0.75 / 0.65. The bus is 54 V. The clamp is a modeled pre-engaged switch on the quiet gate, with 1 Ω series resistance and 2 nH return unless specified. The 90.9 Ω component is an E96 value. `CRCW120690R9FKEA` is the proposed Vishay 1206, 1%, 100 ppm/K order code for a bench population. The calculation uses nominal resistor values. [Vishay resistance and ordering data](https://www.vishay.com/docs/20035/dcrcwe3.pdf) · [Exact case definitions](cases.csv)

| Conditions | Quiet die maximum (V) | Hard ON + OFF proxy (µJ) |
|---|---:|---:|
| Nominal loops, +12/−1.50 V | −0.464 / −0.413 | 210.04 / 243.49 |
| Long loops, high Cgd, +12/−1.50 V | +0.231 / +0.329 | 343.92 / 398.61 |
| Long, +12.6/−1.35 V | +0.451 / **+0.553** | 338.10 / 392.90 |
| Long, +11.4/−1.65 V | +0.016 / +0.110 | 351.75 / **408.62** |
| Long, +13.2/−1.35 V | **+0.517 / +0.622** | 326.51 / 378.92 |
| Long, +10.8/−1.65 V | −0.056 / +0.036 | 368.73 / **427.00** |
| 1.5 Ω / 15 nH clamp, +13.2/−1.35 V | **+0.593 / +0.701** | 326.53 / 378.86 |
| 0.5 Ω / 2 nH clamp, +13.2/−1.35 V | +0.460 / **+0.563** | 326.55 / 378.93 |
| Warm sensitivity, 0.5 Ω / 2 nH clamp, +13.2/−1.35 V | **+0.568 / +0.675** | 354.00 / **411.06** |

Across the 24 trajectories, the largest quiet-gate voltage at the **package** is −0.567 V and the most negative **intrinsic** quiet-gate excursion is −2.820 V (limit −3.0 V). No package lead trace alone would reveal the positive die rebound in these examples. The largest active and quiet package VDS peaks are 67.79 V and 60.60 V against 80 V. The forced clamp carries up to +0.640/−0.437 A. The model predicts zero forward quiet-channel current at the chosen thresholds, including the 1.20 V warm threshold. The +0.50 V noise-margin screen fails well before this simple channel model conducts. [Direct wave-table extrema](readout.csv) · [Quiet die and package turn-on traces](gate-waveform.svg)

The 12 kHz hard/quiet budgets are 462.16/62.22 µJ at 11.432 A with proven 0.75 transfer and 404.70/52.57 µJ at 13.1905 A with 0.65 transfer. At the intermediate 11.432 A point on the 0.65 envelope they are 349.40/47.04 µJ. See `results.csv` for each corresponding 20 kHz and 12 kHz hard margin. The native hard energy is the shunt-current × low-FET terminal-VDS integral over 9.8 µs, minus `6 µs × Iphase × mean(VDS from 4.8 to 5.2 µs)`, clamped to zero. This reuses the population study's exact subtraction. Quiet-device and rail/clamp dissipation still require separate energy measurements. Indefinite static torque requires validation at every held electrical angle. [Energy release curves](../energy/release-curves.csv) · [Population reference](../population/README.md)

## Scope and reproducibility

This fixed 24-case refinement studies a low-side hard-switch with defined commutating current. Long-loop cases use 65 nH bus, 8 nH common source, 65 nH gate and effective Cgd 1.5 nF, versus 24/3/30 nH and 0.9 nF nominal. Rail stress cases add 350 pF diode junction capacitance and 10 nH Schottky-loop inductance, matching the prior rail investigation. Both ±5% and ±10% positive drive are included, with ±10% negative drive. The warm sensitivity lowers MOS VTO from 1.65 to 1.20 V, increases each modeled terminal resistance from 3.65 to 5.84 mΩ and gate resistance from 2.10 to 2.73 Ω. These are engineering perturbations without a temperature calibration. Fixed assumptions include ideal split rails, scalar gate/commutation parasitics and the already conducting clamp. There is no model here for the interlock, threshold, delay, release, parasitic coupling or failure of a real clamp driver. [Native source generator](generate.m) · [Complementary-polarity tests of the original coupon](../polarity/README.md)

All 24 native trajectories completed with a 1 ns maximum timestep. The unloaded reader takes time-correlated gate, source, drain and clamp-current values from RunMat's preexisting internal wave table. Ten shared observables match the independent RunMat CLI to within 5 × 10⁻¹³ in their stated units. Fourteen cases meet the gate limits and eleven also meet the relevant 12 kHz hard-device-only allowance. Three complete adaptive time histories are provided, including the near-passing case, the crest failing case and the warm tight-clamp case. Run `./run.sh` with locally cached RunMat 0.7.2 sources and Rust dependencies to recreate them. [Verified checks](checks.txt) · [Near-passing trace](waveforms/r03.csv.gz) · [Crest trace](waveforms/r17.csv.gz) · [Warm crest trace](waveforms/r23.csv.gz)

The practical use of this population is an optional resistor position in a separately interlocked dynamic-clamp test. Joint operation requires a physically implemented clamp, measured package-to-die uncertainty or a validated bound, both switch polarities, full energy partition and measurements at the stated rails and temperatures. The routed main board and the existing separate coupon schematic retain their published populations. [Coupon hardware and bench interface](../../round-power/coupon-hardware/README.md)
