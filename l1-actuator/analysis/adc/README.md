# Three-shunt timing study

The RunMat model uses a center-aligned 20 kHz carrier with one simultaneous sample in the middle of the all-low zero vector. It sweeps both torque directions, 360 electrical angles, three bus voltages, two resistance/inductance/flux corners and speeds of −1, 0 and +1 rpm. The current is the 15.242 A peak needed for 220 N·m with the assumed 120:1 reduction and 75% torque transfer. [Model](sample_window.m) · [Results](results.txt)

At full rated torque the smallest all-low window is 22.134 µs, leaving at least 10.317 µs for switching and current-sense settling before a 1.0 µs aperture with ±0.25 µs trigger uncertainty. At the original 90% voltage command limit, that window contracts to 2.500 µs and leaves only 0.500 µs. A successful steady-state sample therefore leaves open the recovery, reversal and saturation cases.

For commissioning, measure the earliest time that all three channels meet the 5 mV shunt-referred residual error throughout the aperture. Limit voltage commands to the measured aperture budget or validate sample reconstruction over the full current and duty envelope. For example, 5 µs measured time to valid signal yields a **54%** voltage-spread limit under the assumed trigger timing. The current RunMat FOC reference applies this provisional 54% cap. Verify the protection path where low-side shunts do not observe current. Qualify synchronized ADC1, ADC2 and ADC3 injected acquisition with the brake telemetry scheduled outside the three-phase sample. [Bench procedure](../../verification/gate-and-sense.md)

Run from the project root using `runmat --offline - < analysis/adc/sample_window.m`.
