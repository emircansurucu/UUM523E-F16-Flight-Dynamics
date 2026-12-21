%% FP4 Steps 2-3: flight-condition grid, trim and linearization
%  Trims the six wings-level points of fp4_config, linearizes each one twice
%  (A_LEF: LEF on its schedule, used for all assessments; A_Fixed: LEF held at
%  its trim value, for comparison) and checks every trim independently of the
%  optimizer:
%    - residuals of the state derivatives at the trim point (f16_eval),
%    - control and LEF limits (a LEF on its 0 deg stop makes A_LEF = A_Fixed),
%    - a 10 s nonlinear simulation with the controls held at trim.
%  Output: FP4_TrimLin.mat and fp_report/tables/trim.tex (rows of the report table).

init_F16;
warning('off', 'Simulink:Engine:InitStatesInArrayFormatShouldBeAvoided');   % sim_F16 passes x0 as an array (as in run_MT)
cfg  = fp4_config();
here = fileparts(mfilename('fullpath'));
r2d  = 180/pi;

M = f16_modelInit(cfg.xcg);
cleanupM = onCleanup(@() F16_6DOF([], [], [], 'term'));

n = length(cfg.Mach);
A_LEF   = zeros(8, 8, n);   B_LEF   = zeros(8, 4, n);
A_Fixed = zeros(8, 8, n);   B_Fixed = zeros(8, 4, n);
Results = struct([]);       % no stale fields from an earlier run

%% Trim and linearization
for k = 1:n
    % Standard atmosphere (same relations as the Atmosphere subsystem)
    h     = cfg.h_ft(k) * 0.3048;
    Tstar = 1 - 2.30643e-5 * h;
    T_atm = 288.333 * Tstar;
    if h > 10668, T_atm = 216.667; end
    rho  = 1.22506 * Tstar^4.14;
    VT   = cfg.Mach(k) * sqrt(401.813 * T_atm);
    qbar = 0.5 * rho * VT^2;
    ps   = 286.792 * rho * T_atm;

    c = struct('VT', VT, 'h', h, 'qps', qbar/ps, 'gamma', 0, 'beta', 0, 'phi', 0, 'nz', NaN, 'turn', false);

    tr = trim_F16(M, c);
    [A_LEF(:,:,k),   B_LEF(:,:,k)]   = linearize_F16(M, tr, 'wind', 'tarife');
    [A_Fixed(:,:,k), B_Fixed(:,:,k)] = linearize_F16(M, tr, 'wind', 'sabit');

    % Residuals of the derivatives at the trim point
    d = tr.d;
    res.VTdot = abs(d.VTdot);                                     % m/s^2
    res.ang   = max(abs([d.alphadot d.betadot d.phidot d.thetadot d.psidot]));   % rad/s
    res.rate  = max(abs([d.pdot d.qdot d.rdot]));                 % rad/s^2
    res.aux   = max(abs(d.aux));      % actuators, LEF filter, engine (zero by construction)

    % Limits: stabilator +-25 deg, throttle 0-100 % (afterburner above 77 %), LEF 0-25 deg
    lim.dh_margin = 25 - abs(tr.s.dh*r2d);                        % deg
    lim.dT        = tr.s.dT;                                      % %
    lim.lef_stop  = tr.s.dlef*r2d < 1e-6 || tr.s.dlef*r2d > 25 - 1e-6;
    lim.dA        = max(max(abs(A_LEF(:,:,k) - A_Fixed(:,:,k))));

    Results(k).h_ft = cfg.h_ft(k);
    Results(k).Mach = cfg.Mach(k);
    Results(k).VT   = VT;
    Results(k).qbar = qbar;
    Results(k).tr   = tr;
    Results(k).res  = res;
    Results(k).lim  = lim;
end
clear cleanupM                      % release the compiled model before sim()

%% Independent check: 10 s nonlinear simulation with the controls held at trim
tHold = 10;
for k = 1:n
    Z  = sim_F16(Results(k).tr, tHold);          % columns: t VT alpha beta p q r phi theta psi xN yE h ...
    Z0 = Z(1,:);
    Results(k).hold.VT    = max(abs(Z(:,2) - Z0(2)));            % m/s
    Results(k).hold.alpha = max(abs(Z(:,3) - Z0(3)))*r2d;        % deg
    Results(k).hold.theta = max(abs(Z(:,9) - Z0(9)))*r2d;        % deg
    Results(k).hold.h     = max(abs(Z(:,13) - Z0(13)));          % m
end

%% Console summary
fprintf('\nFP4 trim points (x_cg = %.2f c, wings level, gamma = 0)\n', cfg.xcg);
fprintf('ID   h[ft]  Mach  VT[m/s] qbar[Pa]  alpha   dT[%%]   dh     dlef   |VTdot|   ang.rate  ang.acc   dh margin  10 s: dVT[m/s] dalpha[deg]\n');
for k = 1:n
    R = Results(k); s = R.tr.s;
    note = '';
    if R.lim.lef_stop, note = sprintf('  LEF on stop: max|A_LEF - A_Fixed| = %.1g', R.lim.dA); end
    fprintf('FC%d  %5.0f  %4.2f  %7.2f  %7.0f  %6.3f  %6.2f  %6.3f  %6.3f  %8.1e  %8.1e  %8.1e  %6.2f     %8.1e  %8.1e%s\n', ...
        k, R.h_ft, R.Mach, R.VT, R.qbar, R.tr.row(2)*r2d, s.dT, s.dh*r2d, s.dlef*r2d, ...
        R.res.VTdot, R.res.ang, R.res.rate, R.lim.dh_margin, R.hold.VT, R.hold.alpha, note);
end

save(fullfile(here, 'FP4_TrimLin.mat'), 'cfg', 'Results', 'A_LEF', 'B_LEF', 'A_Fixed', 'B_Fixed');

%% Report table (fp_report/tables/trim.tex), included with \input
fid = fopen(fullfile(here, 'fp_report', 'tables', 'trim.tex'), 'w');
fprintf(fid, '%% Written by fp4_trim_lin.m - do not edit by hand\n');
fprintf(fid, '\\begin{table}[hbt!]\n\\caption{\\label{tab:trim} Flight conditions, trim solutions and trim checks ($x_{cg}=%.2f\\bar c$, clean, wings level, $\\gamma=0$)}\n', cfg.xcg);
fprintf(fid, '\\centering\n\\footnotesize\n\\setlength{\\tabcolsep}{3pt}\n\\begin{tabular}{lccccccccccc}\n\\toprule\n');
fprintf(fid, 'ID & $h$ [ft] & $M$ & $V_T$ [m/s] & $\\bar q$ [kPa] & $\\alpha$ [deg] & $\\delta_T$ [\\%%] & $\\delta_h$ [deg] & $\\delta_{lef}$ [deg] & $|\\dot V_T|$ [m/s$^2$] & $r_\\omega$ & $|\\Delta\\alpha|_{10\\,\\mathrm{s}}$ [deg] \\\\\n\\midrule\n');
for k = 1:n
    R = Results(k); s = R.tr.s;
    lef = sprintf('%.2f', s.dlef*r2d);
    if R.lim.lef_stop, lef = [lef '$^a$']; end
    fprintf(fid, 'FC%d & %s & %.2f & %.1f & %.2f & %.2f & %.1f & %.2f & %s & %s & %s & %s \\\\\n', ...
        k, thousands(R.h_ft), R.Mach, R.VT, R.qbar/1000, R.tr.row(2)*r2d, s.dT, s.dh*r2d, lef, ...
        sciTex(R.res.VTdot), sciTex(max(R.res.ang, R.res.rate)), sciTex(R.hold.alpha));
end
fprintf(fid, '\\bottomrule\n\\end{tabular}\n\n');
fprintf(fid, '\\smallskip\n{\\footnotesize $r_\\omega$: largest residual of $\\dot\\alpha,\\dot\\beta,\\dot\\phi,\\dot\\theta,\\dot\\psi$ [rad/s] and $\\dot p,\\dot q,\\dot r$ [rad/s$^2$] at trim. $|\\Delta\\alpha|_{10\\,\\mathrm{s}}$: largest change of $\\alpha$ in a 10 s nonlinear simulation with the controls held at trim.');
if any(arrayfun(@(R) R.lim.lef_stop, Results))
    fprintf(fid, '\n$^a$LEF on a stop: the scheduled and fixed-LEF linear models are identical.');
end
fprintf(fid, '}\n\\end{table}\n');
fclose(fid);

%% Local helpers
function t = sciTex(x)
% x as $a\times10^{b}$ for LaTeX
if x == 0, t = '0'; return; end
e = floor(log10(abs(x)));
m = round(x/10^e, 1);
if abs(m) >= 10, m = m/10; e = e + 1; end     % 9.96e-7 -> 1.0e-6, not 10.0e-7
t = sprintf('$%.1f\\times10^{%d}$', m, e);
end

function t = thousands(x)
% 20000 -> 20\,000
t = sprintf('%d', round(x));
if numel(t) > 3, t = [t(1:end-3) '\,' t(end-2:end)]; end
end
