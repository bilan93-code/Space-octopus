% Load and field cross-checks for the native guide and winding FEA inputs.
clear
E = 195e9; nu = 0.29; rho = 7800; do_pin = 0.007996; di_pin = 0.001;
I = pi*(do_pin^4-di_pin^4)/64; A = pi*(do_pin^2-di_pin^2)/4;
L = 0.0215; Lfree = 0.0272; reaction_radius = 0.061;
for torque = [4.889 7.036 30]
    F = torque / reaction_radius;
    delta_bending = F*L^3/(3*E*I);
    % Shear correction estimate for a nearly solid round section.
    shear_factor = 6*(1+nu)/(7+6*nu);
    delta_shear = F*L/(shear_factor*E/(2*(1+nu))*A);
    fprintf('Torque %.3f Nm: guide %.6f N, equivalent end deflection EB %.6f mm, Timoshenko %.6f mm, nominal root stress %.3f MPa.\n',torque,F,1000*delta_bending,1000*(delta_bending+delta_shear),F*L*do_pin/(2*I*1e6));
end
freq = 1.875104^2/(2*pi*Lfree^2)*sqrt(E*I/(rho*A));
fprintf('Isolated 27.20 mm exposed guide: first Euler-Bernoulli flexural frequency %.1f Hz (shear, rotary inertia and root compliance excluded).\n',freq);
% Axisymmetric, homogeneous winding annulus with uniform volumetric heat, equal
% radial contact-film coefficients to fixed steel temperature and axial insulation.
a=0.03574; b=0.04726; len=0.02736; k=0.30; heat=4.915;
V=pi*(b^2-a^2)*len; q=heat/V; theta_coil_case=7.0; theta_case_plate=0.5;
hlo=0.5; hhi=150;
for n=1:70
    h=(hlo+hhi)/2;
    % Temperature above steel is -q*r^2/(4*k)+C*log(r/a)+D.
    C=(q*(b^2-a^2)/(4*k) + q*(a+b)/(2*h))/(log(b/a) + k/h*(1/a+1/b));
    D=q*a^2/(4*k)+(-q*a/2+k*C/a)/h;
    rpeak=sqrt(2*k*C/q);
    Tpeak=-q*rpeak^2/(4*k)+C*log(rpeak/a)+D;
    if Tpeak/heat>theta_coil_case
        hlo=h;
    else
        hhi=h;
    end
end
qinner=2*pi*a*len*(-q*a/2+k*C/a); qouter=2*pi*b*len*(q*b/2-k*C/b);
assert(a<rpeak && rpeak<b && abs(qinner+qouter-heat)<1e-8 && abs(Tpeak/heat-theta_coil_case)<1e-8)
fprintf('Winding volume %.9g m3, heat %.3f W, generation %.6f W/m3, h %.9f W/m2/K, steel %.6f K (single coil only), peak radius %.4f mm.\n',V,heat,q,h,273.15+45+theta_case_plate*heat,1000*rpeak);
fprintf('Analytical radial annulus temperature %.4f degC; inner/outer heat %.4f / %.4f W; calibrated case-to-hotspot %.4f K/W.\n',45+theta_case_plate*heat+Tpeak,qinner,qouter,Tpeak/heat);
