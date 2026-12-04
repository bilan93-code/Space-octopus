# Signal geometry and return references

The motor driver senses each 10 mΩ two-terminal shunt through two dedicated zero-ohm links. Each top-side pickoff starts on the inner half of its individual land, 1.52–1.83 mm from its link input. These connections separate the sense signal from the external current conductors. The six resulting signal nets follow different paths to U1.

The native geometry audit reads physical tracks from the actual layout. It sums the planar trace lengths, counts through vias and computes the worst nearest-centerline separation of each polarity pair projected onto XY. It samples each segment at ≤0.10 mm intervals and computes exact point-to-segment distance to all traces of the other polarity. The printed upper bound includes 0.0501 mm for sampling. This is a geometric measure including any signal branches. Via barrel length and the cross-layer component of conductor spacing are additional. [RunMat geometry audit](audit_kelvin.m) · [Measured routes](kelvin-geometry.txt)

The final U sense conductors measure 18.57 and 63.04 mm, a 44.47 mm difference. Their worst nearest-centerline separation is 14.56–14.61 mm. Experiments on a working copy reduced separation but split the VBUS pour or conflicted with other tracks after the last connections were made. The released review retains the connected 63.04 mm negative leg. A long negative leg can pick up fast common-mode transitions differently from its positive leg, including through capacitive coupling to phase copper. The first-article measurement needs the actual board, motor/controller harness and gate drive configuration. Compare each CSA's differential input, output and sampled ADC value against an independent calibrated current probe during steep phase transitions and regenerative operation. Record settling after blanking and the earliest reliable ADC aperture. Validate the operating current and protection threshold using those errors and temperatures.

The native diagnostic runs a separate copy of the exact layout with explicit return-path checks on 27 sense, gate-drive, PWM, SPI and protection nets. The added rules use a 0.50 mm gap criterion. RunMat samples track centerlines every 0.10 mm on available adjacent layers carrying a pour. Its findings identify spatial breaks in the reference available to individual track segments. An isolated long gap in In2.Cu VBUS also needs examination of the physically relevant ground/capacitor return. The production-rule check passes. The added reference-gap rules identify 40 locations on 21 of the 27 inspected nets. The longest gaps are 5.48 mm on OC_LO and 4.30 mm on DRV_WL, both on In3.Cu over In2.Cu. [RunMat isolated-copy generator](return_probe.m) · [Native reference-gap results](return-path-results.txt)

From this directory, the board geometry audit can be run on the frozen design as follows.

```sh
script=$(mktemp --suffix=.m)
printf '%s\n' "audit_kelvin('../../electronics/controller.circuit.layout');" > "$script"
cat audit_kelvin.m >> "$script"
runmat --offline "$script"
```

For the supplemental test, create a scratch directory with the matching controller circuit and libraries. Generate its layout using `return_probe('../../electronics/controller.circuit.layout','/path/to/scratch/controller.circuit.layout')`, then run `runmat --offline check --json /path/to/scratch/controller.circuit.layout`. The process leaves the release constraints and source unchanged.
