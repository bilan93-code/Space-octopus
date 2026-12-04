# Kollmorgen TBM2G-11526C motor insert

The six editable RunMat solids represent Kollmorgen’s two supplied assemblies, the stationary armature/sensor and the rotating field. Each solid carries its own name in the integration assembly. The model uses a common axial centerline, with Z0 facing the parking brake and +Z toward the reducer. The central rotor bore stays open for the actuator’s shaft carrier. The measured envelopes and notes are taken from the manufacturer's selection guide, section A–A and the 11526 row on printed page 50. The guide identifies its dimensions as reference values. [Motor source drawing](https://www.kollmorgen.com/en-us/products/catalogs/tbm2g-frameless-selection-guide#page=50) · [Native assembly](tbm11526c.assembly) · [STEP AP242](tbm11526c.step)

| Feature | Catalog dimension (mm) | CAD representation |
|---|---|---|
| Armature mounting diameter | Ø114.96–115.04 | Ø115.00 on the central lamination band. Grounded host housing and its thermal/bond interface are separate parts. |
| Motor assembly length A | 44.39 max | Z0–44.39 nominal integration envelope, exclusive of separate solder, wire and routing keep-outs. |
| Lamination length B | 26.30 reference ±0.35 | Z7.70–34.00, positioning the brake-side end turn at its 7.70 maximum overhang for this model. |
| Brake-side/lead-side envelope diameters | Ø112.01 max / Ø113.77 max | Brake-side winding envelope Ø112.01 and lead-board envelope Ø113.77. |
| Rotor mounting bore | Ø57.52–57.55 | Ø57.535 straight bore. Specify the actual fit, bonded engagement, end relief/chamfers, concentricity and axial retention against the final supplier drawing. |
| Field length C | 35.36 ±0.08 | Z7.00–42.36. Nominal 0.70 axial mounting step from the brake-side lamination face. Catalog mounting offset tolerance ±0.40. |

The depicted field OD of 72.50 mm and stator inner diameter of 73.50 mm give 0.50 mm radial clearance as a visualization parameter. The drawing does not dimension these surfaces. Manufacturing and interference acceptance require the supplier’s approved field OD, armature ID, installed concentricity/runout, adhesive allowance, balance, bearing deflection and thermal growth. The field’s 20 small edge reliefs indicate the published 10 pole pairs. The end-turn reliefs, partitions between carrier and magnet, individual end-winding thicknesses and 1.60 mm board thickness are schematic. Third-party internal magnet/slot or winding manufacturing details are not derived from this geometry.

Reserve at least 0.25 mm free clearance to the real solder and heat stakes; the drawing shows up to 3.30 mm protrusion there. Keeping the full annular lead zone open through Z47.94 is conservative for packaging until the actual lead-board and suffix drawing establishes the localized protrusion. Provide a separate cable passage, strain relief and minimum 11.3 mm motor power-lead bend radius with the leads fitted. Confirm lead, temperature probe and Hall options against the complete order suffix. [Manufacturer dimensions and leads, pp. 50–51](https://www.kollmorgen.com/en-us/products/catalogs/tbm2g-frameless-selection-guide#page=50)

To regenerate geometry, run `runmat --offline build_motor.m` in this directory. To validate and export, run `runmat --offline check tbm11526c.assembly --interference --json` and `runmat --offline design export tbm11526c.assembly --format step --out .`. The catalog mounting surfaces are the integration references. The field has no modeled housing, shaft, bearing, invented fastener or key. [Assembly check](motor-check.json) · [Part checks](motor-parts-check.json)
