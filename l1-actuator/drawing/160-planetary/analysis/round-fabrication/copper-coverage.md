# Copper coverage on the thermal grid

The final six layers contain 1.1648 cm³ of horizontal copper foil at their nominal thicknesses. The equivalent thickness is 80.06 µm when spread evenly over the physical board. The ground layer covers 93.12% of the board. The signal layers and outer layers vary between 7.95% and 37.46%. [Layer totals](copper-layer-areas.csv) · [RunMat numerical checks](copper-coverage-checks.txt)

| Layer | Nominal foil (µm) | Copper after drilling (mm²) | Physical board covered |
|---|---:|---:|---:|
| F.Cu | 70 | 1,884.92 | 12.96% |
| In1.Cu | 35 | 13,548.17 | 93.12% |
| In2.Cu | 35 | 5,378.36 | 36.97% |
| In3.Cu | 35 | 1,156.56 | 7.95% |
| In4.Cu | 35 | 5,449.41 | 37.46% |
| B.Cu | 70 | 1,988.58 | 13.67% |

The grid lists the 1,369 square cells centered at −72, −68, …, +72 mm along each axis about the drawing origin. Each record gives x, y, physical board area and the six foil areas in mm². The x coordinate changes slowest and y increases within each column. Divide a foil area by 16 mm² for homogenization over a full thermal cell. Divide by the local physical board area for fractional coverage of the remaining substrate. Edge cells and internal holes carry the actual fractional area. [4 mm cell data](copper-grid-4mm.csv)

## Treatment of the manufacturing files

The adapter reads the six original RunMat positive-image copper Gerbers. It reconstructs circle, obround and rectangular flashes, circular-aperture strokes and signed region contours using the RunMat 0.7.2 geometry library. Positive winding across overlapping copper primitives counts their union. Reversed segments in each cut-in region preserve the actual pour openings, clearance gaps and antipads. Only copper intersecting the mechanical board and outside drill bores contributes to physical coverage. The mechanical profile operates as a clipping boundary. Solder mask, paste, silk and drafting lines contribute no copper. Unexpected Gerber commands in a copper file stop the calculation. [Native kernel adapter](copper_coverage.rs)

The exported profile has one polygonized outer boundary and twelve routed cutouts. Its exact contour area is 14,770.0440 mm² after the cutouts, which remove 185.3701 mm². The 545 Excellon holes have a nominal circular area of 221.0798 mm². The resulting analytic substrate area is 14,548.9643 mm². The final scanline estimate differs by −0.0226 mm². The table uses the scanline result as denominator for consistency with local cell areas. The calculation uses nominal finished bore dimensions, counts the horizontal annulus around each bore, and omits barrel plating, via cap plating, solder, fixtures and thickness tolerances. [Independent contour and drill arithmetic](audit_copper_coverage.m)

Horizontal intervals are integrated continuously for each ordinate. The final 2.5 µm ordinate spacing and requested native curve tolerance of 0.040 µm were compared with 5 µm and 0.125 µm. Across the six layers, refinement changed at most 0.0662 mm² of whole-layer area, 0.0102 mm² in any layer cell, and 0.0243 µm of summed effective foil thickness in any thermal cell. Every cell conserves the available substrate and each layer's cells sum to the separately accumulated whole-layer exposure. Areal coverages measure physical foil volume and provide spatial inputs to the thermal sheet. Copper directionality, isolated islands, boundary contacts and through-plane transport require separate modeling. [Native check outputs](copper-coverage-checks.txt) · [Frozen source and output digests](copper-artwork.sha256)

From this directory, run the following using the RunMat v0.7.2 source checkout, its pinned Rust 1.90 compiler, and the installed RunMat CLI.

```sh
RUNMAT_SOURCE=/workspace/runmat ./check-copper-coverage.sh /tmp/round-copper-replay
cmp copper-grid-4mm.csv /tmp/round-copper-replay/copper-grid-4mm.csv
sha256sum -c copper-artwork.sha256
```

An existing matching release dependency directory can be selected with `RUNMAT_CIRCUIT_DEPS`. An explicit output directory keeps the reviewed evidence intact during replay. [Reproduction script](check-copper-coverage.sh)
