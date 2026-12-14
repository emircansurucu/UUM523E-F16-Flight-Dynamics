%% FP4 Step 6: nonlinear validation of the linear modal predictions
%  At FC2 (well-behaved) and FC4 (limiting) the nonlinear model and the
%  scheduled-LEF linear model are excited with the same small control inputs:
%    stabilator doublet -> short period,  rudder doublet -> Dutch roll,
%    aileron pulse      -> roll subsidence.
%  The linear simulation includes the first-order surface actuators of the
%  nonlinear model (tau = 0.0495 s), so that the two differ only by the
%  linearization. Dutch-roll frequency/damping and the roll time constant are
%  estimated with the same method from both responses and compared with the
%  eigenvalues. Every test checks that the LEF stays off its 0-25 deg stops.
%  Input: FP4_TrimLin.mat, FP4_ModesFQ.mat. Output: FP4_Validation.mat,
%  figures/FP4_Val_*.png, fp_report/tables/validation.tex.

try, F16_6DOF([], [], [], 'term'); catch, end           % the model must not be compiled before sim()
init_F16;
warning('off', 'Simulink:Engine:InitStatesInArrayFormatShouldBeAvoided');
here = fileparts(mfilename('fullpath'));
load(fullfile(here, 'FP4_TrimLin.mat'));
load(fullfile(here, 'FP4_ModesFQ.mat'));
figDir = fullfile(here, 'figures');

val_r2d  = 180/pi;
val_list = [2, 4];
val_tauAct = 0.0495;                     % stabilator, aileron and rudder actuators [s]
val_amp  = struct('dh', 0.2, 'dr', 2.0, 'da', -0.5);    % deg; 0.2 deg keeps the FC2 LEF off its stop

Val = struct([]);
for val_idx = 1:numel(val_list)
    fc = val_list(val_idx);
    tr = Results(fc).tr;
    A  = A_LEF(:,:,fc);   B = B_LEF(:,:,fc);
    u0 = [tr.s.dh*val_r2d, tr.s.da*val_r2d, tr.s.dr*val_r2d, 0, tr.s.dT];   % dh da dr dsb [deg], dT [%]
    lef0 = tr.s.dlef*val_r2d;
    v = struct('id', sprintf('FC%d', fc));

    % Short period: stabilator doublet
    tEnd = 10;
    u = make_uExt(u0, tEnd, 1, val_amp.dh, 1, 1.5, true);
    v.Z_sp = sim_F16(tr, tEnd, u);
    [v.tl_sp, v.Xl_sp] = sim_lin(A, B, u, u0, tEnd, val_tauAct);
    qL = interp1(v.tl_sp, v.Xl_sp(:,3), v.Z_sp(:,1)) * val_r2d;
    qN = v.Z_sp(:,6) * val_r2d;
    v.sp_rmse    = sqrt(mean((qN - qL).^2));
    v.sp_rmseRel = v.sp_rmse / max(abs(qN));
    v.lef_sp     = lefRange(v.Z_sp(:,1), v.Z_sp(:,3) - v.Z_sp(1,3), lef0);

    % Dutch roll: rudder doublet
    tEnd = 12;
    u = make_uExt(u0, tEnd, 3, val_amp.dr, 0.5, 1.5, true);
    v.Z_dr = sim_F16(tr, tEnd, u);
    [v.tl_dr, v.Xl_dr] = sim_lin(A, B, u, u0, tEnd, val_tauAct);
    [v.dr_wn_nl,  v.dr_z_nl]  = fit_dutch_roll(v.Z_dr(:,1), v.Z_dr(:,4), 1.7);
    [v.dr_wn_lin, v.dr_z_lin] = fit_dutch_roll(v.tl_dr, v.Xl_dr(:,5), 1.7);
    v.lef_dr = lefRange(v.Z_dr(:,1), v.Z_dr(:,3) - v.Z_dr(1,3), lef0);

    % Roll subsidence: aileron pulse
    tEnd = 4.5;
    u = make_uExt(u0, tEnd, 2, val_amp.da, 0.5, 3.5, false);
    v.Z_rl = sim_F16(tr, tEnd, u);
    [v.tl_rl, v.Xl_rl] = sim_lin(A, B, u, u0, tEnd, val_tauAct);
    v.tau_nl  = fit_roll_tau(v.Z_rl(:,1), v.Z_rl(:,5), 0.5, 3.4);
    v.tau_lin = fit_roll_tau(v.tl_rl, v.Xl_rl(:,6), 0.5, 3.4);
    v.lef_rl  = lefRange(v.Z_rl(:,1), v.Z_rl(:,3) - v.Z_rl(1,3), lef0);

    % Eigenvalue predictions
    v.dr_wn_eig = Modes(fc).dr.wn;   v.dr_z_eig = Modes(fc).dr.zeta;   v.tau_eig = Modes(fc).roll.tau;
    v.lefOK = all([v.lef_sp v.lef_dr v.lef_rl] > 0 & [v.lef_sp v.lef_dr v.lef_rl] < 25);
    Val = [Val, v]; %#ok<AGROW>
end

fprintf('\n=== NONLINEAR MODAL VALIDATION (linear model with actuator lag) ===\n');
fprintf('ID   SP q RMSE [deg/s] (%% of peak)   DR wn eig/lin/NL      DR zeta eig/lin/NL      Roll tau eig/lin/NL [s]   LEF range [deg]\n');
for v = Val
    fprintf('%s  %6.3f (%4.1f%%)                %4.2f/%4.2f/%4.2f        %5.3f/%5.3f/%5.3f       %5.3f/%5.3f/%5.3f         %5.2f-%5.2f\n', ...
        v.id, v.sp_rmse, 100*v.sp_rmseRel, v.dr_wn_eig, v.dr_wn_lin, v.dr_wn_nl, v.dr_z_eig, v.dr_z_lin, v.dr_z_nl, ...
        v.tau_eig, v.tau_lin, v.tau_nl, min([v.lef_sp v.lef_dr v.lef_rl]), max([v.lef_sp v.lef_dr v.lef_rl]));
    if ~v.lefOK, fprintf('   WARNING: the LEF reaches a stop in a %s test; reduce the input.\n', v.id); end
end
save(fullfile(here, 'FP4_Validation.mat'), 'Val', 'val_amp', 'val_tauAct');
writeValidationTable(fullfile(here, 'fp_report', 'tables', 'validation.tex'), Val, val_amp);

%% Figures
linName = 'Linear (LEF sched., actuators)';
figure('Position', [100 100 1080 560]);
for val_idx = 1:numel(Val)
    v = Val(val_idx);  Z = v.Z_sp;  tl = v.tl_sp;  Xl = v.Xl_sp;
    subplot(2,2,2*val_idx-1); hold on; grid on;
    plot(Z(:,1), (Z(:,3)-Z(1,3))*val_r2d, 'b-', 'LineWidth', 1.4, 'DisplayName', 'Nonlinear 6-DOF');
    plot(tl, Xl(:,2)*val_r2d, 'r--', 'LineWidth', 1.4, 'DisplayName', linName);
    ylabel('\Delta\alpha [deg]'); title([v.id ' Short Period - \Delta\alpha']);
    if val_idx == 1, legend('Location', 'northeast'); else, xlabel('Time [s]'); end

    subplot(2,2,2*val_idx); hold on; grid on;
    plot(Z(:,1), Z(:,6)*val_r2d, 'b-', 'LineWidth', 1.4, 'DisplayName', 'Nonlinear 6-DOF');
    plot(tl, Xl(:,3)*val_r2d, 'r--', 'LineWidth', 1.4, 'DisplayName', linName);
    ylabel('q [deg/s]'); title([v.id ' Short Period - Pitch Rate q']);
    if val_idx == 2, xlabel('Time [s]'); end
end
saveas(gcf, fullfile(figDir, 'FP4_Val_Longitudinal.png'));

figure('Position', [100 100 1080 560]);
for val_idx = 1:numel(Val)
    v = Val(val_idx);
    subplot(2,2,2*val_idx-1); hold on; grid on;
    plot(v.Z_dr(:,1), v.Z_dr(:,4)*val_r2d, 'b-', 'LineWidth', 1.4, 'DisplayName', 'Nonlinear 6-DOF');
    plot(v.tl_dr, v.Xl_dr(:,5)*val_r2d, 'r--', 'LineWidth', 1.4, 'DisplayName', linName);
    ylabel('\beta [deg]'); title([v.id ' Dutch Roll - Sideslip \beta']);
    if val_idx == 1, legend('Location', 'northeast'); else, xlabel('Time [s]'); end

    subplot(2,2,2*val_idx); hold on; grid on;
    plot(v.Z_rl(:,1), v.Z_rl(:,5)*val_r2d, 'b-', 'LineWidth', 1.4, 'DisplayName', 'Nonlinear 6-DOF');
    plot(v.tl_rl, v.Xl_rl(:,6)*val_r2d, 'r--', 'LineWidth', 1.4, 'DisplayName', linName);
    ylabel('p [deg/s]'); title([v.id ' Roll Mode - Roll Rate p']);
    if val_idx == 2, xlabel('Time [s]'); end
end
saveas(gcf, fullfile(figDir, 'FP4_Val_Lateral.png'));

%% Local functions
function uExt = make_uExt(u0, tEnd, ch, amp, t1, t2, isDoublet)
% Control history [t dh da dr dsb dT] for sim_F16: doublet or pulse on channel ch
e = 1e-3;
up = u0; up(ch) = u0(ch) + amp;
if isDoublet
    tm = 0.5*(t1 + t2);
    um = u0; um(ch) = u0(ch) - amp;
    uExt = [0 u0; t1-e u0; t1 up; tm-e up; tm um; t2-e um; t2 u0; tEnd u0];
else
    uExt = [0 u0; t1-e u0; t1 up; t2-e up; t2 u0; tEnd u0];
end
end

function [t, X] = sim_lin(A, B, uExt, u0, tEnd, tauAct)
% Linear response dx = A x + B [dT; d_surf], RK4 with dt = 5 ms. The surface
% deflections follow the commands through first-order actuators (tauAct).
dt = 0.005;
t  = (0:dt:tEnd)';
N  = length(t);
Upts = [uExt(:,6) - u0(5), (uExt(:,2:4) - u0(1:3))*(pi/180)];   % [dT dh da dr], %, rad
z = zeros(11, 1);                        % 8 states and 3 surface deflections
X = zeros(N, 8);
for k = 1:N-1
    k1 = linRhs(t(k),        z,             A, B, uExt(:,1), Upts, tauAct);
    k2 = linRhs(t(k) + dt/2, z + dt/2*k1,   A, B, uExt(:,1), Upts, tauAct);
    k3 = linRhs(t(k) + dt/2, z + dt/2*k2,   A, B, uExt(:,1), Upts, tauAct);
    k4 = linRhs(t(k) + dt,   z + dt*k3,     A, B, uExt(:,1), Upts, tauAct);
    z  = z + dt/6*(k1 + 2*k2 + 2*k3 + k4);
    X(k+1,:) = z(1:8)';
end
end

function dz = linRhs(tt, z, A, B, tU, Upts, tauAct)
% Linear state equation with first-order surface actuators; throttle passed directly
uc = interp1(tU, Upts, tt, 'linear')';               % commands [dT dh da dr]
dz = [A*z(1:8) + B*[uc(1); z(9:11)];
      (uc(2:4) - z(9:11)) / tauAct];
end

function r = lefRange(t, dalpha, lef0)
% [min max] LEF command during a test: dlef = lef0 + 1.38 (2s+7.25)/(s+7.25) dalpha [deg]
% (the actuator only smooths it further)
da = dalpha * 180/pi;
z = 0; y = zeros(size(da));
for k = 1:numel(t)
    if k > 1, z = z + (t(k) - t(k-1)) * 7.25 * (da(k-1) - z); end
    y(k) = 2*da(k) - z;
end
r = lef0 + 1.38*[min(y), max(y)];
end

function [wn, zeta] = fit_dutch_roll(t, y, t0)
% Log decrement between the largest peak and the next peak at least 0.8 s later
tu = (t0 : 0.01 : min(t(end), t0 + 9.0))';
yu = interp1(t, y, tu);
yu = yu - mean(yu(end-100:end));
pk = find(yu(2:end-1) > yu(1:end-2) & yu(2:end-1) >= yu(3:end)) + 1;
pk = pk(yu(pk) > 0.05 * max(yu));
if numel(pk) < 2
    yu = -yu;
    pk = find(yu(2:end-1) > yu(1:end-2) & yu(2:end-1) >= yu(3:end)) + 1;
    pk = pk(yu(pk) > 0.05 * max(yu));
end
if numel(pk) < 2, wn = NaN; zeta = NaN; return; end
[~, i1] = max(yu(pk));
p1  = pk(i1);
rem = pk(tu(pk) > tu(p1) + 0.8);
if isempty(rem), wn = NaN; zeta = NaN; return; end
p2   = rem(1);
Td   = tu(p2) - tu(p1);
wd   = 2*pi / Td;
del  = log(yu(p1) / yu(p2));
zeta = del / sqrt(4*pi^2 + del^2);
wn   = wd / sqrt(1 - zeta^2);
end

function tau = fit_roll_tau(t, p, t1, t_ss)
% Time from the input to 63.2 % of the roll rate at t_ss
pa   = abs(p);
p_ss = interp1(t, pa, t_ss);
idx  = find(t >= t1 & pa >= 0.6321*p_ss, 1, 'first');
if isempty(idx), tau = NaN; else, tau = t(idx) - t1; end
end

function writeValidationTable(file, Val, amp)
fid = fopen(file, 'w');
fprintf(fid, '%% Written by fp4_validation.m - do not edit by hand\n');
fprintf(fid, '\\begin{table}[hbt!]\n\\caption{\\label{tab:validation} Nonlinear validation: eigenvalue prediction / linear response / nonlinear response}\n');
fprintf(fid, '\\centering\n\\footnotesize\n\\begin{tabular}{lcccc}\n\\toprule\n');
fprintf(fid, ' & Short period & \\multicolumn{2}{c}{Dutch roll} & Roll \\\\\n\\cmidrule(lr){2-2}\\cmidrule(lr){3-4}\\cmidrule(lr){5-5}\n');
fprintf(fid, 'ID & $q$ RMSE [deg/s] (\\%% of peak) & $\\omega_n$ [rad/s] & $\\zeta$ & $\\tau_R$ [s] \\\\\n\\midrule\n');
for v = Val
    fprintf(fid, '%s & %.3f (%.1f) & %.2f / %.2f / %.2f & %.3f / %.3f / %.3f & %.3f / %.3f / %.3f \\\\\n', ...
        v.id, v.sp_rmse, 100*v.sp_rmseRel, v.dr_wn_eig, v.dr_wn_lin, v.dr_wn_nl, ...
        v.dr_z_eig, v.dr_z_lin, v.dr_z_nl, v.tau_eig, v.tau_lin, v.tau_nl);
end
fprintf(fid, '\\bottomrule\n\\end{tabular}\n\n\\smallskip\n');
fprintf(fid, '{\\footnotesize Inputs: %.1f$^\\circ$ stabilator doublet, %.1f$^\\circ$ rudder doublet, %.1f$^\\circ$ aileron pulse. The linear model includes the surface actuators. $\\omega_n$, $\\zeta$ and $\\tau_R$ of the responses: log decrement of $\\beta$ and time to 63.2\\%% of $p$, applied to both responses.}\n', ...
    amp.dh, amp.dr, amp.da);
fprintf(fid, '\\end{table}\n');
fclose(fid);
end
