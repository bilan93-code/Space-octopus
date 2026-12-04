#!/bin/sh
set -eu
cd "$(dirname "$0")"
runmat --offline - < generate.m > generation.txt
target=${CARGO_TARGET_DIR:-"${TMPDIR:-/tmp}/runmat-refinement-target"}
cargo +1.90.0 build --manifest-path ../population/native-readout/Cargo.toml --release --locked --offline --target-dir "$target"
cargo +1.90.0 build --manifest-path waveforms/Cargo.toml --release --locked --offline --target-dir "$target"
"$target/release/runmat-coupon-readout" --header > readout.csv
for dir in runs/r??; do
    if ! runmat check --offline --json "$dir/cell.circuit" > "$dir/control.json"; then
        test -s "$dir/control.json"
    fi
    "$target/release/runmat-coupon-readout" "$dir" > "$dir/readout.csv"
    cat "$dir/readout.csv" >> readout.csv
done
runmat --offline - < summarize.m > checks.txt
trace_dir=$(mktemp -d)
for id in r03 r17 r23; do
    "$target/release/runmat-coupon-waveform" "runs/$id" > "$trace_dir/$id.csv"
    gzip -nc "$trace_dir/$id.csv" > "waveforms/$id.csv.gz"
done
REFINEMENT_TRACE_DIR="$trace_dir" runmat --offline - < plot_wave.m
