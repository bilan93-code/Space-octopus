# Digital verification of the actuator and brake

Local RunMat 0.7.2 completed all ten scripts on 3 December 2026. The inputs were synthetic or modeled. Physical evidence for continuous ±220 N·m at the joint, including zero speed, is still outstanding.

| Verification | Cases | Result |
|---|---|---|
| Field-oriented control reference | 32 encoder positions × 2 encoder directions, plus startup, current slew, duty saturation, overcurrent, bus and sensor faults, latch and rearm | All 64 angle vectors recovered 0 A on the d axis and 8 A on the q axis within 10⁻⁸ A. |
| Current-loop plant | 48 combinations of resistance, inductance, supply voltage, speed and flux, each with a torque reversal | The original unslewed reference gave 0.1435 A late-window error at the original 90% span. The updated 54% span with a 200 A/s slew gave <0.001 A late-window error and 15.272 A maximum current-vector magnitude in the averaged plant. [ADC timing](../analysis/adc/README.md) |
| Brake sequencing | Complete release and park cycle, 9 injected fault vectors with latch checks, deadline and persistent-pull cases, and 1 malformed input | A dropped sample delayed pull confirmation to 230 ms. Motion required 100 ms of consecutive hold proof. The 250 ms pull timeout took precedence over late proof. The revised sequence keeps motion inhibited during cold current decay, rejects persistent pull-band current and enforces a separate 1.70 s reduced-current proof deadline. |
| Powered-hold acceptance scoring | One nominal synthetic data set of 12 electrical angles in both torque directions, plus 7 rejection fixtures | Accepted all 24 nominal observations together. Rejected inadequate torque margin, excessive hotspot temperature, missing angular coverage, a hardware fault, short soak, nonfinite data and a missing row. |
| Brake winding, drive, cutoff and witnesses | Two coil current settings, two magnetic operating gaps and the thermal cutoff and witness calculations | Nominal mean chopper currents were 0.600 A and 1.595 A. The model gave 18.25 J at 2 A. Modeled endpoint separation was at least 0.240 mm. |
| Mechanical and emergency brake loads | 3 shaft torque cases. Separate stop model with 3 inertias × 5 brake-onset delays | At 115.112 kg·m², 1 rpm and 50 ms onset, the stop model predicted 1.639° of travel and 6.926 J of brake heat. It assumes 220 N·m of driving load and 330 N·m of sliding brake torque. Both onset and sliding torque require measurement. |

### Reproduce from the project root

```sh
(cd models && runmat --offline test_foc.m && runmat --offline test_brake_sequence.m)
runmat --offline - < models/drive.m
(cd verification && runmat --offline test_score_hold.m)
(cd brake && runmat --offline checks.m && runmat --offline thermal-cutoff.m)
(cd brake-mechanical && runmat --offline custom_brake.m && runmat --offline load_path.m && runmat --offline power_loss.m)
(cd brake-mechanical/cad && runmat --offline witness_calibration.m)
```

The stdin command avoids a 64 MiB executable-package limit encountered with the drive model's filename entry point. Its output matched the run of an identical standalone copy.

### Hardware release

Commission target firmware on a restrained fixture. Establish electrical zero across power cycles, phase-current sampling at every required duty cycle, gate-voltage and fault-energy margins, independent inhibit operation, and regenerative bus protection. Measure powered ±220 N·m through thermal equilibrium and at 1 rpm. Separately prove passive holding torque, hot and cold pickup, current decay, load transfer, and emergency stopping energy and displacement. Flight release also requires mission-specific environmental, lifetime and radiation evidence. [Commissioning protocol](TEST-PROTOCOL.md) · [Gate and sense tests](gate-and-sense.md) · [Flight evidence](flight-evidence.md)
