#!/bin/sh
set -eu
cd "$(dirname "$0")"
run_model() { runmat --offline - < "$1"; }
solve() {
    for case_path in "$1"/*; do
        # Out-of-tolerance native measurements are retained in the report.
        runmat check "$case_path/cell.circuit" --json > "$case_path/result.json" || :
    done
}
run_model generate_switching.m
solve cases
run_model generate_population.m
solve population
run_model generate_coupon.m
solve coupon
run_model generate_railclamp.m
solve railclamp
run_model generate_coupon_corners.m
solve coupon-corners
run_model generate_bias.m
solve bias
run_model generate_bridge.m
solve bridge
run_model summarize_switching.m > switching-verification.txt
run_model bridge.m > bridge-check.txt
run_model coupon_summary.m > coupon-check.txt
./verify-copper.sh > artwork-check.txt
run_model copper.m > copper-check.txt
run_model coupling.m > coupling-check.txt
