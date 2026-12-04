#!/bin/sh
set -eu
cd "$(dirname "$0")"
runmat --offline - < generate.m > generation.txt 2>&1
# Record native convergence errors in JSON so every attempted run is traceable.
for circuit in runs/*/cell.circuit euler/*/cell.circuit; do
    if ! runmat check --offline --json "$circuit" > "${circuit%cell.circuit}result.json"; then
        test -s "${circuit%cell.circuit}result.json"
    fi
done
runmat --offline - < summarize.m > checks.txt
