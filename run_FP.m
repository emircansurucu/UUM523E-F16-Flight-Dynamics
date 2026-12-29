%% run_FP.m
%  UUM 523E - Final Project 4 (Group 2): flying and handling qualities
%  assessment of the F-16 against MIL-F-8785C (direct) and CS-25 Subpart B
%  (comparative). Reproduces every figure and table of the report.
%
%   Step 1   Criteria matrix                 reports/final/tables/criteria_matrix.tex (written by hand)
%   Step 2-3 fp4_trim_lin   six-point grid, trim, linearization, trim checks
%            -> results/FP4_TrimLin.mat, reports/final/tables/trim.tex
%   Step 4-6 fp4_modes_fq   five modes, criteria, assessment map
%            -> results/FP4_ModesFQ.mat, reports/final/tables/modes.tex, static.tex, assessment.tex, map.tex,
%               figures/FP4_Poles.png, FP4_CAP_Weissman.png, FP4_FHQ_Map.png
%   Step 6   fp4_validation nonlinear validation at FC2 and FC4
%            -> results/FP4_Validation.mat, reports/final/tables/validation.tex,
%               figures/FP4_Val_Responses.png, FP4_Val_RollMode.png
%   Step 6   fp4_mach_sweep Mach number at which each Category A deficiency begins
%            -> results/FP4_MachSweep.mat, figures/FP4_MachSweep.png
%
%  The figures are also copied to reports/final/figures, where the report reads them.
%
%  The flight conditions are set in fp4/fp4_config.m. The Simulink model
%  model/F16_6DOF.slx (R2023a) is used as it is and never saved.
%
%  Requirements: MATLAB and Simulink R2023a or later, Optimization Toolbox.
%  Run:  >> run_FP        (about one minute)

clearvars;                              % the three steps are scripts: start from an empty workspace
close all;
here   = fileparts(mfilename('fullpath'));
oldDir = cd(here);
addpath(fullfile(here, 'fp4'), fullfile(here, 'lib'), fullfile(here, 'model'));
for d = {'figures', 'results', fullfile('reports', 'final', 'tables'), fullfile('reports', 'final', 'figures')}
    if ~exist(d{1}, 'dir'), mkdir(d{1}); end
end
tRun = tic;

fp4_trim_lin;       % Steps 2-3
fp4_modes_fq;       % Steps 4-6 (modes, criteria, map)
fp4_validation;     % Step 6 (nonlinear validation)
fp4_mach_sweep;     % Step 6 (where the deficiencies begin)

copyfile(fullfile('figures', 'FP4_*.png'), fullfile('reports', 'final', 'figures'));   % figures used by the report

fprintf('\nrun_FP finished in %.0f s. Results: results/FP4_*.mat, figures/FP4_*.png, reports/final/tables/*.tex\n', toc(tRun));
cd(oldDir);
