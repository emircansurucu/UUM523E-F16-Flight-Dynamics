function cfg = fp4_config()
% Flight-condition grid of the Final Project (Step 2): two altitudes and
% three airspeeds, clean configuration, wings level, gamma = 0.
% The aerodynamic data (NASA TP-1538) have no Mach dependence, so the grid
% stays at M <= 0.6, the range in which the model was trimmed, linearized
% and checked in Homework 2 and the Midterm Project.
% The MIL-F-8785C and CS-25 thresholds are in the level functions at the
% end of fp4_modes_fq.m, next to the clause they come from.

cfg.xcg   = 0.25;
cfg.h_ft  = [5000, 5000, 5000, 20000, 20000, 20000];
cfg.Mach  = [0.35, 0.50, 0.60, 0.35,  0.50,  0.60];

% Mach sweep over the same range (fp4_mach_sweep), one Mach vector per altitude;
% finer at 20 000 ft, where the levels change inside the range
cfg.sweep_h_ft = [5000, 20000];
cfg.sweepMach  = {0.35:0.025:0.60, 0.35:0.0125:0.60};

end
