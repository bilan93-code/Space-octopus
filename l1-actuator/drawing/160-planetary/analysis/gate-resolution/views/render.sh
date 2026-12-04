#!/bin/sh
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
runmat design export ../carrier-power/mechanical/power_tiles.assembly --format gltf --out "$work"
{
    printf "render_glb('%s/power_tiles.glb','power_carrier.png',1350,[0.30,0.70,0.92]);\n" "$work"
    cat ../../../render_glb.m ../../../render_meshes.m render_part_color.m ../../../render_pcb_colors.m
} >"$work/render.m"
runmat --offline - <"$work/render.m"
