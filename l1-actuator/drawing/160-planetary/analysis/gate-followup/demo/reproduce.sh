#!/bin/sh
set -eu
cd "$(dirname "$0")"
runmat --offline - < generate_demo.m
for f in cases/*/cell.circuit; do
    runmat --offline check "$f" --json > "${f%/*}/result.json"
done
runmat --offline - < summarize.m
runmat --offline - < check_bus.m > reference-bus.txt
