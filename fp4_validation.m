clear; clc;
for val_i = 1:3, try F16_6DOF([],[],[],'term'); catch, end, end
val_w = warning('off', 'all');
val_cleanW = onCleanup(@() warning(val_w));

init_F16;
load('FP4_TrimLin.mat');
load('FP4_ModesFQ.mat');
if ~exist('figures', 'dir'), mkdir('figures'); end

val_r2d  = 180/pi;
val_list = [2, 4];

fprintf('=== NONLINEAR MODAL VALIDATION (FC2 vs FC4) ===\n');
fprintf('ID   SP_q_RMSE[deg/s]   DR_wn(Lin/NL)   DR_zeta(Lin/NL)   Roll_tau(Lin/NL)[s]\n');
fprintf('-----------------------------------------------------------------------------\n');

for val_idx = 1:2
    fc_idx = val_list(val_idx);
    val_tr = Results(fc_idx).tr;
    val_A  = A_LEF(:,:,fc_idx);
    val_B  = B_LEF(:,:,fc_idx);
    val_u0 = [val_tr.s.dh*val_r2d, val_tr.s.da*val_r2d, val_tr.s.dr*val_r2d, 0, val_tr.s.dT];

    tEnd_sp = 10;
    u_sp = make_uExt(val_u0, tEnd_sp, 1, -0.5, 0.5, 1.5, true);
    Z_sp = sim_F16(val_tr, tEnd_sp, u_sp);
    [tl_sp, Xl_sp] = sim_lin(val_A, val_B, u_sp, val_u0, tEnd_sp);
    q_lin_i = interp1(tl_sp, Xl_sp(:,3)*val_r2d, Z_sp(:,1));
    sp_rmse = sqrt(mean((Z_sp(:,6)*val_r2d - q_lin_i).^2));

    tEnd_dr = 12;
    u_dr = make_uExt(val_u0, tEnd_dr, 3, 2.0, 0.5, 1.5, true);
    Z_dr = sim_F16(val_tr, tEnd_dr, u_dr);
    [tl_dr, Xl_dr] = sim_lin(val_A, val_B, u_dr, val_u0, tEnd_dr);
    [wn_dr_nl, z_dr_nl] = fit_dutch_roll(Z_dr(:,1), Z_dr(:,4), 1.7);

    tEnd_rl = 4.5;
    u_rl = make_uExt(val_u0, tEnd_rl, 2, -0.5, 0.5, 3.5, false);
    Z_rl = sim_F16(val_tr, tEnd_rl, u_rl);
    [tl_rl, Xl_rl] = sim_lin(val_A, val_B, u_rl, val_u0, tEnd_rl);
    tau_r_nl = fit_roll_tau(Z_rl(:,1), Z_rl(:,5), 0.5, 3.4);

    Val(val_idx).id = sprintf('FC%d', fc_idx);
    Val(val_idx).Z_sp = Z_sp; Val(val_idx).tl_sp = tl_sp; Val(val_idx).Xl_sp = Xl_sp;
    Val(val_idx).Z_dr = Z_dr; Val(val_idx).tl_dr = tl_dr; Val(val_idx).Xl_dr = Xl_dr;
    Val(val_idx).Z_rl = Z_rl; Val(val_idx).tl_rl = tl_rl; Val(val_idx).Xl_rl = Xl_rl;
    Val(val_idx).sp_rmse  = sp_rmse;
    Val(val_idx).wn_dr_nl = wn_dr_nl;
    Val(val_idx).z_dr_nl  = z_dr_nl;
    Val(val_idx).tau_r_nl = tau_r_nl;

    fprintf('FC%d       %6.3f        %4.2f / %4.2f      %5.3f / %5.3f        %5.3f / %5.3f\n', ...
        fc_idx, sp_rmse, FQ(fc_idx).wn.dr, wn_dr_nl, FQ(fc_idx).zeta.dr, z_dr_nl, FQ(fc_idx).tau.roll, tau_r_nl);
end

save('FP4_Validation.mat', 'Val');

figure('Position', [100 100 1080 560]);
for val_idx = 1:2
    Z = Val(val_idx).Z_sp; tl = Val(val_idx).tl_sp; Xl = Val(val_idx).Xl_sp;
    subplot(2,2,2*val_idx-1); hold on; grid on;
    plot(Z(:,1), (Z(:,3)-Z(1,3))*val_r2d, 'b-', 'LineWidth', 1.4, 'DisplayName', 'Nonlinear 6-DOF');
    plot(tl, Xl(:,2)*val_r2d, 'r--', 'LineWidth', 1.4, 'DisplayName', 'Linear (LEF Sched.)');
    ylabel('\Delta\alpha [deg]'); title([Val(val_idx).id ' Short Period - \Delta\alpha']);
    if val_idx == 1, legend('Location', 'northeast'); else, xlabel('Time [s]'); end

    subplot(2,2,2*val_idx); hold on; grid on;
    plot(Z(:,1), Z(:,6)*val_r2d, 'b-', 'LineWidth', 1.4, 'DisplayName', 'Nonlinear 6-DOF');
    plot(tl, Xl(:,3)*val_r2d, 'r--', 'LineWidth', 1.4, 'DisplayName', 'Linear (LEF Sched.)');
    ylabel('q [deg/s]'); title([Val(val_idx).id ' Short Period - Pitch Rate q']);
    if val_idx == 2, xlabel('Time [s]'); end
end
saveas(gcf, fullfile('figures', 'FP4_Val_Longitudinal.png'));

figure('Position', [100 100 1080 560]);
for val_idx = 1:2
    Zd = Val(val_idx).Z_dr; tld = Val(val_idx).tl_dr; Xld = Val(val_idx).Xl_dr;
    subplot(2,2,2*val_idx-1); hold on; grid on;
    plot(Zd(:,1), Zd(:,4)*val_r2d, 'b-', 'LineWidth', 1.4, 'DisplayName', 'Nonlinear 6-DOF');
    plot(tld, Xld(:,5)*val_r2d, 'r--', 'LineWidth', 1.4, 'DisplayName', 'Linear (LEF Sched.)');
    ylabel('\beta [deg]'); title([Val(val_idx).id ' Dutch Roll - Sideslip \beta']);
    if val_idx == 1, legend('Location', 'northeast'); else, xlabel('Time [s]'); end

    Zr = Val(val_idx).Z_rl; tlr = Val(val_idx).tl_rl; Xlr = Val(val_idx).Xl_rl;
    subplot(2,2,2*val_idx); hold on; grid on;
    plot(Zr(:,1), Zr(:,5)*val_r2d, 'b-', 'LineWidth', 1.4, 'DisplayName', 'Nonlinear 6-DOF');
    plot(tlr, Xlr(:,6)*val_r2d, 'r--', 'LineWidth', 1.4, 'DisplayName', 'Linear (LEF Sched.)');
    ylabel('p [deg/s]'); title([Val(val_idx).id ' Roll Mode - Roll Rate p']);
    if val_idx == 2, xlabel('Time [s]'); end
end
saveas(gcf, fullfile('figures', 'FP4_Val_Lateral.png'));

clear val_cleanW;

function uExt = make_uExt(u0, tEnd, ch, amp, t1, t2, isDoublet)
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

function [t, X] = sim_lin(A, B, uExt, u0, tEnd)
    dt = 0.005;
    t  = (0:dt:tEnd)';
    N  = length(t);
    U_pts = [uExt(:,6)-u0(5), (uExt(:,2:4)-u0(1:3))*(pi/180)];
    U = interp1(uExt(:,1), U_pts, t, 'linear');
    X = zeros(N, 8);
    for idx = 1:N-1
        x  = X(idx,:)';
        u1 = U(idx,:)'; u2 = U(idx+1,:)'; um = 0.5*(u1 + u2);
        k1 = A*x + B*u1;
        k2 = A*(x + 0.5*dt*k1) + B*um;
        k3 = A*(x + 0.5*dt*k2) + B*um;
        k4 = A*(x + dt*k3)     + B*u2;
        X(idx+1,:) = (x + (dt/6)*(k1 + 2*k2 + 2*k3 + k4))';
    end
end

function [wn, zeta] = fit_dutch_roll(t, y, t0)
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
    pa   = abs(p);
    p_ss = interp1(t, pa, t_ss);
    idx  = find(t >= t1 & pa >= 0.6321*p_ss, 1, 'first');
    if isempty(idx), tau = NaN; else, tau = t(idx) - t1; end
end