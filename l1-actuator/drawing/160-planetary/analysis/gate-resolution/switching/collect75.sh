#!/bin/sh
set -eu
reader=${LOCAL_TILE_READER:?set LOCAL_TILE_READER}
for family in operating layout_grid component_grid energy_grid zero_grid rail_corner; do
   d="r75-$family"; "$reader" --header > "$d-waves.csv"; cat "$d"/s???/wave.csv >> "$d-waves.csv"
   printf '%s\n' 'id,phase_A,Rdrain_mohm,actual_Ron_ohm,actual_Roff_ohm,clamp_enabled,method' > "$d-cases.csv"
   for p in "$d"/s???; do
       awk -v id="${p##*/}" -v method="$(cat "$p/method.txt")" '$1=="ILOAD"{i=$5} $1=="RHD"{rd=$4;sub(/m$/,"",rd)} $1=="RGATE"{r=$4} $1=="RFAST"{ro=$4} $1=="RLOCAL"{cl=($4+0<10)} END{printf "%s,%.12g,%.8g,%.8g,%.8g,%d,%s\n",id,i,rd,r,ro,cl,method}' "$p/cell.lib"
   done >> "$d-cases.csv"
   cut -d, -f1-6 "$d-cases.csv" > "$d-parameters.csv"
done
