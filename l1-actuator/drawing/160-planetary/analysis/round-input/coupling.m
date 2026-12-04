% Bounding interference sensitivities of the rear-mounted controller.
% Uses nominal CAD contact overlap and assumed (unmeasured) harness properties.
clear
A=39.662e-6; t=0.6e-3; eps0=8.8541878128e-12;
for er=[3 6]
    c=eps0*er*A/t;
    fprintf('One FET tab, film er %.1f, 0.6mm: planar C %.3f pF, current at 2 V/ns %.3f mA per switching tab.\n',er,1e12*c,1e3*c*2e9);
end
% For a load capacitance a 54 V linear transition in 54/slew ns.
% Estimate bond bounce for the edge of this current pulse with a separate
% current rise time; one phase switching. Bond impedance is shared only
% to the extent determined by the installed return/shield arrangement.
for c_pf=[100 500 2000]
    for speed=[0.2 1 2]
        ip=c_pf*1e-12*speed*1e9;
        charge=c_pf*1e-12*54;
        vcommon=10e-9*ip/10e-9;
        fprintf('Coupling %4d pF, %.1f V/ns: %.3f A pulse, %.2f nC/edge, 10 nH bond with 10 ns current rise -> %.3f V.\n',c_pf,speed,ip,charge*1e9,vcommon);
    end
end
% Delta-shunt pickup. Limit 5 mV after the edge for the entire ADC aperture.
% Edge voltage may exceed this residual criterion if it actually settles.
Vres=0.005; i_edge=11.432;
for rise_ns=[50 100 200]
    di_dt=i_edge/(rise_ns*1e-9);
    for M_nH=[0.1 0.5 2]
        v=M_nH*1e-9*di_dt;
        if v>Vres; tau=5e-6/log(v/Vres); else; tau=Inf; end
        fprintf('11.432 A in %3d ns, shared/mutual L %.1f nH -> %.2f mV edge, single-pole tau <=%.3f us to 5mV in 5us.\n',rise_ns,M_nH,1e3*v,1e6*tau);
    end
end
% Cable and snubber losses. Energy charged and discharged once per full
% switching cycle, per switching node. Accounts only for this added dissipation.
for c_pf=[100 500 2000]
    fprintf('54 V, 20 kHz, %.0f pF fully charged/discharged: %.3f W across three phases.\n',c_pf,3*c_pf*1e-12*54^2*20000);
end
% Shared impedance case at high common-mode current. Allocate 5 mV shunt
% equivalent residual, including analog reference differences as applicable.
fprintf('At 1 A common-mode current, 5 mV across shared resistance corresponds to %.2f milliohm.\n',1000*Vres);
assert(1e12*eps0*3*A/t>1.7 && 1e12*eps0*6*A/t<3.6);
