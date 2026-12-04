#!/bin/sh
set -eu
cd "$(dirname "$0")"
runmat --offline - < generate.m
root=/tmp/l1-round-complement
while IFS= read -r label; do
    (cd "$root/$label" && runmat check --offline --json cell.circuit > result.json)
done < "$root/list.txt"
runmat --offline - < summarize.m > results.txt
runmat --offline - < pulse_minimum.m
while IFS= read -r label; do
    (cd "$root/$label" && runmat check --offline --json cell.circuit > result.json)
done < "$root/pulse-list.txt"
runmat --offline - < pulse_results.m
