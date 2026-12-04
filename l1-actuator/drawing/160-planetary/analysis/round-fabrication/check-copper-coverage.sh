#!/bin/sh
set -eu
# Inputs are the frozen RunMat 0.7.2 artwork. The first argument is an output directory.
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
dest=${1:-"$here"}
mkdir -p "$dest"
export COPPER_AUDIT_RESULT=$(CDPATH= cd -- "$dest" && pwd)
export COPPER_AUDIT_EXPORT=$(CDPATH= cd -- "$here/../../electronics/review-exports" && pwd)
scratch=$(mktemp -d)
export COPPER_AUDIT_COMPARISON="$scratch/intermediate"
mkdir -p "$COPPER_AUDIT_COMPARISON"
# A prebuilt dependency directory may be supplied. Otherwise build the native
# circuit kernel from the v0.7.2 source checkout in a persistent Cargo target.
if [ -n "${RUNMAT_CIRCUIT_DEPS:-}" ]; then
    deps="$RUNMAT_CIRCUIT_DEPS"
else
    src=${RUNMAT_SOURCE:-/workspace/runmat}
    target=${CARGO_TARGET_DIR:-"$src/target"}
    cargo +1.90.0 build --locked --release --manifest-path "$src/Cargo.toml" --target-dir "$target" -p runmat-circuit
    deps="$target/release/deps"
fi
set -- "$deps"/librunmat_circuit-*.rlib
test "$#" -eq 1 && test -f "$1"
rustc +1.90.0 --edition=2021 -O -L "dependency=$deps" --extern "runmat_circuit=$1" "$here/copper_coverage.rs" -o "$scratch/coverage"
"$scratch/coverage" "$COPPER_AUDIT_EXPORT" "$COPPER_AUDIT_COMPARISON" 800 125
"$scratch/coverage" "$COPPER_AUDIT_EXPORT" "$COPPER_AUDIT_RESULT" 1600 40
{
    cat "$here/audit_copper_coverage.m"
    printf '%s\n' "audit_copper_coverage(getenv('COPPER_AUDIT_RESULT'),getenv('COPPER_AUDIT_COMPARISON'),getenv('COPPER_AUDIT_EXPORT'));"
} | runmat --offline - > "$COPPER_AUDIT_RESULT/copper-coverage-checks.txt"
cat "$COPPER_AUDIT_RESULT/copper-coverage-checks.txt"
