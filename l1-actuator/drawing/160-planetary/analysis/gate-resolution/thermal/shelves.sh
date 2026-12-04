#!/bin/sh
set -eu
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
energy=${1:?pass bounded role input CSV}
d=$(mktemp -d)
trap 'rm -rf -- "$d"' EXIT
awk -F, 'BEGIN {OFS=","} NR==1{for(i=1;i<=NF;i++) c[$i]=i; h=c["hard_positive_pair_uJ"];q=c["quiet_positive_pair_uJ"];if(!h){h=c["hard_pair_max_uJ"];q=c["quiet_pair_max_uJ"]} if(!c["phase_A"] || !h || !q)exit 3} NR>1{print $(c["phase_A"]),$h,$q}' "$energy" > "$d/bounded-role-input.csv"
cp "$src/candidate-comparison.csv" "$d/"
(cd "$d" && runmat --offline - < "$src/shelf_report.m" > shelf-check.txt)
cp "$d/device-shelves.csv" "$d/shelf-check.txt" "$src/"
