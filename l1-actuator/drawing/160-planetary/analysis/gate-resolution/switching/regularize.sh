#!/bin/sh
# Last numerical fallback. 100 megohm paths (≤0.55 µA per node), 10 nA
# absolute Newton current tolerance and 10 µV voltage tolerance. Documented
# comparisons against solved unregularized currents are part of the study.
set -eu
case_dir=$1
reader=${LOCAL_TILE_READER:?set LOCAL_TILE_READER}
r="$case_dir/regularized";mkdir -p "$r";cp "$case_dir/cell.lib" "$r/cell.lib"
sed '/simulation switching {/a\        option itl1 = 300\n        option itl4 = 100\n        option method = gear\n        option abstol = 1e-8\n        option vntol = 0.00001\n        option rshunt = 1e8' "$case_dir/cell.circuit" > "$r/cell.circuit"
if "$reader" "$r" > "$r/wave.csv" 2> "$r/solver.txt"; then
  if test ! -s "$case_dir/wave.csv"; then sed "s/^regularized,/${case_dir##*/},/" "$r/wave.csv" > "$case_dir/wave.csv"; printf '%s\n' regularized > "$case_dir/method.txt"; fi
else
  exit 1
fi
