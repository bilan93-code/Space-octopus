#!/bin/sh
set -eu
reader=${LOCAL_TILE_READER:?set LOCAL_TILE_READER}
mkdir -p r75-numerics
"$reader" --header > 75-numerics.csv
for example in operating/s011 operating/s042 operating/s043 operating/s151 operating/s152 operating/s154 operating/s219 operating/s220 layout_grid/s079 component_grid/s023; do
  name=$(printf '%s' "$example" | tr / -)
  for setting in trap05 trap2 regularized; do
   base="r75-$example"; dest="r75-numerics/$name-$setting";mkdir -p "$dest";cp "$base/cell.lib" "$dest/cell.lib"
   case "$setting" in
      trap05) sed -E 's/step = [0-9.]+ ns/step = 0.5 ns/g' "$base/cell.circuit" > "$dest/cell.circuit";;
      trap2) sed -E 's/step = [0-9.]+ ns/step = 2 ns/g' "$base/cell.circuit" > "$dest/cell.circuit";;
      regularized) sed '/simulation switching {/a\        option itl1 = 300\n        option itl4 = 100\n        option method = gear\n        option abstol = 1e-8\n        option vntol = 0.00001\n        option rshunt = 1e8' "$base/cell.circuit" > "$dest/cell.circuit";;
   esac
   if "$reader" "$dest" > "$dest/wave.csv" 2> "$dest/solver.txt"; then cat "$dest/wave.csv" >> 75-numerics.csv; fi
  done
done
