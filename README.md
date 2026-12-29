# Cellular network planning tool (MATLAB)

A MATLAB tool that dimensions a cellular network: enter the grade of service, city area, user density, minimum SIR and sectorization, and it returns the cluster size, number of cells, cell radius, traffic per cell and sector, base-station transmit power and the received-power curve. Course project for ECE451s Wireless Communication Networks, Ain Shams University, Fall 2026.

![Planning GUI](figures/partA/A7_GUI_Screenshot_ClusterTab.png)

## How it works

1. **Cluster size:** co-channel SIR with 6, 2 or 1 first-tier interferers (omni, 120°, 60°), rounded up to the next valid hexagonal size N = i² + ij + j².
2. **Traffic:** 340 channels are split over the cluster and its sectors. Erlang B is solved backwards for the offered traffic of **each sector**, because a call cannot borrow a channel from another sector.
3. **Coverage:** number of cells, then hexagon radius.
4. **Link budget:** Hata path loss (900 MHz, urban, small/medium city) sets the transmit power so that a mobile at the cell edge receives exactly −95 dBm.

The Erlang B formula is evaluated with its recursion, since C! overflows for more than 170 channels, and inverted with `fzero`.

## Results

100 km², 1400 users/km², GOS = 2%:

| SIR min | Sectorization | Cluster size N | Cells | Radius (km) | Traffic per cell (Erl) | BS power (dBm) |
|---|---|---|---|---|---|---|
| 14 dB | Omni | 7 | 92 | 0.647 | 38.39 | 26.95 |
| 14 dB | **120°** | 3 | **42** | 0.957 | 84.76 | 33.15 |
| 14 dB | 60° | 3 | 51 | 0.869 | 68.95 | 31.61 |
| 19 dB | Omni | 9 | 124 | 0.557 | 28.25 | 24.60 |
| 19 dB | 120° | 7 | 119 | 0.569 | 29.49 | 24.92 |
| 19 dB | **60°** | 3 | **51** | 0.869 | 68.95 | 31.61 |

**More sectors only help when they shrink the cluster.** At 14 dB, 120° already reaches N = 3, so going to 60° just splits the channels into smaller, less efficient trunks. At 19 dB only 60° keeps N = 3, and it needs fewer than half the cells of the other two.

![Number of cells against user density at 19 dB](figures/partB/B5i_NumCells_vs_Density_19dB.png)

The other trade-off figures are in [`figures/partB`](figures/partB), and the full derivation is in the [project report](docs/project-report.pdf).

## How to run

MATLAB R2020a or newer, no toolboxes. Set the current folder to `code/`, then:

| Command | What it does |
|---|---|
| `cellularPlanningGUI` | Opens the planning tool |
| `res = planCellularNetwork(0.02, 100, 1400, 19, '120', true)` | Same engine from the command line: GOS, km², users/km², SIR in dB, `'omni'`/`'120'`/`'60'`, plot |
| `partA_run_examples` | Reference case for the three sectorizations |
| `partB_validation_plots` | Regenerates the nine trade-off figures |
| `compare_erlangB_methods` | Compares three Erlang B solvers: `fzero`, table with interpolation, fixed-step search |

The scripts write their figures to `figures/`.

## Limits

- Hata is defined for cells of 1–20 km and antenna heights of 30–200 m. The course brief fixes the height at 20 m and most dense designs give cells under 1 km, so those power values are extrapolations.
- The model gives median path loss with no fading margin, so real transmit powers would be higher.

## Contributors

**Abdelrahman Sherif Medhat** did the whole project: the planning engine, the Erlang B solvers, the GUI, the trade-off study and the report. The only exception is the course presentation, which is not in this repo.

It was submitted as a course team project with Yossef Medhat Ali, Amr Hatem Sabry Elmancy, Hussein Magdy Abd Alalim, Abdelrahman Mohamed Aly, Khaled Abdelrahman Hussein, Hazem Saber and Kyrillos Nabil Gerges Ibrahim, so the report lists all eight names.

## License

No license. All rights reserved by the team. The code and report are shared for viewing only.
