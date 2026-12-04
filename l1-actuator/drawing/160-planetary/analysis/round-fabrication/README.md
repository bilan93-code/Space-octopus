# Circular PCB manufacturing evidence

The electrical design and manufacturing export were frozen together at revision `ROUND-EVT-REVIEW`. The round board contains 156 references, 501 assigned pads, 101 routed nets, 1,334 track segments, 369 vias and eight copper pours. Seven components are on the reverse side. The independently rebuilt source matches the frozen design byte for byte. [Routing and rebuild instructions](../../electronics/README.md) · [Native ERC and DRC](../../electronics/release-check.json)

| Check | Result and evidence |
|---|---|
| Assembly identity | The editable schematic, physical footprint pads and IPC-D-356 netlist agree on all 501 pin assignments. The netlist also includes all 369 vias. The native BOM reconciles to the procurement BOM after removing the brake-library alias. All placements, rotations and sides agree after translating the centered source coordinates by (+69, +69) mm to the pick-and-place origin. [Audit output](export-audit.txt) · [Run the check](check-exports.sh) |
| Fabrication layers | Each of the six copper artwork streams from the RunMat drawing matches the native Gerber after removing its revision identifier. The routing profile contains one Ø138 mm circle, six Ø3.2 mm mounts and six Ø5.4 mm pass-through cutouts. The drill file contains forty contacts at nominal Ø1.475 mm. The cutouts are contained in the profile artwork. [Copper drawing](../../electronics/copper-layers.pdf) · [Artwork comparison](artwork-comparison.txt) · [Audit source](audit_exports.m) |
| Copper coverage | Actual foil covers 12.96%, 93.12%, 36.97%, 7.95%, 37.46% and 13.67% of the drilled substrate, front to back. Each of the 1,369 thermal cells contains measured Gerber foil area from all six layers. [Coverage, inputs and reproduction](copper-coverage.md) · [Cell areas](copper-grid-4mm.csv) |
| Terminal and gate driver footprints | Verified all forty driver edge lands, EP, switch pinouts, shunts, capacitor polarities and forty press-fit positions. Obtain the PCB supplier's actual finished-hole and plating process and terminal press fixture. [Device audit](device-audit.txt) · [Assembly and stencil process](assembly-process.md) |
| Stencil | The controlled top layer contains the nine vendor-patterned EP windows. Read-back gave 71.42% printed area. The remaining 117,033 bytes of native top-paste data are identical. Use the controlled top file and the raw native bottom paste. [Controlled stencil](../../electronics/controlled-stencil/controller-F_Paste-U1-windowed.gbr) · [Read-back](stencil-validation.txt) |
| High-speed return and sense | A diagnostic with tighter reference-return rules flagged 40 review locations over 21 nets, including the 5.48 mm OC_LO gap. The phase-U sense-pair path lengths differ by 44.47 mm. Require double-pulse, CSA/ADC settling, noise-immunity and false-trip tests on the built board. [Current-sense geometry, criteria and rerun](measurements.md) |
| Package interchange | The raw full preset produced 28 files. The IPC-2581 document parsed as XML, all 23 members of the ODB++ archive decompressed and the Gerber job contains the six copper layer files. The acceptance scope is file integrity and listed checks. Manufacturing tolerances, board impedance and first-article yield remain supplier and physical measurements. |

From the `electronics` directory, recreate the native export with the installed RunMat CLI.

```sh
runmat --offline design export controller.circuit.layout --format fabrication --preset full \
  --include-through-hole --bom-ungrouped --bom-columns designators,quantity,value,package,mpn,manufacturer \
  --no-zip --revision ROUND-EVT-REVIEW --out review-exports
```

From this directory run `./check-exports.sh`. Its single input module includes the audit and its local helper for RunMat 0.7.2. The stencil generator and final raw digests are documented in the assembly process. All engineering results were generated locally. The separately prepared native solid FEA solver jobs require RunMat Server access. [Raw files](../../electronics/review-exports) · [Solver inputs](../board-fea/README.md)
