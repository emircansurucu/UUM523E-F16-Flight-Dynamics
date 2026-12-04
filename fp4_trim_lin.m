clear; clc;
w = warning('off', 'all');
cleanupW = onCleanup(@() warning(w));

init_F16;
cfg = fp4_config();

M = f16_modelInit(cfg.xcg);
cleanupM = onCleanup(@() F16_6DOF([], [], [], 'term'));

n = length(cfg.Mach);
A_LEF   = zeros(8, 8, n);
B_LEF   = zeros(8, 4, n);
A_Fixed = zeros(8, 8, n);
B_Fixed = zeros(8, 4, n);

fprintf('ID   h[ft]  Mach  VT[m/s]  qbar[Pa]  alpha   dh     dlef   dT[%%]   J          Flag\n');
fprintf('----------------------------------------------------------------------------------\n');

for k = 1:n
    h = cfg.h_ft(k) * 0.3048;
    Tstar = 1 - 2.30643e-5 * h;
    T_atm = 288.333 * Tstar;
    if h > 10668, T_atm = 216.667; end
    rho  = 1.22506 * Tstar^4.14;
    VT   = cfg.Mach(k) * sqrt(401.813 * T_atm);
    qbar = 0.5 * rho * VT^2;
    ps   = 286.792 * rho * T_atm;

    c.VT = VT; c.h = h; c.qps = qbar / ps;
    c.gamma = 0; c.beta = 0; c.phi = 0; c.nz = NaN; c.turn = false;

    tr = trim_F16(M, c);
    [A_LEF(:,:,k),   B_LEF(:,:,k)]   = linearize_F16(M, tr, 'wind', 'tarife');
    [A_Fixed(:,:,k), B_Fixed(:,:,k)] = linearize_F16(M, tr, 'wind', 'sabit');

    Results(k).h_ft = cfg.h_ft(k);
    Results(k).Mach = cfg.Mach(k);
    Results(k).VT   = VT;
    Results(k).qbar = qbar;
    Results(k).tr   = tr;

    fprintf('FC%d  %5.0f  %4.2f  %7.2f  %8.1f  %6.3f  %6.3f  %6.3f  %5.2f  %9.2e  %2d\n', ...
        k, cfg.h_ft(k), cfg.Mach(k), VT, qbar, ...
        tr.row(2)*180/pi, tr.s.dh*180/pi, tr.s.dlef*180/pi, tr.s.dT, tr.J, tr.exitflag);
end

save('FP4_TrimLin.mat', 'cfg', 'Results', 'A_LEF', 'B_LEF', 'A_Fixed', 'B_Fixed');
clear cleanupM cleanupW;