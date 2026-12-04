#!/bin/sh
# Replay the current released comparator, switch, package and passive models.
set -eu
cd "$(dirname "$0")"
mkdir -p rows cases waveforms
if test -z "${CARGO_HOME:-}" && test -d /tmp/round-readout-cargo; then
    export CARGO_HOME=/tmp/round-readout-cargo
fi
if test -z "${CARGO_TARGET_DIR:-}"; then export CARGO_TARGET_DIR=/tmp/l1-clamp-target; fi
cargo +1.90.0 build --release --offline --locked
export RUNMAT_CLAMP_BIN="$CARGO_TARGET_DIR/release"
cut -d, -f1 cases.csv | grep '_R75_C8' | while IFS= read -r id; do
    "$RUNMAT_CLAMP_BIN/runmat-clamp-study" "$id" >"rows/$id.row"
    case "$id" in
        *3388p235*|*_3300_*R75*) "$RUNMAT_CLAMP_BIN/runmat-clamp-wave" "$id" >"rows/$id.pins";;
        *) RUNMAT_SUMMARY_ONLY=1 "$RUNMAT_CLAMP_BIN/runmat-clamp-wave" "$id" >"rows/$id.pins";;
    esac
done
for id in w017 w018 w019 w020 w021 w022 w023 w024; do
    src=../switching/wide/$id
    if test -f "$src/method.txt" && test "$(cat "$src/method.txt")" = regularized; then src="$src/regularized"; fi
    "$RUNMAT_CLAMP_BIN/runmat-clamp-pulse" "$src" "$id" >"rows/$id.pulse"
    for resistor in 68 71.5 75; do ./open-pulse.sh "$id" "$resistor"; done
    ./long-pulse.sh "$id"
done
runmat --offline - < deadtime_bound.m > deadtime-bound.csv
./tables.sh
