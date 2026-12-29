# Final Project 4: Flying and Handling Qualities Assessment of the F-16

UUM523E Advanced Flight Dynamics, ITU, Fall 2026 — Group 2
Dilan Gelturan, Emirhan Oskay, Emircan Sürücü, Berat Alku

The report is `reports/final/FP_Group2_Report.pdf`.

## What the project does

The F-16 model of Homework 1 is trimmed and linearized at six wings-level flight conditions, and its five principal modes are assessed against two frameworks:

- **MIL-F-8785C**, applied directly (Class IV; Category A = air-to-air combat, Category B = climb and cruise);
- **CS-25 Subpart B**, as a non-binding comparison (the F-16 is not a CS-25 aeroplane).

The selected clauses, their applicability and the model quantities are listed in `reports/final/tables/criteria_matrix.tex`. The aircraft is assessed as a bare airframe with the LEF schedule (no flight control system), with the controls fixed.

| Condition | FC1 | FC2 | FC3 | FC4 | FC5 | FC6 |
|---|---|---|---|---|---|---|
| Altitude [ft] | 5000 | 5000 | 5000 | 20 000 | 20 000 | 20 000 |
| Mach | 0.35 | 0.50 | 0.60 | 0.35 | 0.50 | 0.60 |

Clean configuration, x_cg = 0.25 c̄, γ = 0 (set in `fp4/fp4_config.m`). The aerodynamic data have no Mach dependence, so the grid stays at M ≤ 0.6, the range used in Homework 2 and the Midterm Project.

## How to run

Requirements: MATLAB and Simulink R2023a or later, Optimization Toolbox.

1. Open the project folder (the one with `run_FP.m`) in MATLAB.
2. Type `run_FP`.

The run takes one to five minutes, depending on the computer, and reproduces every figure and table of the report. `F16_6DOF.slx` is used as it is and is never saved.

The report is compiled from `reports/final/main.tex` with the AIAA class `new-aiaa.cls` (Overleaf template "Preparation of Papers for AIAA Technical Conferences"); the figures are read from `reports/final/figures/`, where `run_FP` copies them from `figures/`.

## Files

| File | Content |
|---|---|
| `run_FP.m` | Top-level script; runs the four scripts below in order |
| `fp4/fp4_config.m` | Flight-condition grid, Mach sweep points and x_cg |
| `fp4/fp4_condition.m`, `fp4/fp4_identify_modes.m` | Shared functions: atmosphere and trim condition; mode identification by eigenvector share |
| `fp4/fp4_trim_lin.m` | Trim, linearization (LEF scheduled and LEF fixed) and trim checks: derivative residuals, control and LEF limits, 10 s nonlinear hold |
| `fp4/fp4_modes_fq.m` | Modes and physics checks, static margin, MIL-F-8785C levels, CS-25 comparison, assessment map |
| `fp4/fp4_validation.m` | Linear vs nonlinear responses at FC2 and FC4 (short period, Dutch roll, roll) and roll-mode test from an eigenvector initial condition |
| `fp4/fp4_mach_sweep.m` | Mach sweep at both altitudes (Mach 0.35–0.60): where CAP, roll mode, Dutch roll and static margin cross the level boundaries |
| `lib/`: `init_F16.m`, `f16_modelInit.m`, `f16_eval.m`, `trim_F16.m`, `linearize_F16.m`, `lefTarife.m`, `sim_F16.m` | Course functions (Homework 1–2, Midterm): parameters and data, model API, trim, central-difference linearization, LEF schedule, nonlinear simulation |
| `model/F16_6DOF.slx` | Nonlinear F-16 plant model (Simulink, saved in R2023a) |
| `data/f16_AerodynamicData.mat`, `data/f16_EngineData.mat` | Course data files (NASA TP-1538) |
| `results/FP4_TrimLin.mat`, `FP4_ModesFQ.mat`, `FP4_Validation.mat`, `FP4_MachSweep.mat` | Results of the four scripts |
| `figures/FP4_*.png` | Pole map, CAP and Weissman plot, assessment map, validation plots, Mach sweep |
| `reports/final/main.tex`, `reports/final/FP_Group2_Report.pdf` | Report source and PDF |
| `reports/final/figures/*.png` | Copies of the figures used by the report |
| `reports/final/tables/*.tex` | Report tables written by the code (`criteria_matrix.tex` is written by hand) |
| `reference/standards/README.md` | Where to download MIL-F-8785C, CS-25 and AC 25-7D |

The scripts use the course functions `init_F16`, `f16_modelInit`, `trim_F16`, `linearize_F16`, `lefTarife`, `f16_eval` and `sim_F16`.

## Main results

| | MIL Cat. A (air combat) | MIL Cat. B (cruise) | CS-25 (comparative) |
|---|---|---|---|
| Short period | Level 1 | Level 1 | heavily damped |
| CAP | Level 1; FC4: Level 3 not met | Level 1 | no requirement |
| Phugoid, spiral | Level 1 | Level 1 | no requirement |
| Dutch roll | Level 2 at every point | Level 1 | positively damped |
| Roll mode | Level 1; FC4: Level 2 | Level 1 | no requirement |
| Static stability | met | met | met |

- FC4 (20 000 ft, Mach 0.35, α = 11.8°) is the limiting grid point: static margin 1.6 % c̄, against 9–10 % at the other points.
- The CAP deficiency starts abruptly where the trim α passes 10° (Mach 0.38 at 20 000 ft), because the pitching-moment table loses its stable slope there. It is deepest just above 10°: at Mach 0.375 CAP is below the Category B Level 1 boundary too.
- With the LEF on its schedule, C_mα < 0 at every point; only with the LEF fixed does FC4 show C_mα > 0 (static margin −2.5 % c̄).
- The two frameworks read the same Dutch-roll damping differently: CS-25 is met, MIL-F-8785C Category A gives Level 2.
- The linear models agree with the nonlinear model at FC2 and FC4: the rms difference of the responses is about 0.5 % of the peak or less, and the roll time constant from an eigenvector initial condition within 0.3 % of the eigenvalue (FC4: 1.067 s vs 1.070 s).
