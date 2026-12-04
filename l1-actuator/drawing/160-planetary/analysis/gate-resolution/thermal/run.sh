#!/bin/sh
set -eu
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
envfile=${1:?pass the switching candidate current-envelope CSV}
case "$envfile" in /*) ;; *) envfile="$PWD/$envfile";; esac
prefix=${2:-candidate}
t=$(mktemp -d)
trap 'rm -rf -- "$t"' EXIT
old="$src/../../round-thermal"
at="$t/original/project/drawing/160-planetary/analysis/round-thermal"
mkdir -p "$at" "$t/original/project/drawing/160-planetary/electronics"
cp "$old"/round_sheet.m "$old"/route_shoes.m "$old"/pour_sheet.m "$old"/broad-copper.txt "$at/"
cp "$old/../../electronics/controller.circuit.layout" "$t/original/project/drawing/160-planetary/electronics/"
(cd "$at" && printf '%s\n' "d=round_sheet(4,9);save('sheet.mat','d');" | runmat --offline -)
"$src/mesh.sh" "$t/placed.mat"
"$src/mesh.sh" "$t/fine.mat" 3
"$src/mesh.sh" "$t/plated.mat" 4 plated
mkdir "$t/basic" "$t/respaced" "$t/fine" "$t/plated"
cp "$at/sheet.mat" "$t/basic/";cp "$t/placed.mat" "$t/respaced/sheet.mat"
cp "$t/fine.mat" "$t/fine/sheet.mat"
cp "$t/plated.mat" "$t/plated/sheet.mat"
for side in basic respaced fine plated; do
  cp "$old/../../../../analysis/thermal/solve_point.m" "$t/$side/"
  sed '1s/\[r,field,qout\]/[r,field,qout,G,q,b,capheat,rcap]/' "$old/round_point.m" > "$t/$side/round_point.m"
  (cd "$t/$side" && runmat --offline - < "$src/prepare.m")
done
mkdir "$t/input"
(cd "$t/input" && runmat --offline - < "$src/mission_inputs.m" > inputs.txt && runmat --offline - < "$src/command_bounds.m" > command-bounds.txt)
cp "$t/input/"*.csv "$t/input/"*.txt "$src/"
"$src/evaluate.sh" "$t/basic/kernel.mat" "$envfile" bins "$prefix-baseline"
"$src/evaluate.sh" "$t/respaced/kernel.mat" "$envfile" bins "$prefix-placed"
"$src/evaluate.sh" "$t/respaced/kernel.mat" "$envfile" linear "$prefix-interpolated"

"$src/evaluate.sh" "$t/fine/kernel.mat" "$envfile" bins "$prefix-fine"
"$src/evaluate.sh" "$t/plated/kernel.mat" "$envfile" bins "$prefix-plated"
"$src/evaluate.sh" "$t/respaced/kernel.mat" "$envfile" bins "$prefix-4mm-asymmetric"
"$src/evaluate.sh" "$t/fine/kernel.mat" "$envfile" bins "$prefix-3mm-asymmetric"
if [ "$prefix" = 33nF ]; then
  (cd "$src" && runmat --offline - < compare.m > comparison.txt)
  "$src/shelves.sh" "$envfile"
  (cd "$src" && runmat --offline - < commissioning.m > commissioning.txt)
fi
