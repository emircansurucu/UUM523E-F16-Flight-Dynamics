function md = fp4_identify_modes(A, VT)
% Five principal modes of the wind-axis model x = [VT alpha q theta beta p r phi].
% Each eigenvalue is assigned by the share of its eigenvector in the
% longitudinal states (VT scaled by 1/VT, so that every state is in rad or rad/s):
% the four eigenvalues with the largest share are longitudinal. Of these, the
% pair with the larger magnitude is the short period, the other the phugoid.
% Of the lateral-directional eigenvalues, the complex pair is the Dutch roll,
% the faster real root the roll mode and the slower one the spiral mode.
% If the short-period pair has split into two real roots, md.sp.split is true and
% wn, zeta are those of the equivalent second-order factor (s - l1)(s - l2).
[V, D] = eig(A);
lam = diag(D);
V(1,:) = V(1,:) / VT;
share = sum(abs(V(1:4,:)).^2, 1) ./ sum(abs(V).^2, 1);
[~, idx] = sort(share, 'descend');
lon = lam(idx(1:4));   shLon = share(idx(1:4));
lat = lam(idx(5:8));   shLat = share(idx(5:8));

[~, o] = sort(abs(lon), 'descend');
if any(abs(imag(lon(o(3:4)))) < 1e-9)
    error('fp4_identify_modes: the phugoid has split into real roots.');
end
cx = abs(imag(lat)) > 1e-9;
if nnz(cx) ~= 2
    error('fp4_identify_modes: expected one complex lateral pair (Dutch roll) and two real roots.');
end
re = find(~cx);
[~, o2] = sort(abs(real(lat(re))), 'descend');

md.sp   = modeProps(upperMember(lon(o(1:2))));
md.sp.split = any(abs(imag(lon(o(1:2)))) < 1e-9);
if md.sp.split
    md.sp.wn   = sqrt(real(prod(lon(o(1:2)))));
    md.sp.zeta = -real(sum(lon(o(1:2)))) / (2*md.sp.wn);
end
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
