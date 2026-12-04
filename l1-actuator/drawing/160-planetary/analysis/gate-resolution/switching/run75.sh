#!/bin/sh
# Generate all 952 physical-case results and 30 numerical controls using RunMat 0.7.2.
set -eu
cd "$(dirname "$0")"
if [ "${1:-}" = "--summary" ]; then
    ./numerics75_metadata.sh
    runmat --offline - < summarize75.m
    exit
fi
if [ "$#" -gt 0 ]; then
    echo "usage: $0 [--summary]" >&2
    exit 2
fi
if [ -z "${LOCAL_TILE_READER:-}" ]; then
    builddir=${CARGO_TARGET_DIR:-${TMPDIR:-/tmp}/runmat-gate-resolution}
    cargo +1.90.0 build --manifest-path reader/Cargo.toml --release --locked --offline --target-dir "$builddir"
    LOCAL_TILE_READER="$builddir/release/runmat-local-tile-readout"
    export LOCAL_TILE_READER
fi
export TILE_CHUNK=0
runmat --offline - < final75.m
runmat --offline - < rail75.m
for family in operating layout_grid component_grid energy_grid zero_grid rail_corner; do
    find "r75-$family" -mindepth 1 -maxdepth 1 -type d -name 's[0-9][0-9][0-9]' -print0 |
        xargs -0 -r -n 1 -P "${TILE_JOBS:-2}" ./run_selected.sh
done
./collect75.sh
./convergence75.sh
./numerics75_metadata.sh
runmat --offline - < summarize75.m
