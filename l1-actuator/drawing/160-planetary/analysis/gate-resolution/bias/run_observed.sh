#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
export stage
files=(../clamp/waveforms/*_R75_C8L*.csv ../clamp/waveforms/*_open_R75.csv)
(("${#files[@]}">=40))
printf '%s\0' "${files[@]##*/}" | xargs -0 -P "${RAIL_JOBS:-3}" -n 1 bash -c '
  case "$1" in *[!a-zA-Z0-9_.-]*) exit 2;; esac
  printf "analyze_rail_history('\''%s'\'','\''%s/d-%s'\'','\''%s/m-%s'\'');\n" "$1" "$stage" "$1" "$stage" "$1" | runmat --offline - > "$stage/log-$1"
  test "$(wc -l < "$stage/d-$1")" -eq 9
  test "$(wc -l < "$stage/m-$1")" -eq 9
' _
for prefix in d m; do
  awk 'FNR==1 && NR>1 {next} {print}' "$stage"/"$prefix"-*.csv > "$stage/$prefix.csv"
  test "$(wc -l < "$stage/$prefix.csv")" -eq "$((1+8*${#files[@]}))"
done
mv "$stage/d.csv" selected-traces.csv
mv "$stage/m.csv" monitor-live.csv
printf '%d signed port-current histories produced %d combinations of side, carrier and installed feed impedance.\n' "${#files[@]}" "$((8*${#files[@]}))" > selected-check.txt
