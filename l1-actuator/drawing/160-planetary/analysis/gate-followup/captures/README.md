# Reviewing an actual double-pulse capture

Use one synchronized acquisition of one switching direction. Label the transistor undergoing hard switching as active and the previously off transistor as quiet. For the other direction, exchange device roles and preserve the physical sign convention. Deskew channels first. Keep native instrument captures, calibration, bandwidth, sampling rate, probe model and point of contact alongside the CSV. This directory contains a synthetic self-test. A physical measurement has yet to be provided. [Uncertainty and matched-control test](../measurement/README.md)

The first line must be the following literal header. Time is in seconds and current is positive into each transistor drain. Voltage probes attach at the package leads, referenced to that device's own source. The optional interpretation of the signed phase-current direction must be recorded with the fixture schematic. All eight columns are required.

```text
t_s,gate_active_V,gate_quiet_V,vds_active_V,vds_quiet_V,id_active_A,id_quiet_A,phase_A
```

Specify the start and end times of the active turn-on and turn-off integration windows in a two-row matrix in seconds. The quiet device must be commanded off through both windows. The trace must extend on both sides beyond the applied timing bounds. Define the same energy convention in the thermal worksheet and reference acquisition. Each edge window must cover the whole attributed transition, including recovery and ringing. Include an independent check of both fully on/off dwell levels and full-cycle absolute maxima. Numerically integrating the full 6 µs pulse from an older simulated deck gives a different quantity.

Supply calibrated, absolute worst-case errors from the actual setup. A smaller uncertainty bound than the measurement establishes makes the output unusable.

| RunMat field | Meaning |
|---|---|
| `gate_V`, `drain_V` | Absolute differential error bounds in volts, including gain, offset, common-mode pickup, reference inductance and usable bandwidth under the tested edge. Use bounds covering both probes. |
| `current_A` | Absolute current error bound in amperes for either device. Include gain, offset, insertion effects, aliasing and bandwidth over the event. |
| `skew_s`, `slew_A_s` | Maximum residual time alignment error and a conservative bound on actual drain-current slew after validating instrument response. Their product contributes to current uncertainty. |
| `boundary_s`, `max_dt_s` | Uncertainty in the manually chosen integration boundaries and largest permitted sample interval in seconds. Confirm analog resolution, probe response and absence of clipping independently. |

From this directory call `r=review_capture(capture_path,windows,cal)` with a CSV path, window matrix and a structure containing the seven fields. For example, set `cal.gate_V` to the measured error from the common-mode and differential calibration. Retest any window or signal whose uncertainty interval crosses a limit. The calculation reports the signed terminal energy for *both* MOSFETs on both edges from the exact integral of the product of piecewise-linear traces, and a conservative error allowance under the supplied bounds. It also checks the specified windows against +0.50 V off-gate, −3/+14 V gate and 80 V drain screens. A within-limits pin result supplies one piece of evidence. Apply the matched hard-off current control, current-protection/thermal budgets, and measured pulse timing separately. Use the same duty and electrical angle when comparing with the energy table. Report signed results for diagnosis. Give a negative terminal-energy measurement no cooling credit without a validated energy-return and loss model. [Per-device thermal budget](../energy/README.md)

Run the synthetic regression using the same offline CLI:

```sh
{ cat review_capture.m; cat selftest.m; } | runmat --offline -
```

The regression checks signed energy against a closed-form integral, fractional-sample boundaries, a negative quiet-device energy and rejection after uncertainty is added. [Numerical test output](selftest.txt)
