#!/bin/sh
set -eu
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
old="$src/../../round-thermal"
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
work="$stage/project/drawing/160-planetary/analysis/round-thermal"
mkdir -p "$work" "$stage/project/drawing/160-planetary/electronics"
if [ "$#" -gt 0 ]; then
    cp "$1" "$work/sheet.mat"
else
    cp "$old"/round_sheet.m "$old"/route_shoes.m "$old"/pour_sheet.m "$old"/broad-copper.txt "$work/"
    cp "$old/../../electronics/controller.circuit.layout" "$stage/project/drawing/160-planetary/electronics/"
    (cd "$work" && printf '%s\n' "d=round_sheet(4,9); save('sheet.mat','d');" | runmat --offline -)
fi
mkdir "$stage/numeric"
cd "$stage/numeric"
mv "$work/sheet.mat" .
cp "$old/event-energies.csv" "$old/../../../../analysis/thermal/solve_point.m" "$src"/edge_inputs.m .
# Same validated native solve, exposing existing matrices for the six-source Jacobian.
# Charge the candidate driver an explicit 0.50 W of extra local dissipation.
sed -e '1s/\[r,field,qout\]/[r,field,qout,G,q,b,capheat,rcap]/' \
    -e '/^M=G-diag(b);/i q(16)=q(16)+0.50;' "$old/round_point.m" > round_point.m
rg -q 'qout,G,q,b,capheat,rcap' round_point.m
rg -Fq 'q(16)=q(16)+0.50;' round_point.m
runmat --offline - < "$src/common_envelope.m" > "$stage/common.txt"
runmat --offline - < "$src/direct_release.m" > "$stage/release-validation.txt"
runmat --offline - < "$src/verify_response.m" > "$stage/positivity.txt"
sed 's/angles=0:2:358/angles=[0 180]/' "$src/budget.m" | runmat --offline - > "$stage/crest.txt"
cp summary.csv "$src/crest-threshold.csv"
runmat --offline - < "$src/export_curves.m" > "$stage/coupon-comparison.txt"
runmat --offline - < "$src/published_angles.m"
cp "$stage/coupon-comparison.txt" published-angle-device.csv "$stage/release-validation.txt" release-validation.csv "$stage/common.txt" common-envelope.csv instrument-example.csv release-curves.csv "$stage/positivity.txt" "$src/"
runmat --offline - < "$src/batched_verification.m" > "$stage/batched.txt"
printf '%s\n' "v=readmatrix('batched.csv');iv=v(2:2:end,1:8);writematrix(iv,'interval-verification.csv');" | runmat --offline -
cp batched.csv interval-verification.csv "$stage/batched.txt" "$src/"
runmat --offline - < "$src/sensitivity_sweep.m" > "$stage/sensitivity.txt"
runmat --offline - < "$src/validate_thresholds.m" > "$stage/report.txt"
cp angle-device.csv active-constraints.csv sweep-summary.csv summary.csv "$stage/report.txt" "$stage/sensitivity.txt" "$src/"
if [ "${ENERGY_COARSE_CHECK:-0}" = 1 ]; then
    cp "$src/interval_inputs.m" .
    { printf '%s\n' 'interval_step=30;'; cat "$src/intervals.m"; } | runmat --offline - > "$stage/coarse-validation.txt"
    cp "$stage/coarse-validation.txt" "$src/"
fi
