#!/bin/sh
# Textual source identity only. All path physics are calculated inside RunMat.
set -eu
cd "$(dirname "$0")"
awk 'NR==FNR { want[$0]=1; n++; next } ($0 in want) { found[$0]=1 } END { for (s in want) { if (!(s in found)) { print "missing motor primitive: " s; bad++ } }; if (bad || n!=173) exit 1; print n " / 173 motor primitives present in the routed native board" }' motor-power.copper ../../electronics/controller.circuit.layout
