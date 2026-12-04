# PCB heat spreading at sustained full torque

RunMat solved a steady, two-dimensional finite-volume conduction model using the actual 137 × 158 mm board outline and main heat source locations from the layout. Six modeled support paths and the isolated MOSFET tab clamp lead to a regulated 45 °C baseplate. The model puts 7.74 W into the laminate using the prior motor loss budget and a 0.75 W board allocation for the brake driver. The brake winding and dump bank are off-board heat sources. Of 11.88 W from the motor FETs, 0.642 W enters the laminate under the assumed case and lead thermal resistances. The model rotates maximum locked-phase shunt heating across all three legs and separately tests moving operation with the evenly distributed loss. [Model](board_spreading.m) · [Results](results.txt)

| 2.5 mm cells, low in-plane copper case | Peak laminate temperature at locked 220 N·m | Interpretation |
|---|---:|---|
| Six mounting supports alone | 295 °C | Conduction-only result exceeds the temperature range where the model is valid. The support path is inadequate under these assumptions. |
| Three distributed strips with dielectric-only contact conductance | 115 °C | Gate-driver area is already above 100 °C before junction-to-laminate rise. |
| Three strips with qualified heat paths | 66.6 °C | Conditional design target using 0.90 W/K near the shunts, 0.30 W/K under the motor driver and 0.45 W/K in the brake switch and shunt region. The modeled worst shunt-site and gate driver-site laminate temperatures are 57.2 °C and 66.1 °C. |

The result uses two copper-spreading allocations, homogenized heat injection and effective conductance to the baseplate. Radiation, airflow, package junction temperatures and local copper or via detail are outside the sheet model. The six mounting holes are homogenized to the adjacent support region. Refinement from 5 to 2.5 mm changes the worst target-conductance temperature by 1.1 °C. Integrated source and sink power balance to better than 1 µW in all cases. [Temperature map](pcb-spreader.svg)

The low-conductance cases show that merely pressing an insulated strip under the PCB can leave the driver hot. For example, 738 mm² of laminate through 1.55 mm at 0.25 W/(m·K) conducts about 0.12 W/K before interface resistance. Reaching the tabulated targets requires verified through-plane thermal paths, such as filled thermal-via arrays, electrically isolated package or copper heat collection, or an equivalent mechanically qualified interface. Keep the existing six drain tabs isolated. Check backside clearances, soldered press-fit tail height, thermal-contact compression, strain and insertion access on the actual board. Establish the three conductances calorimetrically or through a calibrated thermal test before using these temperatures as a release criterion.

From this folder:

```sh
runmat --offline - < board_spreading.m > results.txt
runmat --offline - < plot_spreader.m
```
