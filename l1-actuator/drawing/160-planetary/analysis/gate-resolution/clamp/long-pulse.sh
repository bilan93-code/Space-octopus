#!/bin/sh
# A hard real current pulse to check controller-on window >6 us at max capacitor.
set -eu
id=$1
src=../switching/wide/$id
out=cases/"${id}_long75"
mkdir -p "$out"
if test -f "$src/method.txt" && test "$(cat "$src/method.txt")" = regularized; then src="$src/regularized"; fi
sed -e 's/width = 6 us, period = 12 us/width = 12 us, period = 20 us/' -e 's/stop = 9.8 us/stop = 14.5 us/' "$src/cell.circuit" >"$out/cell.circuit"
awk '/^RGATE |^RHON / {$4=75.75} /^RFAST |^RHFAST / {$4=6.868} /^LCAPH |^LCAPL / {$4="8n"} /^RCAPH |^RCAPL / {$4=".15"} /^CADDH |^CADDL / {$4="34.65n"} /^CGSH |^CGSL / {$4="13.284n"}{print}' "$src/cell.lib" >"$out/cell.lib"
reader="${RUNMAT_CLAMP_BIN:?}/runmat-clamp-pulse"
if "$reader" "$out" "${id}_long75" >"rows/${id}_long75.pulse" 2>"rows/${id}_long75.pulse-log"; then exit 0; fi
if ! grep -q 'option rshunt' "$out/cell.circuit"; then
sed -i '/simulation switching {/a\        option itl1 = 300\n        option itl4 = 100\n        option method = gear\n        option abstol = 1e-8\n        option vntol = 0.00001\n        option rshunt = 1e8' "$out/cell.circuit"
fi
"$reader" "$out" "${id}_long75" >"rows/${id}_long75.pulse" 2>"rows/${id}_long75.pulse-log"
