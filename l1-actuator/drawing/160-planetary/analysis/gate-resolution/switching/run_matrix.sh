#!/bin/sh
# Keep the original result and the exact numerical fallback used for any startup underflow.
set -eu
case_dir=$1
reader=${LOCAL_TILE_READER:?set LOCAL_TILE_READER to the native RunMat waveform reader}
if "$reader" "$case_dir" > "$case_dir/wave.csv" 2> "$case_dir/solver.txt"; then
    printf '%s\n' trapezoidal > "$case_dir/method.txt"
    exit 0
fi
for setting in trap025 trap2 gear1 gear2 euler2; do
  case "$setting" in trap025) dt=0.25; method=trap;; trap2) dt=2; method=trap;; gear1) dt=1; method=gear;; gear2) dt=2; method=gear;; euler2) dt=2; method=euler;; esac
  retry="$case_dir/$setting"
  mkdir -p "$retry"
  cp "$case_dir/cell.lib" "$retry/cell.lib"
  sed -E "s/step = [0-9.]+ ns/step = $dt ns/g" "$case_dir/cell.circuit" > "$retry/cell.circuit"
  if test "$method" != trap; then sed -i "/simulation switching {/a\\        option method = $method\n        option itl4 = 100" "$retry/cell.circuit"; fi
  if "$reader" "$retry" > "$retry/wave.csv" 2> "$retry/solver.txt"; then
    sed "s/^$setting,/${case_dir##*/},/" "$retry/wave.csv" > "$case_dir/wave.csv"
    printf '%s\n' "$setting" > "$case_dir/method.txt"
    exit 0
  fi
done
printf '%s\n' failed > "$case_dir/method.txt"
