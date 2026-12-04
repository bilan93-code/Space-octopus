#!/bin/sh
set -eu
case_dir=$1
reader=${LOCAL_TILE_READER:?set LOCAL_TILE_READER}
if "$reader" "$case_dir" > "$case_dir/wave.csv" 2> "$case_dir/solver.txt"; then
  printf '%s\n' trapezoidal > "$case_dir/method.txt"
elif ! ./regularize.sh "$case_dir"; then
  ./run_matrix.sh "$case_dir"
fi
