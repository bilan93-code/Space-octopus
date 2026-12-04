#!/bin/sh
# Preserve the original operating input and solver identity for numerical controls.
set -eu
out=75-numerics-parameters.csv
printf '%s\n' 'id,phase_A,Rdrain_mohm,actual_Ron_ohm,actual_Roff_ohm,clamp_enabled,group,row,method_code' > "$out"
tail -n +2 75-numerics.csv | cut -d, -f1 | while IFS=- read -r group row method; do
    case "$group" in operating) gi=1;; layout_grid) gi=2;; component_grid) gi=3;; energy_grid) gi=4;; zero_grid) gi=5;; *) exit 1;; esac
    case "$method" in trap05) mi=1;; trap2) mi=2;; regularized) mi=3;; *) exit 1;; esac
    awk -F, -v id="$row" -v g="$gi" -v m="$mi" '$1 == id {print $0 "," g "," substr(id,2)+0 "," m; found=1} END {if(!found)exit 1}' "r75-$group-parameters.csv"
done >> "$out"
