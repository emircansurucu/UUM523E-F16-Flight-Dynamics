function cfg = fp4_config()

cfg.xcg   = 0.25;
cfg.h_ft  = [5000, 5000, 5000, 20000, 20000, 20000];
cfg.Mach  = [0.35, 0.60, 0.80, 0.35,  0.60,  0.80];

cfg.MIL8785C.CatB.sp_zeta_L1   = [0.30, 2.00];
cfg.MIL8785C.CatA.sp_zeta_L1   = [0.35, 1.30];
cfg.MIL8785C.phugoid_zeta_L1   = 0.04;
cfg.MIL8785C.phugoid_T2_L3     = 55.0;
cfg.MIL8785C.CatB.dr_L1        = [0.08, 0.15, 0.40];
cfg.MIL8785C.CatA.dr_L1        = [0.19, 0.35, 1.00];
cfg.MIL8785C.CatB.roll_tau_L1  = 1.4;
cfg.MIL8785C.CatA.roll_tau_L1  = 1.0;
cfg.MIL8785C.CatB.spiral_T2_L1 = 20.0;
cfg.MIL8785C.CatA.spiral_T2_L1 = 12.0;

cfg.MIL1797A.CatB.CAP_L1 = [0.085, 3.60];
cfg.MIL1797A.CatA.CAP_L1 = [0.28,  3.60];

end