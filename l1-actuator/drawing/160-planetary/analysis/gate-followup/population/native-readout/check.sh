#!/bin/sh
set -eu
cd "$(dirname "$0")"
target=${CARGO_TARGET_DIR:-"${TMPDIR:-/tmp}/runmat-coupon-readout-target"}
cargo +1.90.0 build --release --locked --offline --target-dir "$target"
bin="$target/release/runmat-coupon-readout"
tmp=$(mktemp -d)
export COUPON_READOUT_BINARY="$bin"
export COUPON_READOUT_OUTPUT="$tmp"
printf '%s\n' inputs/c[0-9][0-9][0-9] | xargs -P "${COUPON_WORKERS:-3}" -I {} sh -c '"$COUPON_READOUT_BINARY" "$1" > "$COUPON_READOUT_OUTPUT/${1##*/}.csv"' sh {}
"$bin" --header > "$tmp/all.csv"
cat "$tmp"/c[0-9][0-9][0-9].csv >> "$tmp/all.csv"
test "$(wc -l < "$tmp/all.csv")" -eq 218
cp "$tmp/all.csv" readout.csv
