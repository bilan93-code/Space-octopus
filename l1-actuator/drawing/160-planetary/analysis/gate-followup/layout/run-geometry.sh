#!/bin/sh
set -eu
cd "$(dirname "$0")"
runmat --offline - < generate_geometry_cases.m
for folder in geometry-cases/g*; do
  runmat --offline check "$folder/cell.circuit" --json > "$folder/result.json" || :
  if ! rg -q '"measurements": \[' "$folder/result.json"; then exit 1; fi
done
runmat --offline - < summarize_geometry.m
