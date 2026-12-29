%% FP4 Step 6: Mach sweep, where the Category A deficiencies begin
%  The six-point grid shows which criteria fail, not where. Here the aircraft is
%  trimmed and linearized (scheduled LEF) in small Mach steps at the two altitudes
%  of the grid, and CAP, the roll-mode time constant, the Dutch-roll damping and
%  the static margin are compared with their MIL-F-8785C boundaries.
%  Cm_alpha is the slope of a table with 5 deg alpha steps and linear
%  interpolation, so it jumps where the trim alpha passes a table point. The jump
%  at alpha = 10 deg is what takes CAP out of Level 1; the curves are drawn broken there.
%  Input: fp4_config. Output: results/FP4_MachSweep.mat, figures/FP4_MachSweep.png.

try, F16_6DOF([], [], [], 'term'); catch, end
init_F16;                                   % m, S, cbar, Iyy
warning('off', 'Simulink:Engine:InitStatesInArrayFormatShouldBeAvoided');
cfg  = fp4_config();
here = fileparts(fileparts(mfilename('fullpath')));   % repository root

M = f16_modelInit(cfg.xcg);
cleanupM = onCleanup(@() F16_6DOF([], [], [], 'term'));

Sweep = struct([]);
for j = 1:numel(cfg.sweep_h_ft)
    h_ft = cfg.sweep_h_ft(j);
    s = struct('h_ft', h_ft, 'Mach', cfg.sweepMach{j});
    for i = 1:numel(s.Mach)
        c  = fp4_condition(h_ft, s.Mach(i));
        tr = trim_F16(M, c);
        A  = linearize_F16(M, tr, 'wind', 'tarife');
        Af = linearize_F16(M, tr, 'wind', 'sabit');         % LEF fixed: slope of the Cm table itself
        md = fp4_identify_modes(A, c.VT);
        g  = 9.80665 * (6.371e6 / (6.371e6 + c.h))^2;
        s.res(i)    = max(abs([tr.d.VTdot tr.d.alphadot tr.d.betadot tr.d.pdot tr.d.qdot tr.d.rdot]));
        s.lef(i)    = tr.s.dlef * 180/pi;                   % deg
        s.alpha(i)  = tr.row(2) * 180/pi;                   % deg
        s.qbar(i)   = c.qbar;                               % Pa
        s.wsp(i)    = md.sp.wn;
        s.CAP(i)    = md.sp.wn^2 / (-c.VT*A(2,2)/g);
        s.zsp(i)    = md.sp.zeta;
        s.spRoots(:,i) = -s.wsp(i)*(s.zsp(i) + [1; -1]*sqrt(s.zsp(i)^2 - 1));   % 1/s, complex unless split
        s.Cma_fixed(i) = Iyy * Af(3,2) / (c.qbar*S*cbar);   % 1/rad
        s.tauR(i)   = md.roll.tau;
        s.zd(i)     = md.dr.zeta;
        s.SM(i)     = 100 * staticMargin(A, c, m, Iyy, S, cbar);   % % of cbar
        s.split(i)  = md.sp.split;                          % short period split into two real roots
        s.stable(i) = max(real(eig(A))) < 0;
    end
    s.M_a10 = crossing(s.Mach, s.alpha, 10);                % table point alpha = 10 deg (NaN: not reached)
    s.M_tau = crossing(s.Mach, s.tauR, 1.0);                % Cat. A Level 1 roll boundary, Table VII
    Sweep = [Sweep, s]; %#ok<AGROW>
end
clear cleanupM

fprintf('\n=== MACH SWEEP (scheduled LEF) ===\n');
for s = Sweep
    fprintf('h = %.0f ft, largest trim residual %.1e, all stable: %d\n', s.h_ft, max(s.res), all(s.stable));
    fprintf('  Mach   alpha    LEF    qbar   wsp    zsp    CAP    tauR     zd    SM[%%]  Cma LEF fixed\n');
    fprintf('  %.4f %5.2f  %5.2f  %6.0f  %4.2f  %5.3f  %5.3f  %5.3f  %5.3f  %5.1f    %6.3f\n', ...
        [s.Mach; s.alpha; s.lef; s.qbar; s.wsp; s.zsp; s.CAP; s.tauR; s.zd; s.SM; s.Cma_fixed]);
    for i = find(s.split)
        fprintf('  M %.4f: the short period has split into two real roots, %.3f and %.3f 1/s\n', s.Mach(i), s.spRoots(:,i));
    end
    fprintf('  alpha = 10 deg at M %.3f; tauR = 1.0 s at M %.3f\n', s.M_a10, s.M_tau);
end
save(fullfile(here, 'results', 'FP4_MachSweep.mat'), 'Sweep');

%% Figure
col = [0 0.45 0.74; 0.85 0.33 0.10];  mk = {'o-', 's-'};
panels = {'CAP',  'CAP [rad/s^2/g]',      [0.28 0.16 0.085], {'Cat A L1', 'Cat A L2-3', 'Cat B L1'},      [0 0.55]
          'tauR', '\tau_R [s]',           [1.0 1.4],         {'Cat A L1', 'Cat A L2, Cat B L1'},          [0 1.6]
          'zd',   '\zeta_d',              [0.40 0.19 0.08],  {'Cat A L1 (CO)', 'Cat A L1 (other phases)', 'Cat B L1'}, [0 0.45]
          'SM',   'Static margin [% c]',  0,                 {'neutral'},                                 [-2 12]};
figure('Position', [100 100 1080 560]);
for p = 1:4
    subplot(2,2,p); hold on; grid on; box on;
    for j = 1:numel(Sweep)
        x = Sweep(j).Mach;  y = Sweep(j).(panels{p,1});
        ib = find(Sweep(j).alpha(1:end-1) > 10 & Sweep(j).alpha(2:end) <= 10, 1);
        if ~isempty(ib) && any(strcmp(panels{p,1}, {'CAP', 'SM'}))      % broken line at the jump of Cm_alpha
            x = [x(1:ib) NaN x(ib+1:end)];  y = [y(1:ib) NaN y(ib+1:end)];
        end
        plot(x, y, mk{j}, 'Color', col(j,:), 'MarkerFaceColor', col(j,:), 'MarkerSize', 4, 'LineWidth', 1.4, ...
            'DisplayName', sprintf('%d ft', Sweep(j).h_ft));
        if ~isnan(Sweep(j).M_a10)
            lab = '';
            if p == 1, lab = '\alpha = 10\circ at 20000 ft'; end
            xline(Sweep(j).M_a10, ':', lab, 'Color', col(j,:), 'LineWidth', 1.2, 'HandleVisibility', 'off', 'LabelVerticalAlignment', 'bottom');
        end
    end
    for ib = 1:numel(panels{p,3})
        va = 'top';
        if strcmp(panels{p,4}{ib}, 'Cat B L1') && p == 3, va = 'bottom'; end     % keep the label off the curves
        yline(panels{p,3}(ib), 'k--', panels{p,4}{ib}, 'HandleVisibility', 'off', 'LabelHorizontalAlignment', 'right', ...
            'LabelVerticalAlignment', va, 'FontSize', 8);
    end
    xlabel('Mach'); ylabel(panels{p,2}); xlim([0.34 0.61]); ylim(panels{p,5});
    if p == 4, legend('Location', 'east'); end
end
saveas(gcf, fullfile(here, 'figures', 'FP4_MachSweep.png'));

%% Local functions
function SM = staticMargin(A, c, m, Iyy, S, cbar)
% -Cm_alpha/CL_alpha as a fraction of cbar; CL_alpha from n/alpha = -VT a22/g
Cma = Iyy * A(3,2) / (c.qbar*S*cbar);
CLa = -m * c.VT * A(2,2) / (c.qbar*S);
SM  = -Cma / CLa;
end

function mc = crossing(Mach, y, level)
% First Mach number at which y passes the level, by linear interpolation
d = y - level;
i = find(d(1:end-1).*d(2:end) <= 0, 1);
if isempty(i), mc = NaN; return; end
mc = Mach(i) + (Mach(i+1) - Mach(i)) * d(i) / (d(i) - d(i+1));
end
