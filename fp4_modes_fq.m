%% FP4 Steps 4-6: modal characteristics, flying/handling-qualities criteria, map
%  Step 4: identifies the five principal modes of every scheduled-LEF model
%  (A_LEF from fp4_trim_lin) and checks them against classical approximations.
%  Step 5: applies the MIL-F-8785C and CS-25 criteria (FQ structure).
%  Step 6: worst level and limiting criterion at every point (assessment map).
%  Input: FP4_TrimLin.mat. Output: FP4_ModesFQ.mat, figures/FP4_Poles.png,
%  FP4_CAP_Weissman.png, FP4_FHQ_Map.png and fp_report/tables/modes.tex,
%  static.tex, assessment.tex, map.tex.

init_F16;                                   % S, b, cbar, Ixx, Iyy, Izz, Ixz
here = fileparts(mfilename('fullpath'));
load(fullfile(here, 'FP4_TrimLin.mat'));    % cfg, Results, A_LEF, B_LEF, A_Fixed, B_Fixed
figDir = fullfile(here, 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end
n = length(Results);

%% Step 4: identify and characterize the five principal modes (scheduled LEF)
Modes = struct([]);
for k = 1:n
    A  = A_LEF(:,:,k);
    VT = Results(k).VT;
    h  = Results(k).h_ft * 0.3048;
    g  = 9.80665 * (6.371e6 / (6.371e6 + h))^2;
    md = identifyModes(A, VT);

    % Physics checks with classical approximations (Lectures 6-7):
    %   phugoid (Lanchester)      wn ~ sqrt(2) g / VT
    %   short period (alpha, q)   s^2 - (a22 + a33) s + (a22 a33 - a23 a32) = 0
    %   roll subsidence           tau ~ -1/Lp, Lp = a66 - (Ixz/Ixx) a76
    md.chk.ph_wn   = sqrt(2) * g / VT;
    sp2            = roots([1, -(A(2,2) + A(3,3)), A(2,2)*A(3,3) - A(2,3)*A(3,2)]);
    md.chk.sp_wn   = abs(sp2(1));
    md.chk.sp_zeta = -real(sp2(1)) / abs(sp2(1));
    md.chk.roll_tau = -1 / (A(6,6) - (Ixz/Ixx)*A(7,6));
    Modes = [Modes, md]; %#ok<AGROW>
end

fprintf('\n=== MODAL CHARACTERISTICS (SCHEDULED LEF) ===\n');
fprintf('ID   SP wn  zeta  (2-DOF)        Phugoid wn  zeta  T[s]   (Lanchester wn)   DR wn  zeta    Roll tau (-1/Lp)   Spiral tau  t_half\n');
for k = 1:n
    mk = Modes(k);
    fprintf('FC%d  %5.2f %5.3f (%4.2f %5.3f)   %6.3f %5.3f %6.1f (%6.3f)            %5.2f %5.3f   %5.3f (%5.3f)      %6.1f  %6.1f\n', ...
        k, mk.sp.wn, mk.sp.zeta, mk.chk.sp_wn, mk.chk.sp_zeta, mk.ph.wn, mk.ph.zeta, mk.ph.T, mk.chk.ph_wn, ...
        mk.dr.wn, mk.dr.zeta, mk.roll.tau, mk.chk.roll_tau, mk.spir.tau, mk.spir.thalf);
end
shares = [arrayfun(@(x) min(x.share(1:2)), Modes); arrayfun(@(x) max(x.share(3:5)), Modes)];
fprintf('Longitudinal share of the eigenvectors: longitudinal modes >= %.3f, lateral modes <= %.3f\n', ...
    min(shares(1,:)), max(shares(2,:)));

writeModeTable(fullfile(here, 'fp_report', 'tables', 'modes.tex'), Modes, shares);

%% Step 5: flying/handling-qualities criteria (see fp_report/tables/criteria_matrix.tex)
%  MIL-F-8785C applied directly: Class IV, Category A = air-to-air combat (CO),
%  Category B = climb/cruise. CS-25 Subpart B only as a non-binding comparison.
%  Bare airframe with the LEF schedule, controls fixed. Static derivatives from
%  A_LEF (as flown); fixed-LEF values are kept for comparison.

% Speed-stability proxy (M4, C2): gradient of the trim stabilator with speed at
% each altitude; positive = more nose-down (trailing-edge-down) stabilator to fly faster
dhTrim = arrayfun(@(R) R.tr.s.dh, Results) * 180/pi;      % deg
VTall  = [Results.VT];
hAll   = [Results.h_ft];
ddhdV  = zeros(1, n);                                     % deg per m/s
for hu = unique(hAll)
    ii = find(hAll == hu);
    [~, o] = sort(VTall(ii));  ii = ii(o);
    ddhdV(ii) = gradient(dhTrim(ii), VTall(ii));
end

FQ = struct([]);
for k = 1:n
    A  = A_LEF(:,:,k);   B = B_LEF(:,:,k);   Af = A_Fixed(:,:,k);
    VT = Results(k).VT;  qbar = Results(k).qbar;  alpha1 = Results(k).tr.row(2);
    h  = Results(k).h_ft * 0.3048;
    g  = 9.80665 * (6.371e6 / (6.371e6 + h))^2;
    md = Modes(k);
    f  = struct();
    f.id = sprintf('FC%d', k);

    % Static derivatives: Lecture 5 definitions, I_xz coupling removed in the roll and yaw rows
    f.Cma       = Iyy / (qbar*S*cbar) * A(3,2);
    f.Cma_fixed = Iyy / (qbar*S*cbar) * Af(3,2);
    [f.Clb,  f.Cnb]  = latDeriv(A(:,5), qbar, S, b, Ixx, Izz, Ixz);    % sideslip column
    [f.Clda, f.Cnda] = latDeriv(B(:,3), qbar, S, b, Ixx, Izz, Ixz);    % aileron column
    f.ddhdV = ddhdV(k);

    % Short-period frequency: CAP = wsp^2/(n/alpha), n/alpha ~ -VT a22 / g
    f.n_alpha = -VT * A(2,2) / g;
    f.CAP     = md.sp.wn^2 / f.n_alpha;

    % MIL-F-8785C levels [SP damping, CAP, phugoid, Dutch roll, roll, spiral]; 4 = Level 3 not met
    for cg = 'AB'
        f.lev.(cg) = [levSP(md.sp.zeta, cg), levCAP(f.CAP, md.sp.wn, cg), levPH(md.ph), ...
                      levDR(md.dr, cg), levRoll(md.roll.tau, cg), levSpiral(md.spir, cg)];
        f.marg.(cg) = l1Margins(md, f.CAP, cg);
    end
    lonRe   = max(real([md.sp.lam md.ph.lam]));
    f.M4    = f.ddhdV > 0 && lonRe < 0;                    % no aperiodic speed divergence, stable gradient
    f.M8    = f.Cnb > 0 && f.Clb < 0;

    % CS-25 Subpart B, comparative
    R = Results(k);
    f.C1 = R.res.VTdot < 1e-6 && max(R.res.ang, R.res.rate) < 1e-5 && R.lim.dh_margin > 0 && R.lim.dT <= 100;
    f.C2 = f.ddhdV > 0 && f.Cma < 0;                       % stable sense only; no stick-force model
    f.C3 = f.Cnb > 0 && f.Clb < 0;
    f.C4 = md.sp.zeta >= 0.18;                             % AC 25-7D 7.4.1.1.2: 1/10 amplitude in ~2 cycles
    f.C5 = md.dr.zeta > 0;
    f.resMax   = max([R.res.VTdot, R.res.ang, R.res.rate]);
    f.dhMargin = R.lim.dh_margin;

    % Lecture 8 departure screening (Weissman)
    f.Cnb_dyn = f.Cnb*cos(alpha1) - (Izz/Ixx)*f.Clb*sin(alpha1);
    f.LCDP    = f.Cnb - f.Clb*(f.Cnda/f.Clda);

    % Mode values kept in the layout used by the figures and fp4_validation
    f.lam  = struct('sp', md.sp.lam, 'ph', md.ph.lam, 'dr', md.dr.lam, 'roll', md.roll.lam, 'spir', md.spir.lam);
    f.wn   = struct('sp', md.sp.wn, 'ph', md.ph.wn, 'dr', md.dr.wn);
    f.zeta = struct('sp', md.sp.zeta, 'ph', md.ph.zeta, 'dr', md.dr.zeta);
    f.tau  = struct('roll', md.roll.tau, 'spir', md.spir.tau);
    FQ = [FQ, f]; %#ok<AGROW>
end
if any([FQ.n_alpha] < 3.6)
    fprintf('Note: n/alpha < 3.6 g/rad at some point; the frequency floors of Fig. 1 may govern there.\n');
end

fprintf('\n=== FLYING & HANDLING QUALITIES (MIL-F-8785C levels: SP CAP Ph DR Roll Spiral; 4 = Level 3 not met) ===\n');
fprintf('ID   Cma(sched/fixed)   Clb     Cnb    dδh/dV   n/a    CAP    phi/beta  Cat A        Cat B        CS-25 C1-C5   Cnb,dyn  LCDP\n');
for k = 1:n
    f = FQ(k);
    fprintf('FC%d  %6.3f / %6.3f  %6.3f  %6.3f  %6.3f  %5.2f  %5.3f  %5.2f    %s  %s  %d%d%d%d%d         %5.3f   %5.3f\n', ...
        k, f.Cma, f.Cma_fixed, f.Clb, f.Cnb, f.ddhdV, f.n_alpha, f.CAP, Modes(k).dr.phib, ...
        sprintf('%d', f.lev.A), sprintf('%d', f.lev.B), f.C1, f.C2, f.C3, f.C4, f.C5, f.Cnb_dyn, f.LCDP);
end

writeStaticTable(fullfile(here, 'fp_report', 'tables', 'static.tex'), FQ, Modes);
writeAssessmentTable(fullfile(here, 'fp_report', 'tables', 'assessment.tex'), FQ, Modes);

%% Step 6: flight-condition assessment map
%  Worst MIL-F-8785C level at each point and the criterion that limits it; where
%  every criterion is Level 1, the criterion closest to its Level 1 boundary.
critName = {'SP damping', 'CAP', 'phugoid', 'Dutch roll', 'roll mode', 'spiral'};
for k = 1:n
    for cg = 'AB'
        L = FQ(k).lev.(cg);  mg = FQ(k).marg.(cg);
        worst = max(L);
        cand = find(L == worst);
        [~, j] = min(mg(cand));
        FQ(k).map.(cg) = struct('level', worst, 'crit', cand(j), 'margin', mg(cand(j)));
    end
end
fprintf('\n=== F&HQ MAP (worst level, limiting criterion, margin to Level 1) ===\n');
for k = 1:n
    a = FQ(k).map.A;  bb = FQ(k).map.B;
    fprintf('FC%d  h=%5.0f ft  M=%.2f   Cat A: L%d %-11s (%+5.0f%%)   Cat B: L%d %-11s (%+5.0f%%)\n', k, Results(k).h_ft, ...
        Results(k).Mach, a.level, critName{a.crit}, 100*a.margin, bb.level, critName{bb.crit}, 100*bb.margin);
end
writeMapTable(fullfile(here, 'fp_report', 'tables', 'map.tex'), FQ, Results, critName);
plotMap(fullfile(figDir, 'FP4_FHQ_Map.png'), FQ, Results, critName);

save(fullfile(here, 'FP4_ModesFQ.mat'), 'cfg', 'Results', 'Modes', 'FQ');

%% Figures
cols = lines(n);

figure('Position', [100 100 1080 430]);
subplot(1,2,1); hold on; grid on;
for k = 1:n
    l = FQ(k).lam;
    plot(real([l.sp, conj(l.sp)]), imag([l.sp, conj(l.sp)]), 'o', 'Color', cols(k,:), 'MarkerFaceColor', cols(k,:), 'DisplayName', FQ(k).id);
    plot(real([l.dr, conj(l.dr)]), imag([l.dr, conj(l.dr)]), '^', 'Color', cols(k,:), 'MarkerFaceColor', cols(k,:), 'HandleVisibility', 'off');
    plot(real(l.roll), 0, 's', 'Color', cols(k,:), 'MarkerFaceColor', cols(k,:), 'HandleVisibility', 'off');
end
xline(0, 'k--', 'HandleVisibility', 'off');
xlabel('Re(\lambda) [1/s]'); ylabel('Im(\lambda) [rad/s]');
title('Fast Modes (Circle: Short Period, Triangle: Dutch Roll, Square: Roll)');
legend('Location', 'northwest');

subplot(1,2,2); hold on; grid on;
for k = 1:n
    l = FQ(k).lam;
    plot(real([l.ph, conj(l.ph)]), imag([l.ph, conj(l.ph)]), 'o', 'Color', cols(k,:), 'MarkerFaceColor', cols(k,:), 'DisplayName', FQ(k).id);
    plot(real(l.spir), 0, 's', 'Color', cols(k,:), 'MarkerFaceColor', cols(k,:), 'HandleVisibility', 'off');
end
xline(0, 'k--', 'HandleVisibility', 'off');
slowRe = arrayfun(@(f) min(real([f.lam.ph f.lam.spir])), FQ);
xlim([1.1*min(slowRe), 0.001]);
xlabel('Re(\lambda) [1/s]'); ylabel('Im(\lambda) [rad/s]');
title('Slow Modes (Circle: Phugoid, Square: Spiral)');
legend('Location', 'northwest');
saveas(gcf, fullfile(figDir, 'FP4_Poles.png'));

figure('Position', [100 100 1080 430]);
subplot(1,2,1); hold on; grid on;
rectangle('Position', [0.30, 0.085, 1.70, 3.515], 'EdgeColor', 'b', 'LineStyle', '--', 'LineWidth', 1.2);
rectangle('Position', [0.35, 0.280, 0.95, 3.320], 'EdgeColor', 'r', 'LineStyle', '-', 'LineWidth', 1.2);
for k = 1:n
    plot(FQ(k).zeta.sp, FQ(k).CAP, 'o', 'Color', cols(k,:), 'MarkerFaceColor', cols(k,:), 'MarkerSize', 7, 'DisplayName', FQ(k).id);
end
set(gca, 'YScale', 'log'); xlim([0.15 2.15]); ylim([0.05 20]);
text(1.45, 2.60, 'Cat B Level 1', 'Color', 'b', 'FontWeight', 'bold');
text(0.65, 2.30, 'Cat A Level 1', 'Color', 'r', 'FontWeight', 'bold');
xlabel('\zeta_{sp}'); ylabel('CAP [rad/s^2/g]');
yline(0.16, 'r-.', 'LineWidth', 1.0, 'HandleVisibility', 'off');
text(1.02, 0.185, 'Cat A Levels 2-3 lower limit', 'Color', 'r');
title('Short-period CAP and damping (MIL-F-8785C)');
legend('Location', 'northeast', 'NumColumns', 3);

subplot(1,2,2); hold on; grid on;
for k = 1:n
    plot(FQ(k).LCDP, FQ(k).Cnb_dyn, 'd', 'Color', cols(k,:), 'MarkerFaceColor', cols(k,:), 'MarkerSize', 7, 'DisplayName', FQ(k).id);
end
xline(0, 'k--', 'HandleVisibility', 'off');
yline(0, 'k--', 'HandleVisibility', 'off');
xlim([-0.05 0.30]); ylim([-0.05 0.55]);
text(0.01, 0.51, 'Region A (Departure Resistant)', 'FontWeight', 'bold', 'Color', [0 0.45 0]);
xlabel('LCDP'); ylabel('C_{n\beta,dyn}');
title('Weissman Departure Susceptibility');
legend('Location', 'southeast');
saveas(gcf, fullfile(figDir, 'FP4_CAP_Weissman.png'));

%% Local functions: modes
function md = identifyModes(A, VT)
% Five principal modes of the wind-axis model x = [VT alpha q theta beta p r phi].
% Each eigenvalue is assigned by the share of its eigenvector in the
% longitudinal states (VT scaled by 1/VT, so that every state is in rad or rad/s):
% the four eigenvalues with the largest share are longitudinal. Of these, the
% pair with the larger magnitude is the short period, the other the phugoid.
% Of the lateral-directional eigenvalues, the complex pair is the Dutch roll,
% the faster real root the roll mode and the slower one the spiral mode.
[V, D] = eig(A);
lam = diag(D);
V(1,:) = V(1,:) / VT;
share = sum(abs(V(1:4,:)).^2, 1) ./ sum(abs(V).^2, 1);
[~, idx] = sort(share, 'descend');
lon = lam(idx(1:4));   shLon = share(idx(1:4));
lat = lam(idx(5:8));   shLat = share(idx(5:8));

[~, o] = sort(abs(lon), 'descend');
if any(abs(imag(lon)) < 1e-9)
    error('identifyModes: a longitudinal root is real; the short period or phugoid has split.');
end
cx = abs(imag(lat)) > 1e-9;
if nnz(cx) ~= 2
    error('identifyModes: expected one complex lateral pair (Dutch roll) and two real roots.');
end
re = find(~cx);
[~, o2] = sort(abs(real(lat(re))), 'descend');

md.sp   = modeProps(upperMember(lon(o(1:2))));
md.ph   = modeProps(upperMember(lon(o(3:4))));
md.dr   = modeProps(upperMember(lat(cx)));
jdr = idx(4 + find(cx & imag(lat) > 0, 1));
md.dr.phib = abs(V(8,jdr)) / abs(V(5,jdr));      % |phi/beta| of the Dutch roll
md.roll = modeProps(real(lat(re(o2(1)))));
md.spir = modeProps(real(lat(re(o2(2)))));
md.share = [mean(shLon(o(1:2))), mean(shLon(o(3:4))), mean(shLat(cx)), shLat(re(o2(1))), shLat(re(o2(2)))];
end

function l = upperMember(pair)
% Member of a complex pair with positive imaginary part
[~, i] = max(imag(pair));
l = pair(i);
end

function p = modeProps(lam)
% Natural frequency, damping ratio, period, time constant and time to half or double amplitude
p.lam   = lam;
p.wn    = abs(lam);
p.zeta  = -real(lam) / abs(lam);
p.T     = 2*pi / abs(imag(lam));          % Inf for a real root
p.tau   = -1 / real(lam);
p.thalf = NaN;  p.t2 = NaN;
if real(lam) < 0, p.thalf = log(2) / -real(lam); else, p.t2 = log(2) / real(lam); end
if imag(lam) == 0, p.wn = NaN; p.zeta = NaN; p.T = NaN; end
end

function writeModeTable(file, Modes, shares)
% fp_report/tables/modes.tex: one row per flight condition, longitudinal and lateral-directional panels
fid = fopen(file, 'w');
fprintf(fid, '%% Written by fp4_modes_fq.m - do not edit by hand\n');
fprintf(fid, '\\begin{table}[hbt!]\n\\caption{\\label{tab:modes} Modes of the scheduled-LEF linear models; $\\lambda$ in s$^{-1}$, $\\omega_n$ in rad/s, times in s}\n');
fprintf(fid, '\\centering\n\\footnotesize\n\\setlength{\\tabcolsep}{4pt}\n');
fprintf(fid, '\\begin{tabular}{lcccccccc}\n\\toprule\n');
fprintf(fid, ' & \\multicolumn{3}{c}{Short period} & \\multicolumn{5}{c}{Phugoid} \\\\\n\\cmidrule(lr){2-4}\\cmidrule(lr){5-9}\n');
fprintf(fid, 'ID & $\\lambda$ & $\\omega_n$ & $\\zeta$ & $\\lambda$ & $\\omega_n$ & $\\zeta$ & $T$ & $t_{1/2}$ \\\\\n\\midrule\n');
for k = 1:numel(Modes)
    md = Modes(k);
    fprintf(fid, 'FC%d & %s & %.2f & %.3f & %s & %.3f & %.3f & %.1f & %.1f \\\\\n', k, ...
        cplxTex(md.sp.lam, 2), md.sp.wn, md.sp.zeta, cplxTex(md.ph.lam, 4), md.ph.wn, md.ph.zeta, md.ph.T, md.ph.thalf);
end
fprintf(fid, '\\midrule\n & \\multicolumn{4}{c}{Dutch roll} & \\multicolumn{2}{c}{Roll} & \\multicolumn{2}{c}{Spiral} \\\\\n');
fprintf(fid, '\\cmidrule(lr){2-5}\\cmidrule(lr){6-7}\\cmidrule(lr){8-9}\n');
fprintf(fid, 'ID & $\\lambda$ & $\\omega_n$ & $\\zeta$ & $t_{1/2}$ & $\\lambda$ & $\\tau$ & $\\lambda$ & $t_{1/2}$ \\\\\n\\midrule\n');
for k = 1:numel(Modes)
    md = Modes(k);
    fprintf(fid, 'FC%d & %s & %.2f & %.3f & %.2f & %.3f & %.3f & %.4f & %.1f \\\\\n', k, ...
        cplxTex(md.dr.lam, 2), md.dr.wn, md.dr.zeta, md.dr.thalf, real(md.roll.lam), md.roll.tau, real(md.spir.lam), md.spir.thalf);
end
fprintf(fid, '\\bottomrule\n\\end{tabular}\n\n\\smallskip\n');
if min(shares(1,:)) > 0.999 && max(shares(2,:)) < 0.001
    txt = 'in wings-level flight the short-period and phugoid eigenvectors lie entirely in the longitudinal states and the other three entirely in the lateral-directional states';
else
    txt = sprintf('longitudinal share $\\ge %.3f$ for the short period and phugoid, $\\le %.3f$ for the lateral-directional modes', ...
        min(shares(1,:)), max(shares(2,:)));
end
allRe = arrayfun(@(x) max(real([x.sp.lam x.ph.lam x.dr.lam x.roll.lam x.spir.lam])), Modes);
if all(allRe < 0), txt = [txt '. All modes are stable']; end
fprintf(fid, '{\\footnotesize Modes assigned by the share of the eigenvectors in the longitudinal states ($\\Delta V_T$ scaled by $1/V_T$); %s.}\n', txt);
fprintf(fid, '\\end{table}\n');
fclose(fid);
end

function t = cplxTex(lam, nd)
% Upper member of a complex pair as $a \pm bj$ with nd decimals
f = sprintf('%%.%df', nd);
t = sprintf(['$' f '\\pm ' f 'j$'], real(lam), abs(imag(lam)));
end

%% Local functions: derivatives
function [Cl, Cn] = latDeriv(col, qbar, S, b, Ixx, Izz, Ixz)
% Nondimensional roll and yaw derivatives from one column of A or B:
% L = a6k - (Ixz/Ixx) a7k, N = a7k - (Ixz/Izz) a6k (Lecture 6), then Cl = Ixx L/(qbar S b)
L  = col(6) - (Ixz/Ixx)*col(7);
N  = col(7) - (Ixz/Izz)*col(6);
Cl = Ixx * L / (qbar*S*b);
Cn = Izz * N / (qbar*S*b);
end

%% Local functions: MIL-F-8785C levels (4 = Level 3 not met)
function L = levSP(z, cg)
% 3.2.2.1.2, Table IV: short-period damping ratio
if cg == 'A', lo = [0.35 0.25 0.15]; hi = [1.30 2.00 Inf];
else,          lo = [0.30 0.20 0.15]; hi = [2.00 2.00 Inf]; end
L = find(z >= lo & z <= hi, 1);
if isempty(L), L = 4; end
end

function L = levCAP(CAP, wsp, cg)
% 3.2.2.1.1, Figs. 1 (Cat. A) and 2 (Cat. B): CAP lines; Levels 2 and 3 share the lower line.
% Cat. A Level 1 also needs wsp >= 1.0 rad/s.
if cg == 'A', lo = [0.28 0.16 0.16];   hi = [3.6 10 Inf]; wmin = [1.0 0 0];
else,          lo = [0.085 0.038 0.038]; hi = [3.6 10 Inf]; wmin = [0 0 0]; end
L = find(CAP >= lo & CAP <= hi & wsp >= wmin, 1);
if isempty(L), L = 4; end
end

function L = levPH(ph)
% 3.2.1.2: phugoid
if ph.zeta >= 0.04, L = 1; elseif ph.zeta >= 0, L = 2; elseif ph.t2 >= 55, L = 3; else, L = 4; end
end

function L = levDR(dr, cg)
% 3.3.1.1, Table VI (Class IV): [min zeta, min zeta*wn, min wn]; Cat. A row for air-to-air
% combat (CO). The minimum zeta*wn is raised when wn^2 |phi/beta| > 20 (rad/s)^2.
x = max(dr.wn^2 * dr.phib - 20, 0);
if cg == 'A', r1 = [0.40, 0, 1.0]; else, r1 = [0.08, 0.15, 0.4]; end
req = {r1 + [0, 0.014*x, 0], [0.02, 0.05 + 0.009*x, 0.4], [0, 0.005*x, 0.4]};
L = 4;
for lv = 3:-1:1
    r = req{lv};
    if dr.zeta >= r(1) && dr.zeta*dr.wn >= r(2) && dr.wn >= r(3), L = lv; end
end
end

function L = levRoll(tau, cg)
% 3.3.1.2, Table VII (Class IV): maximum roll-mode time constant
if cg == 'A', lim = [1.0 1.4 10]; else, lim = [1.4 3.0 10]; end
L = find(tau <= lim, 1);
if isempty(L), L = 4; end
end

function L = levSpiral(sp, cg)
% 3.3.1.3, Table VIII: minimum time to double bank angle (a stable spiral meets Level 1)
if real(sp.lam) < 0, L = 1; return; end
if cg == 'A', lim = [12 8 4]; else, lim = [20 8 4]; end
L = find(sp.t2 >= lim, 1);
if isempty(L), L = 4; end
end

function m = l1Margins(md, CAP, cg)
% Relative distance to the Level 1 boundary for [SP, CAP, phugoid, Dutch roll, roll, spiral];
% negative = outside Level 1, Inf = no boundary (stable spiral)
lo = @(v, b) (v - b) / b;           % lower bound b
hi = @(v, b) (b - v) / b;           % upper bound b
if cg == 'A', zs = [0.35 1.30]; cp = 0.28;  wmin = 1.0; dr = [0.40 0 1.0];    tR = 1.0; t2 = 12;
else,         zs = [0.30 2.00]; cp = 0.085; wmin = 0;   dr = [0.08 0.15 0.4]; tR = 1.4; t2 = 20; end
m = Inf(1, 6);
m(1) = min(lo(md.sp.zeta, zs(1)), hi(md.sp.zeta, zs(2)));
m(2) = min(lo(CAP, cp), hi(CAP, 3.6));
if wmin > 0, m(2) = min(m(2), lo(md.sp.wn, wmin)); end
m(3) = lo(md.ph.zeta, 0.04);
x  = max(md.dr.wn^2 * md.dr.phib - 20, 0);
zw = dr(2) + 0.014*x;
m(4) = min(lo(md.dr.zeta, dr(1)), lo(md.dr.wn, dr(3)));
if zw > 0, m(4) = min(m(4), lo(md.dr.zeta*md.dr.wn, zw)); end
m(5) = hi(md.roll.tau, tR);
if real(md.spir.lam) > 0, m(6) = lo(md.spir.t2, t2); end
end

%% Local functions: static derivatives table
function writeStaticTable(file, FQ, Modes)
% fp_report/tables/static.tex: derivatives and criterion inputs at every point
fid = fopen(file, 'w');
fprintf(fid, '%% Written by fp4_modes_fq.m - do not edit by hand\n');
fprintf(fid, '\\begin{table}[hbt!]\n\\caption{\\label{tab:static} Static derivatives and criterion inputs (scheduled LEF; fixed-LEF $C_{m_\\alpha}$ for comparison); derivatives in rad$^{-1}$}\n');
fprintf(fid, '\\centering\n\\footnotesize\n\\setlength{\\tabcolsep}{4pt}\n\\begin{tabular}{lccccccccc}\n\\toprule\n');
fprintf(fid, 'ID & $C_{m_\\alpha}$ & $C_{m_\\alpha}$, LEF fixed & $C_{l_\\beta}$ & $C_{n_\\beta}$ & $d\\delta_h/dV_T$ [deg/(m/s)] & $n/\\alpha$ [g/rad] & CAP [rad/s$^2$/g] & $|\\phi/\\beta|_d$ & $\\omega_{nd}^2|\\phi/\\beta|_d$ \\\\\n\\midrule\n');
for k = 1:numel(FQ)
    f = FQ(k);  dr = Modes(k).dr;
    fprintf(fid, '%s & %.3f & %.3f & %.3f & %.3f & %.3f & %.2f & %.3f & %.2f & %.1f \\\\\n', f.id, f.Cma, f.Cma_fixed, ...
        f.Clb, f.Cnb, f.ddhdV, f.n_alpha, f.CAP, dr.phib, dr.wn^2*dr.phib);
end
fprintf(fid, '\\bottomrule\n\\end{tabular}\n\\end{table}\n');
fclose(fid);
end

%% Local functions: comparative assessment table
function writeAssessmentTable(file, FQ, Modes)
% fp_report/tables/assessment.tex: one row per criterion of the criteria matrix
pick = @(fn) arrayfun(fn, Modes);
zsp = pick(@(x) x.sp.zeta);   zph = pick(@(x) x.ph.zeta);   zdr = pick(@(x) x.dr.zeta);
tR  = pick(@(x) x.roll.tau);  tS  = pick(@(x) x.spir.thalf);
levA = cell2mat(arrayfun(@(f) f.lev.A(:), FQ, 'UniformOutput', false));   % 6 criteria x n points
levB = cell2mat(arrayfun(@(f) f.lev.B(:), FQ, 'UniformOutput', false));

rows = {
 'M1', '$\zeta_{sp}$',                              rangeTex(zsp, '%.2f'),                 levelText(levA(1,:)), levelText(levB(1,:)), ''
 'M2', 'CAP [rad/s$^2$/g]',                         rangeTex([FQ.CAP], '%.3f'),            levelText(levA(2,:)), levelText(levB(2,:)), '$n/\alpha\approx-V_Ta_{22}/g$'
 'M3', '$\zeta_{p}$',                               rangeTex(zph, '%.3f'),                 levelText(levA(3,:)), levelText(levB(3,:)), ''
 'M4', '$d\delta_h/dV_T$ [deg/(m/s)]',              rangeTex([FQ.ddhdV], '%.3f'),          verdictText([FQ.M4]), '',                    'trim gradient across the grid'
 'M5', '$\zeta_d$',                                 rangeTex(zdr, '%.3f'),                 levelText(levA(4,:)), levelText(levB(4,:)), '$|\phi/\beta|_d$ term included'
 'M6', '$\tau_R$ [s]',                              rangeTex(tR, '%.2f'),                  levelText(levA(5,:)), levelText(levB(5,:)), ''
 'M7', 'Spiral $t_{1/2}$ [s]',                      rangeTex(tS, '%.0f'),                  levelText(levA(6,:)), levelText(levB(6,:)), 'stable spiral'
 'M8', '$C_{n_\beta}$; $C_{l_\beta}$ [rad$^{-1}$]', [rangeTex([FQ.Cnb], '%.3f') '; ' rangeTex([FQ.Clb], '%.3f')], verdictText([FQ.M8]), '', ''
 };
civ = {
 'C1', 'Trim residual; $\delta_h$ margin',          sprintf('$r\\le %s$; $\\ge%.1f^\\circ$', sciTexA(max([FQ.resMax])), min([FQ.dhMargin])), verdictText([FQ.C1]), '', ''
 'C2', '$d\delta_h/dV_T$ sign; $C_{m_\alpha}$',     rangeTex([FQ.Cma], '%.3f'),            verdictText([FQ.C2], 'Stable sense'), '', 'no stick-force model'
 'C3', '$C_{n_\beta}$; $C_{l_\beta}$',              'as M8',                               verdictText([FQ.C3]), '', ''
 'C4', '$\zeta_{sp}$',                              rangeTex(zsp, '%.2f'),                 verdictText([FQ.C4]), '', 'AC 25-7D: $\zeta_{sp}\ge0.18$'
 'C5', '$\zeta_d$',                                 rangeTex(zdr, '%.3f'),                 verdictText([FQ.C5]), '', ''
 '--', 'Phugoid, roll mode, spiral, CAP',           '',                                    'No requirement', '', ''
 };
sup = {
 'W', '$C_{n_\beta,dyn}$; LCDP',                    [rangeTex([FQ.Cnb_dyn], '%.3f') '; ' rangeTex([FQ.LCDP], '%.3f')], regionText(FQ), '', 'Lecture 8 screening'
 };

fid = fopen(file, 'w');
fprintf(fid, '%% Written by fp4_modes_fq.m - do not edit by hand\n');
fprintf(fid, '\\begin{table}[hbt!]\n\\caption{\\label{tab:assessment} Comparative assessment over the six flight conditions (bare airframe with LEF schedule, controls fixed)}\n');
fprintf(fid, '\\centering\n\\footnotesize\n\\renewcommand{\\arraystretch}{1.1}\n');
fprintf(fid, '\\begin{tabularx}{\\textwidth}{@{}l p{3.0cm} l X X p{2.7cm}@{}}\n\\toprule\n');
fprintf(fid, 'ID & Quantity & Range over grid & MIL Cat.~A (CO) & MIL Cat.~B & Note \\\\\n\\midrule\n');
fprintf(fid, '\\multicolumn{6}{@{}l}{\\textit{MIL-F-8785C (direct)}} \\\\\n');
writeRows(fid, rows);
fprintf(fid, '\\midrule\n\\multicolumn{6}{@{}l}{\\textit{CS-25 Subpart B (comparative, non-binding)}} \\\\\n');
writeRows(fid, civ);
fprintf(fid, '\\midrule\n\\multicolumn{6}{@{}l}{\\textit{Supplementary: departure screening}} \\\\\n');
writeRows(fid, sup);
fprintf(fid, '\\bottomrule\n\\end{tabularx}\n\\end{table}\n');
fclose(fid);
end

function writeRows(fid, rows)
% A row with an empty Cat. B cell spans both assessment columns
for i = 1:size(rows, 1)
    r = rows(i,:);
    if isempty(r{5})
        fprintf(fid, '%s & %s & %s & \\multicolumn{2}{l}{%s} & %s \\\\\n', r{1}, r{2}, r{3}, r{4}, r{6});
    else
        fprintf(fid, '%s & %s & %s & %s & %s & %s \\\\\n', r{:});
    end
end
end

function t = levelText(L)
% 'L1 (all)' or e.g. 'L1; L2 at FC4'
names = {'L1', 'L2', 'L3', 'Level 3 not met'};
u = mode(L);
t = names{u};
if all(L == u), t = [t ' (all)']; return; end
for v = unique(L(L ~= u))
    t = [t sprintf('; %s at %s', names{v}, fcList(find(L == v)))]; %#ok<AGROW>
end
end

function t = verdictText(ok, word)
% 'Met (all)' or 'Met; not met at FC4'
if nargin < 2, word = 'Met'; end
if all(ok), t = [word ' (all)'];
else, t = sprintf('%s; not met at %s', word, fcList(find(~ok))); end
end

function t = regionText(FQ)
reg = repmat('A', 1, numel(FQ));
for k = 1:numel(FQ)
    if FQ(k).Cnb_dyn > 0 && FQ(k).LCDP <= 0, reg(k) = 'B';
    elseif FQ(k).Cnb_dyn <= 0 && FQ(k).LCDP > 0, reg(k) = 'C';
    elseif FQ(k).Cnb_dyn <= 0, reg(k) = 'D'; end
end
if all(reg == 'A'), t = 'Region A (all)'; else, t = ['Regions ' reg]; end
end

function t = fcList(idx)
t = strjoin(arrayfun(@(i) sprintf('FC%d', i), idx, 'UniformOutput', false), ', ');
end

function t = rangeTex(x, fmt)
lo = min(x); hi = max(x);
if abs(hi - lo) < 0.5*10^-str2double(fmt(regexp(fmt, '\d'))), t = sprintf(['$' fmt '$'], lo);
else, t = sprintf(['$' fmt '$--$' fmt '$'], lo, hi); end
end

function t = sciTexA(x)
% x as a\times10^{b}, to be placed inside math mode
if x == 0, t = '0'; return; end
e = floor(log10(abs(x)));
m = round(x/10^e, 1);
if abs(m) >= 10, m = m/10; e = e + 1; end
t = sprintf('%.1f\\times10^{%d}', m, e);
end

%% Local functions: assessment map
function t = mapCell(mp, critName)
names = {'L1', 'L2', 'L3', 'L3 not met'};
if mp.level == 1, t = sprintf('L1, %s %+.0f\\%%', critName{mp.crit}, 100*mp.margin);
else,             t = sprintf('%s, %s', names{mp.level}, critName{mp.crit}); end
end

function t = diffText(f)
% Criteria where MIL Cat. A and CS-25 read the same quantity differently
civ = {'CS-25 met', 'no CS-25 req.', 'no CS-25 req.', 'CS-25 met', 'no CS-25 req.', 'no CS-25 req.'};
short = {'SP', 'CAP', 'phugoid', 'DR', 'roll', 'spiral'};
names = {'L1', 'L2', 'L3', 'L3 not met'};
t = {};
for i = find(f.lev.A > 1)
    t{end+1} = sprintf('%s: %s vs %s', short{i}, names{f.lev.A(i)}, civ{i}); %#ok<AGROW>
end
t = strjoin(t, '; ');
if isempty(t), t = '--'; end
end

function writeMapTable(file, FQ, Results, critName)
fid = fopen(file, 'w');
fprintf(fid, '%% Written by fp4_modes_fq.m - do not edit by hand\n');
fprintf(fid, '\\begin{table}[hbt!]\n\\caption{\\label{tab:map} Flight-condition assessment map: worst MIL-F-8785C level, the limiting criterion (margin to the Level 1 boundary where all criteria are Level 1) and the criteria read differently by MIL Cat.~A and CS-25}\n');
fprintf(fid, '\\centering\n\\footnotesize\n\\begin{tabularx}{\\textwidth}{@{}l r c l l X@{}}\n\\toprule\n');
fprintf(fid, 'ID & $h$ [ft] & $M$ & MIL Cat.~A (CO) & MIL Cat.~B & MIL Cat.~A vs CS-25 \\\\\n\\midrule\n');
for k = 1:numel(FQ)
    fprintf(fid, 'FC%d & %d & %.2f & %s & %s & %s \\\\\n', k, round(Results(k).h_ft), Results(k).Mach, ...
        mapCell(FQ(k).map.A, critName), mapCell(FQ(k).map.B, critName), diffText(FQ(k)));
end
fprintf(fid, '\\bottomrule\n\\end{tabularx}\n\\end{table}\n');
fclose(fid);
end

function plotMap(file, FQ, Results, critName)
% Altitude x Mach grid coloured by the worst level, one panel per category
col = [0.78 0.92 0.78; 1.00 0.93 0.62; 1.00 0.76 0.50; 0.95 0.55 0.55];
names = {'L1', 'L2', 'L3', 'L3 not met'};
Ms = unique([Results.Mach]);  hs = unique([Results.h_ft]);
figure('Position', [100 100 1080 380]);
cats = 'AB';  ttl = {'MIL-F-8785C Category A (air-to-air combat)', 'MIL-F-8785C Category B (climb, cruise)'};
for p = 1:2
    subplot(1,2,p); hold on;
    for k = 1:numel(FQ)
        i = find(Ms == Results(k).Mach);  j = find(hs == Results(k).h_ft);
        mp = FQ(k).map.(cats(p));
        rectangle('Position', [i-0.48, j-0.46, 0.96, 0.92], 'FaceColor', col(mp.level,:), 'EdgeColor', 'w');
        if mp.level == 1, s2 = sprintf('%s %+.0f%%', critName{mp.crit}, 100*mp.margin);
        else, s2 = critName{mp.crit}; end
        text(i, j, {sprintf('FC%d: %s', k, names{mp.level}), s2}, 'HorizontalAlignment', 'center', 'FontSize', 9);
    end
    set(gca, 'XTick', 1:numel(Ms), 'XTickLabel', compose('M %.2f', Ms), 'YTick', 1:numel(hs), ...
        'YTickLabel', compose('%d ft', round(hs)), 'XLim', [0.5 numel(Ms)+0.5], 'YLim', [0.5 numel(hs)+0.5]);
    box on; title(ttl{p});
end
saveas(gcf, file);
end
