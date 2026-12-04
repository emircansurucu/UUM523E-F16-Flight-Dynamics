clear; clc;
load('FP4_TrimLin.mat');
if ~exist('figures', 'dir'), mkdir('figures'); end

S = 27.8709; b = 9.144; cbar = 3.45034;
Ixx = 12874.8; Iyy = 75673.6; Izz = 85552.1; Ixz = 1331.41;

n = length(Results);
fprintf('=== MODAL CHARACTERISTICS (SCHEDULED LEF) ===\n');
fprintf('ID   Short Period (wn, zeta)   Phugoid (wn, zeta)      Dutch Roll (wn, zeta)    Roll tau[s]  Spiral tau[s]\n');
fprintf('----------------------------------------------------------------------------------------------------------\n');

for k = 1:n
    A = A_LEF(:,:,k);
    Af = A_Fixed(:,:,k);
    Bf = B_Fixed(:,:,k);
    VT = Results(k).VT;
    qbar = Results(k).qbar;
    h = Results(k).h_ft * 0.3048;
    g = 9.80665 * (6.371e6 / (6.371e6 + h))^2;
    alpha1 = Results(k).tr.row(2);

    [V, D] = eig(A);
    lam = diag(D);
    Vs = V; Vs(1,:) = Vs(1,:) / VT;
    lon_share = sum(abs(Vs(1:4,:)).^2, 1) ./ sum(abs(Vs).^2, 1);
    [~, idx] = sort(lon_share, 'descend');

    lam_lon = lam(idx(1:4));
    [~, o] = sort(abs(lam_lon), 'descend');
    sp_p = lam_lon(o(1:2)); [~, i1] = max(imag(sp_p)); lam_sp = sp_p(i1);
    ph_p = lam_lon(o(3:4)); [~, i2] = max(imag(ph_p)); lam_ph = ph_p(i2);

    lam_lat = lam(idx(5:8));
    dr_all = lam_lat(abs(imag(lam_lat)) > 1e-5);
    [~, i3] = max(imag(dr_all)); lam_dr = dr_all(i3);
    rl_all = lam_lat(abs(imag(lam_lat)) <= 1e-5);
    [~, o2] = sort(abs(real(rl_all)), 'descend');
    lam_roll = rl_all(o2(1));
    lam_spir = rl_all(o2(2));

    wn_sp = abs(lam_sp); z_sp = -real(lam_sp)/wn_sp;
    wn_ph = abs(lam_ph); z_ph = -real(lam_ph)/wn_ph;
    wn_dr = abs(lam_dr); z_dr = -real(lam_dr)/wn_dr;
    tau_r = -1 / real(lam_roll);
    tau_s = -1 / real(lam_spir);

    n_alpha = -(VT * A(2,2)) / g;
    CAP = wn_sp^2 / n_alpha;

    Cm_a = (Iyy / (qbar * S * cbar)) * Af(3,2);
    L_b  = Af(6,5) - (Ixz/Ixx)*Af(7,5);
    N_b  = Af(7,5) - (Ixz/Izz)*Af(6,5);
    Cl_b = (Ixx / (qbar * S * b)) * L_b;
    Cn_b = (Izz / (qbar * S * b)) * N_b;

    L_da  = Bf(6,3) - (Ixz/Ixx)*Bf(7,3);
    N_da  = Bf(7,3) - (Ixz/Izz)*Bf(6,3);
    Cl_da = (Ixx / (qbar * S * b)) * L_da;
    Cn_da = (Izz / (qbar * S * b)) * N_da;

    Cn_b_dyn = Cn_b * cos(alpha1) - (Izz/Ixx) * Cl_b * sin(alpha1);
    LCDP = Cn_b - Cl_b * (Cn_da / Cl_da);

    if Cn_b_dyn > 0 && LCDP > 0, w_reg = 'A';
    elseif Cn_b_dyn > 0, w_reg = 'B';
    elseif LCDP > 0, w_reg = 'C';
    else, w_reg = 'D'; end

    lvl_B = [eval_sp(z_sp, 'B'), eval_ph(z_ph, lam_ph), eval_dr(z_dr, wn_dr, 'B'), eval_roll(tau_r, 'B'), eval_spir(lam_spir, 'B')];
    lvl_A = [eval_sp(z_sp, 'A'), eval_ph(z_ph, lam_ph), eval_dr(z_dr, wn_dr, 'A'), eval_roll(tau_r, 'A'), eval_spir(lam_spir, 'A')];
    cap_B = (CAP >= 0.085 && CAP <= 3.60);
    cap_A = (CAP >= 0.280 && CAP <= 3.60) && (wn_sp >= 1.0);
    cs25_ok = (Cm_a < 0) && (Cl_b < 0) && (Cn_b > 0) && (z_dr > 0) && (z_sp > 0.3);

    FQ(k).id = sprintf('FC%d', k);
    FQ(k).lam = struct('sp', lam_sp, 'ph', lam_ph, 'dr', lam_dr, 'roll', lam_roll, 'spir', lam_spir);
    FQ(k).wn = struct('sp', wn_sp, 'ph', wn_ph, 'dr', wn_dr);
    FQ(k).zeta = struct('sp', z_sp, 'ph', z_ph, 'dr', z_dr);
    FQ(k).tau = struct('roll', tau_r, 'spir', tau_s);
    FQ(k).n_alpha = n_alpha; FQ(k).CAP = CAP;
    FQ(k).derivs = struct('Cm_a', Cm_a, 'Cl_b', Cl_b, 'Cn_b', Cn_b, 'Cl_da', Cl_da, 'Cn_da', Cn_da);
    FQ(k).Cn_b_dyn = Cn_b_dyn; FQ(k).LCDP = LCDP; FQ(k).Weissman = w_reg;
    FQ(k).MIL8785C_CatB = lvl_B; FQ(k).MIL8785C_CatA = lvl_A;
    FQ(k).CAP_L1_B = cap_B; FQ(k).CAP_L1_A = cap_A; FQ(k).CS25_ref = cs25_ok;

    fprintf('FC%d  wn=%4.2f, z=%5.3f        wn=%5.3f, z=%5.3f      wn=%4.2f, z=%5.3f        %6.3f       %7.2f\n', ...
        k, wn_sp, z_sp, wn_ph, z_ph, wn_dr, z_dr, tau_r, tau_s);
end

fprintf('\n=== FLYING & HANDLING QUALITIES ASSESSMENT ===\n');
fprintf('ID   Cm_a     Cl_b     Cn_b    n/a     CAP    8785C-B(SP/Ph/DR/R/S)  8785C-A(SP/Ph/DR/R/S)  CAP(B/A)  Weissman(Cn_dyn, LCDP)  CS25\n');
fprintf('-----------------------------------------------------------------------------------------------------------------------------------\n');
for k = 1:n
    f = FQ(k);
    fprintf('FC%d  %6.3f  %6.3f  %6.3f  %5.2f   %5.3f        %d/%d/%d/%d/%d              %d/%d/%d/%d/%d          %d/%d      %s (%5.3f, %5.3f)        %d\n', ...
        k, f.derivs.Cm_a, f.derivs.Cl_b, f.derivs.Cn_b, f.n_alpha, f.CAP, ...
        f.MIL8785C_CatB, f.MIL8785C_CatA, f.CAP_L1_B, f.CAP_L1_A, f.Weissman, f.Cn_b_dyn, f.LCDP, f.CS25_ref);
end

save('FP4_ModesFQ.mat', 'cfg', 'Results', 'FQ');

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
xlabel('Re(\lambda) [1/s]'); ylabel('Im(\lambda) [rad/s]');
title('Slow Modes (Circle: Phugoid, Square: Spiral)');
legend('Location', 'northwest');
saveas(gcf, fullfile('figures', 'FP4_Poles.png'));

figure('Position', [100 100 1080 430]);
subplot(1,2,1); hold on; grid on;
rectangle('Position', [0.30, 0.085, 1.70, 3.515], 'EdgeColor', 'b', 'LineStyle', '--', 'LineWidth', 1.2);
rectangle('Position', [0.35, 0.280, 0.95, 3.320], 'EdgeColor', 'r', 'LineStyle', '-', 'LineWidth', 1.2);
for k = 1:n
    plot(FQ(k).zeta.sp, FQ(k).CAP, 'o', 'Color', cols(k,:), 'MarkerFaceColor', cols(k,:), 'MarkerSize', 7, 'DisplayName', FQ(k).id);
end
set(gca, 'YScale', 'log'); xlim([0.15 2.15]); ylim([0.05 6]);
text(1.38, 0.11, 'Cat B Level 1', 'Color', 'b', 'FontWeight', 'bold');
text(0.65, 2.30, 'Cat A Level 1', 'Color', 'r', 'FontWeight', 'bold');
xlabel('\zeta_{sp}'); ylabel('CAP [rad/s^2/g]');
title('MIL-STD-1797A Short-Period CAP');
legend('Location', 'northeast');

subplot(1,2,2); hold on; grid on;
for k = 1:n
    plot(FQ(k).LCDP, FQ(k).Cn_b_dyn, 'd', 'Color', cols(k,:), 'MarkerFaceColor', cols(k,:), 'MarkerSize', 7, 'DisplayName', FQ(k).id);
end
xline(0, 'k--', 'HandleVisibility', 'off');
yline(0, 'k--', 'HandleVisibility', 'off');
xlim([-0.05 0.30]); ylim([-0.05 0.50]);
text(0.03, 0.44, 'Region A (Departure Resistant)', 'FontWeight', 'bold', 'Color', [0 0.45 0]);
xlabel('LCDP'); ylabel('C_{n\beta,dyn}');
title('Weissman Departure Susceptibility');
legend('Location', 'southeast');
saveas(gcf, fullfile('figures', 'FP4_CAP_Weissman.png'));

function L = eval_sp(z, cat)
    if strcmp(cat, 'B')
        if z >= 0.30 && z <= 2.00, L = 1; elseif z >= 0.20 && z <= 2.00, L = 2; elseif z >= 0.15, L = 3; else, L = 0; end
    else
        if z >= 0.35 && z <= 1.30, L = 1; elseif z >= 0.25 && z <= 2.00, L = 2; elseif z >= 0.15, L = 3; else, L = 0; end
    end
end

function L = eval_ph(z, lam)
    if z > 0.04, L = 1; elseif z > 0, L = 2;
    else, T2 = log(2)/real(lam); if T2 >= 55, L = 3; else, L = 0; end, end
end

function L = eval_dr(z, wn, cat)
    if strcmp(cat, 'B')
        if z >= 0.08 && z*wn >= 0.15 && wn >= 0.4, L = 1;
        elseif z >= 0.02 && z*wn >= 0.05 && wn >= 0.4, L = 2;
        elseif z >= 0 && wn >= 0.4, L = 3; else, L = 0; end
    else
        if z >= 0.19 && z*wn >= 0.35 && wn >= 1.0, L = 1;
        elseif z >= 0.02 && z*wn >= 0.05 && wn >= 0.4, L = 2;
        elseif z >= 0 && wn >= 0.4, L = 3; else, L = 0; end
    end
end

function L = eval_roll(tau, cat)
    if strcmp(cat, 'B')
        if tau <= 1.4, L = 1; elseif tau <= 3.0, L = 2; elseif tau <= 10.0, L = 3; else, L = 0; end
    else
        if tau <= 1.0, L = 1; elseif tau <= 1.4, L = 2; elseif tau <= 10.0, L = 3; else, L = 0; end
    end
end

function L = eval_spir(lam, cat)
    if real(lam) < 0, L = 1; return; end
    T2 = log(2) / real(lam);
    lim1 = 20; if strcmp(cat, 'A'), lim1 = 12; end
    if T2 >= lim1, L = 1; elseif T2 >= 8, L = 2; elseif T2 >= 4, L = 3; else, L = 0; end
end