#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
template="$here/../../round-power/bias/rated_15"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
cp "$template/cell.lib" template.lib
cp "$template/cell.circuit" template.circuit
cp "$here/pin_monitors.m" "$here/clamp_branch.m" .
runmat --offline - < "$here/add_cases.m"
runmat --offline - < "$here/generate.m"
# A completed native analysis can return a nonzero exit if a safety screen fails.
# The RunMat reducer checks every case for the actual required measurements.
printf '%s\n' [cv][0-9][0-9][0-9] | xargs -P 4 -I {} sh -c 'runmat --offline check "$1/cell.circuit" --json > "batch-$1.json" || :' sh {}
runmat --offline - < "$here/list_electrical.m" > electrical-check.txt
"$here/monitor_diagnostics.sh" "$work"
for id in c[0-9][0-9][0-9]; do
    cmp "$id/cell.lib" "$here/native-readout/inputs/$id/cell.lib"
    cmp "$id/cell.circuit" "$here/native-readout/inputs/$id/cell.circuit"
done
cp cases.csv electrical.csv electrical-check.txt "$here/"
cd "$here"
./native-readout/check.sh
(
    cd native-readout
    { cat audit.m; printf '%s\n' "audit_native('cli-controls');"; } | runmat --offline - > audit.txt
)
runmat --offline - < merge_readout.m > readout-comparison.txt
runmat --offline - < adjudicate.m > findings.txt
runmat --offline - < apply_budgets.m
