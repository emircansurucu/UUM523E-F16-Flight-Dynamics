function c = fp4_condition(h_ft, Mach)
% Wings-level condition (gamma = beta = phi = 0) for trim_F16. Standard
% atmosphere with the same relations as the Atmosphere subsystem of the model.
h     = h_ft * 0.3048;
Tstar = 1 - 2.30643e-5 * h;
T_atm = 288.333 * Tstar;
if h > 10668, T_atm = 216.667; end
rho  = 1.22506 * Tstar^4.14;
VT   = Mach * sqrt(401.813 * T_atm);
qbar = 0.5 * rho * VT^2;
ps   = 286.792 * rho * T_atm;
c = struct('VT', VT, 'h', h, 'qps', qbar/ps, 'gamma', 0, 'beta', 0, 'phi', 0, 'nz', NaN, 'turn', false, 'qbar', qbar);
end
