#!/bin/sh
# Keep the RunMat 0.7.2 callable bundle independent of neighboring CAD and
# analysis artifacts. All engineering calculations execute in the native CLI.
set -eu
model=${1:?Supply the name of a thermal model}
case "$model" in
    corner_frequency|artwork|lock_ripple|lower_frequency|phase_events|phase_rated|study|operating|routed_pours|routed_vias|gate_limit|switch_heat|interfaces|refinement|plot_map|thermal_transient) ;;
    *) exit 2 ;;
esac
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
run="$stage/project/drawing/160-planetary/analysis/round-thermal"
mkdir -p "$run" "$stage/project/analysis/thermal" "$stage/project/drawing/160-planetary/electronics"
cp "$src/../../../../analysis/thermal/solve_point.m" "$stage/project/analysis/thermal/"
cp "$src/../../electronics/controller.circuit.layout" "$stage/project/drawing/160-planetary/electronics/"
cp "$src/round_sheet.m" "$src/route_shoes.m" "$src/pour_sheet.m" "$src/broad-copper.txt" "$run/"
case "$model" in
    artwork|lock_ripple|lower_frequency|phase_events|phase_rated) cp "$src/event-energies.csv" "$run/" ;;
    refinement) cp "$src/operating.csv" "$run/" ;;
    plot_map) cp "$src/eco-map.csv" "$run/" ;;
esac
cd "$run"
if [ "$model" = artwork ] || [ "$model" = phase_events ] || [ "$model" = phase_rated ] || [ "$model" = lower_frequency ] || [ "$model" = lock_ripple ] || [ "$model" = corner_frequency ]; then
    printf '%s\n' "d=round_sheet(4,9); save('sheet.mat','d');" | runmat --offline -
    if [ "$model" = artwork ]; then
        cp "$src/../round-fabrication/copper-grid-4mm.csv" .
        runmat --offline - < "$src/scripts/artwork_sheet.m"
    fi
    mkdir step
    mv round_sheet.m route_shoes.m pour_sheet.m step/
    cp "$src/round_point.m" .
    flag=""; if [ "$model" = phase_rated ]; then flag="rated_coupon=1;"; fi
    table=phase_events; if [ "$model" = lower_frequency ]; then table=lower_frequency; fi
    if [ "$model" = lock_ripple ]; then table=lower_frequency; flag="specific_ripple=1;"; fi
    if [ "$model" = artwork ]; then table=artwork_point; fi
    if [ "$model" = corner_frequency ]; then table=corner_frequency; fi
    sed "s/d=round_sheet(4,9);/$flag load('sheet.mat');/" "$src/scripts/$table.m" | runmat --offline -
else
    cp "$src/round_point.m" .
    runmat --offline - < "$src/scripts/$model.m"
fi
case "$model" in
    study) cp temperatures.csv hot-map.csv "$src/" ;;
    operating) cp operating.csv eco-map.csv "$src/" ;;
    plot_map) cp eco-map.svg "$src/" ;;
    thermal_transient) cp transient.csv "$src/" ;;
esac
