#!/bin/sh
# Shell invokes only RunMat for circuit solving and numerical work.
set -eu
cd "$(dirname "$0")"
runmat --offline generate_cases.m
for study in generated/*; do
    # Failed engineering assertions are intentionally recorded. The numerical
    # postprocessor requires a completed set of measurements from every case.
    runmat check "$study/cell.circuit" --json > "$study/results.json" || :
done
runmat check cell.circuit --json > nominal.json || :
runmat --offline summarize.m > numerical-checks.txt
runmat --offline fault_delay.m
runmat --offline plot_waveform.m
