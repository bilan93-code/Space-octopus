#!/bin/sh
set -eu
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
old="$src/../../round-thermal"
dest=${1:?pass full output MAT path}; cell=${2:-4};variant=${3:-coin};case "$variant" in coin|plated) ;; *) exit 2 ;; esac;case "$cell" in 3|4) ;; *) exit 2 ;; esac;meshstage=$(mktemp -d)
trap 'rm -rf -- "$meshstage"' EXIT
wr="$meshstage/project/drawing/160-planetary/analysis/round-thermal"
mkdir -p "$wr" "$meshstage/project/drawing/160-planetary/electronics"
cp "$old/../../electronics/controller.circuit.layout" "$meshstage/project/drawing/160-planetary/electronics/"
cp "$old/route_shoes.m" "$old/pour_sheet.m" "$old/broad-copper.txt" "$wr/"
awk -F, 'BEGIN { OFS="," } NR>1{print $4,$5}' "$src/../layout/six-cell-fit.csv" > "$wr/drains.csv"
awk -F, 'BEGIN {OFS=","} $1~/^RS[1-3]$/{print 6+substr($1,3),$4,$5} $1~/^J[1-5]$/{print 10+substr($1,2),$4,$5} $1~/^CB[1-3]$/{print 23+substr($1,3),$4,$5}' "$src/../carrier-power/placements.csv" > "$wr/carrier-sites.csv"
cp "$src/plate_features.inc" "$wr/plate.inc"
if [ "$variant" = plated ]; then sed -i 's@/3.0@/125.0@g' "$wr/plate.inc"; fi
awk -v plate="$wr/plate.inc" -v shunt="$src/shunt_ports.inc" '
/^x=-72:h:72/{print "drain=readmatrix(\047drains.csv\047);xy(1:6,:)=drain;sites=readmatrix(\047carrier-sites.csv\047);assert(size(sites,1)==11);xy(sites(:,1),:)=sites(:,2:3);"}
/^% Subcell angular/{print "film=.025*ones(size(X));"}
/^tt=find\(contacts>0\)/{while ((getline line < plate)>0) print line;close(plate)}
{print}
/^d.cufilm=film\(ib\);/{while ((getline line < shunt)>0) print line;close(shunt)}
' "$old/round_sheet.m" > "$wr/round_sheet.m"
(cd "$wr" && printf "d=round_sheet(%s,9);save('sheet.mat','d');\n" "$cell" | runmat --offline -)
cp "$wr/sheet.mat" "$dest"
