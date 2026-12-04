# Package waveforms from the original electrical sweep

The reader solves the original 217 circuit/library pairs with RunMat 0.7.2 and then reads the solver's stored internal voltages and inductor currents. Measurements add no components, stamp no equations and create no extra electrical nodes. The same RunMat schematic compiler, elaborator, study runner, netlist emitter, model resolver, default simulator options and adaptive integration that supply the original CLI measurements are used here. Every original case and its independent CLI result are included. [Circuit manifest](inputs/cases.csv) · [Reader source](readout.rs) · [Independent CLI control reports](cli-controls)

All 217 original studies converged. The ten original scalar controls per circuit agree with the CLI JSON to within 5.12 × 10⁻¹³ in the reported units. Among all 217 study points, 19 package peak voltages and 57 intrinsic peak voltages exceed +0.50 V. In 43 cases the package passed while the intrinsic gate failed, and in five cases the intrinsic gate passed while the package failed. These counts describe the selected design sweep, which includes deliberate faults and variations. They are not occurrence probabilities. Across the 75 cases with an added clamp, maximum absolute clamp current was 0.60043 A. [Numerical control audit](audit.txt) · [Per-case comparison](cli-control-comparison.csv)

Each `readout.csv` row corresponds to one case ID. The package extrema use native solution samples from 0.18 through 9.8 µs. Quiet and active gate measurements are `GHPIN−SW` and `GLPIN−SEXT`. The quiet transistor's drain voltage is `DH−SW`. The original internal quiet gate uses `GHI−SHI` and the active terminal drain voltage is `SW−SEXT`. The original circuit's scalar measurements retain their declared limits and time windows. Extrema in different columns can occur at different times. [Complete waveform summary](readout.csv)

The local clamp applies in the indicated sensitivity cases. Positive `clamp_max_A` flows from the quiet gate through `RLOCAL`, then through `LLOCAL` toward the local negative rail. A negative value represents current flowing from the rail toward the gate. The solver's existing `i(xu1.llocal)` was checked against the simultaneous resistor drop `(GHPIN−CCLAMP)/RLOCAL`, with tolerance 10 µA at every analyzed time point. Both columns are `NaN` when the branch is absent. This measures the idealized clamp branch, including its assigned series impedance.

The extra positive quiet-channel peak column evaluates RunMat's level-1 forward channel law from the simultaneous intrinsic voltages. It uses the library's exact `VTO=1.65 V`, `KP=465 A/V²`, unity W/L and zero lambda. It excludes numerical gmin, reverse conduction, body diode and displacement current. The manufacturer's device-level transfer spread and temperature remain separate uncertainties. [Device model audit](../../device/README.md)

From this directory, the following commands rebuild the reader, solve the stored inputs, and compare the electrical scalar controls with the independent native CLI JSON. Cargo uses the locked dependencies from the local cache and source checkout at `/workspace/runmat`, pinned to `v0.7.2`, commit `60965cf6da2a711ffe8008d45ff59d9ddc99695a`. This workspace's initial build populated an isolated Cargo registry at `/tmp/round-readout-cargo`. A separately provisioned machine needs these Cargo.lock dependencies cached and the local RunMat checkout at the path in Cargo.toml. The normal replay runs offline.

```sh
CARGO_HOME=/tmp/round-readout-cargo CARGO_TARGET_DIR=/tmp/l1-controls-route/local-router/target ./check.sh
{ cat audit.m; printf '%s\n' "audit_native('cli-controls');"; } | runmat --offline -
```

[Offline build and run script](check.sh) · [Native audit](audit.m) · [Control discrepancies](cli-control-comparison.csv) · [RunMat native study interface](https://github.com/runmat-org/runmat/blob/v0.7.2/crates/runmat-circuit-spice/src/study.rs)
