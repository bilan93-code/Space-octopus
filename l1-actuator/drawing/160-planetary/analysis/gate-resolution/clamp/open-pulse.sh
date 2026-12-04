#!/bin/sh
# Each passive open-fault case keeps the same lead and model as its donor.
# The large end resistance models an open integrated sink.
set -eu
id=$1
ron=${2:-68}
suffix=_open
if test "$ron" != 68; then suffix="_open_R$ron"; fi
reader=${RUNMAT_CLAMP_BIN:?path to the three release binaries}/runmat-clamp-pulse
src=../switching/wide/$id
out=cases/"${id}${suffix}"
mkdir -p "$out"
if test -f "$src/method.txt" && test "$(cat "$src/method.txt")" = regularized; then src="$src/regularized"; fi
cp "$src/cell.circuit" "$out/cell.circuit"
sed -E 's/^(RLOCAL [^ ]+ [^ ]+) [0-9.]+$/\1 100meg/' "$src/cell.lib" >"$out/cell.lib"
if test "$ron" != 68; then
  awk -v r="$ron" '/^RGATE |^RHON / {$4=sprintf("%.6f",r*0.99)} {print}' "$out/cell.lib" >"$out/adjusted.lib"
  mv "$out/adjusted.lib" "$out/cell.lib"
fi
if "$reader" "$out" "${id}${suffix}" >"rows/${id}${suffix}.pulse" 2>"rows/${id}${suffix}.pulse-log"; then exit 0; fi
if ! grep -q 'option rshunt' "$out/cell.circuit"; then
sed '/simulation switching {/a\        option itl1 = 300\n        option itl4 = 100\n        option method = gear\n        option abstol = 1e-8\n        option vntol = 0.00001\n        option rshunt = 1e8' "$src/cell.circuit" >"$out/cell.circuit"
fi
"$reader" "$out" "${id}${suffix}" >"rows/${id}${suffix}.pulse" 2>"rows/${id}${suffix}.pulse-log"
