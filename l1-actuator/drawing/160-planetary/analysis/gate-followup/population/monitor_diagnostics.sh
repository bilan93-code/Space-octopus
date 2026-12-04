#!/bin/sh
# Serialize untouched native CLI diagnostic messages and measurement counts.
# Input argument names a populated stage of secondary voltage-monitor JSONs.
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
stage=${1:?Supply the native circuit result directory}
jq -sr '
    (["case","view","returned_measurements","native_message"] | @csv),
    (.[]|.[0] | . as $r | ($r.path|capture("/(?<id>v[0-9]+)/cell.circuit$").id) as $id |
    [$id,"additional_probes",($r.measurements|length),
     ([$r.findings[]|select(.code=="simulation_failed")|.message]|join(" "))]|@csv)
' "$stage"/batch-v*.json > "$here/solver-gaps.csv"
