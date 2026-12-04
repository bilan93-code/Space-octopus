% Sizing hypotheses for the unbuilt thermal interfaces, SI units internally.
a=.03574;b=.04726;len=.02736;wet=.70;kpack=.30;
area=2*pi*(a+b)*len;unitQ=1;q=unitQ/(pi*(b^2-a^2)*len);
% 1.74 mm nominal radial gap per side. 0.35 mm former + 0.15 mm
% groundwall, compliant/filled dielectric for the remaining gap. Allow a
% thicker 1.60 mm filler locally for the actual eccentricity/build.
rpp=.00050/.12+.00160/.8+.0030;heff=wet/rpp;
C=(q*(b^2-a^2)/(4*kpack)+q*(a+b)/(2*heff))/(log(b/a)+kpack/heff*(1/a+1/b));
D=q*a^2/(4*kpack)+(-q*a/2+kpack*C/a)/heff;
rpk=sqrt(2*kpack*C/q);
r_ann=-q*rpk^2/(4*kpack)+C*log(rpk/a)+D;
qinner=2*pi*a*len*(-q*a/2+kpack*C/a);
qouter=2*pi*b*len*(q*b/2-kpack*C/b);
% Yoke-seat allowance 0.35 K/W, additional 0.35 K/W for end leads,
% wetting pattern and correlated hot spots beyond axisymmetry.
assembled=r_ann+.35+.35;
fprintf('Brake radial walls %.1f mm2, minimum effective wetted area %.1f mm2. Area impedance %.6f m2K/W on wetted wall, equivalent average h %.2f W/m2K.\n',area*1e6,area*wet*1e6,rpp,heff);
fprintf('Unit-heat annulus %.4f K/W, inner and outer heat %.4f / %.4f W. Yoke and nonuniform hot spot 0.35 + 0.35 K/W. Total %.4f K/W before 2.30 K/W acceptance target.\n',r_ann,qinner,qouter,assembled);
assert(assembled<2.30 && abs(qinner+qouter-unitQ)<1e-8);
% Brake yoke-to-shell joint example using a 2 mm wide annular rear land.
Ay=.75*pi*(.061^2-.059^2);Ry=.00015/(3*Ay)+.22;
fprintf('Proposed rear-side yoke-to-shell R59..61 land at 75%% contact: %.0f mm2, 0.15 mm k3 film + 0.22 K/W spreading/interfaces = %.3f K/W vs 0.35 allocation.\n',Ay*1e6,Ry);
assert(Ry<.35);
% Electronics plate overlaps the existing Ø138 mm bore flange only from
% radius 69 to 71. Spacecraft interface is mechanically SEPARATE.
Ap=.70*pi*(.071^2-.069^2);Rp=.00015/(3*Ap)+.090;
% Six distinct conductive lands/feet on a common spacecraft-side mounting
% bracket, 20 x 20 mm wetted per land. Target includes structural heat path.
As=6*.020*.020*.80; Rspace=.00015/(3*As)+.07;
fprintf('Existing plate-to-flange engaged area %.1f mm2, 0.15 mm k3 film plus contacts/spreading 0.09 K/W gives %.3f K/W; test <=0.18 K/W.\n',Ap*1e6,Rp);
fprintf('Alternative external 6 x 20 x 20 mm lands, effective area %.1f mm2, 0.15 mm k3 film plus contact+bracket 0.07 K/W gives %.3f K/W; test <=0.10 K/W.\n',As*1e6,Rspace);
assert(Rp<.18 && Rspace<.10);
% Copper-FILLED effective solid barrel, not a hollow plated through-hole.
rv=.0018/(390*pi*(.00030/2)^2);
for spec=[35 64 28;32 48 24;.10 .17 .075]
    area_mm=spec(1);vias=spec(2);G=spec(3);Rshoe=(6500/167+500/3)/area_mm;
    residual=1/G-Rshoe-rv/vias;
    fprintf('Shoe %.0f mm2, %.0f effective solid Ø0.30mm copper vias: shoe/film %.3f K/W, filled vias %.3f K/W, remaining land and contact allowance %.3f K/W to G=%.3f W/K.\n',area_mm,vias,Rshoe,rv/vias,residual,G);
    assert(residual>0);
end
% Sufficient constant-loss upper bounds for the remote sink temperature
% if 45 C is a strict upper limit on the local spatial plate maximum.
hot_plates=[55.266 54.624 61.577 60.554 72.381 71.410];
fprintf('For a strict +45 C local plate: sufficient remote temperatures using reported hot-plate rises unchanged (routed hold/move, improved hold/move, pulse bound hold/move): ');
fprintf('%.3f ',45-(hot_plates-45));fprintf('C.\n');
