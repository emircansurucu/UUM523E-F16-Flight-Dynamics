%% run_FP.m
%  UUM 523E - Final Project 4 (Group 2): flying and handling qualities
%  assessment of the F-16 against MIL-F-8785C (direct) and CS-25 Subpart B
%  (comparative). Reproduces every figure and table of the report.
%
%   Step 1   Criteria matrix                 fp_report/tables/criteria_matrix.tex (written by hand)
%   Step 2-3 fp4_trim_lin   six-point grid, trim, linearization, trim checks
%            -> FP4_TrimLin.mat, fp_report/tables/trim.tex
%   Step 4-6 fp4_modes_fq   five modes, criteria, assessment map
%            -> FP4_ModesFQ.mat, fp_report/tables/modes.tex, static.tex, assessment.tex, map.tex,
%               figures/FP4_Poles.png, FP4_CAP_Weissman.png, FP4_FHQ_Map.png
%   Step 6   fp4_validation nonlinear validation at FC2 and FC4
%            -> FP4_Validation.mat, fp_report/tables/validation.tex,
%               figures/FP4_Val_Longitudinal.png, FP4_Val_Lateral.png, FP4_Val_RollMode.png
%
%  The flight conditions are set in fp4_config.m. The Simulink model
%  F16_6DOF.slx (R2023a) is used as it is and never saved.
%
%  Requirements: MATLAB and Simulink R2023a or later, Optimization Toolbox.
%  Run:  >> run_FP        (about one minute)

clearvars;                              % the three steps are scripts: start from an empty workspace
close all;
here   = fileparts(mfilename('fullpath'));
oldDir = cd(here);                      % init_F16 loads the data relative to this folder
for d = {'figures', fullfile('fp_report', 'tables')}
    if ~exist(d{1}, 'dir'), mkdir(d{1}); end
end
tRun = tic;

fp4_trim_lin;       % Steps 2-3
fp4_modes_fq;       % Steps 4-6 (modes, criteria, map)
fp4_validation;     % Step 6 (nonlinear validation)

fprintf('\nrun_FP finished in %.0f s. Results: FP4_*.mat, figures/FP4_*.png, fp_report/tables/*.tex\n', toc(tRun));
cd(oldDir);
