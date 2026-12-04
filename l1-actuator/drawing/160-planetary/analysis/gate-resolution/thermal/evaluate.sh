#!/bin/sh
set -eu
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
kernel=${1:?pass kernel MAT};energy=${2:?pass switching current envelope CSV};mode=${3:?bins or linear};tag=${4:?output basename}
w=$(mktemp -d)
trap 'rm -rf -- "$w"' EXIT
cp "$kernel" "$w/kernel.mat";cp "$src/driver-inputs.csv" "$src/torque-inputs.csv" "$w/"
awk -F, 'BEGIN {OFS=","} NR==1{for(i=1;i<=NF;i++) col[$i]=i} NR==1{h=col["hard_positive_pair_uJ"];q=col["quiet_positive_pair_uJ"];if(!h){h=col["hard_pair_max_uJ"];q=col["quiet_pair_max_uJ"]} if(!col["phase_A"] || !h || !q)exit 3} NR>1{print $(col["phase_A"]),$h,$q}' "$energy" > "$w/event-input.csv"
cd "$w"
case "$tag" in
 *-asymmetric) { printf '%s\n' 'asymmetric=1;';cat "$src/prepare_cases.m"; } | runmat --offline - ;;
 *) runmat --offline - < "$src/prepare_cases.m" ;;
esac
case "$mode" in
 bins) { printf '%s\n' 'use_bins=1;';cat "$src/build_loads.m"; } | runmat --offline - ;;
 linear) runmat --offline - < "$src/build_loads.m" ;;
 *) exit 2 ;;
esac
case "$tag" in
 *-plated) sed 's/shR=8;/shR=25;/' "$src/spatial.m" | runmat --offline - > "$w/result.txt" ;;
 *) runmat --offline - < "$src/spatial.m" > "$w/result.txt" ;;
esac
cp study.csv "$src/$tag.csv";cp "$w/result.txt" "$src/$tag.txt"

case "$tag" in
  33nF-placed|33nF-fine|*-asymmetric) awk -F, 'BEGIN{OFS=","} NR>1{print $10,$11}' "$src/../carrier-power/copper-insert/power-paths.csv" > rpaths.csv;runmat --offline - < "$src/carrier_trace.m";cp routed-heat.csv "$src/$tag-traces.csv";runmat --offline - < "$src/setpoint.m";cp setpoint.csv "$src/$tag-setpoint.csv" ;;
esac

if [ "$tag" = 33nF-placed ]; then
  runmat --offline - < "$src/cold.m"
  cp cold.csv "$src/33nF-cold.csv"
fi
