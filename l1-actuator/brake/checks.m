% PCB calculations. SI units. Winding assumptions from the companion 608-turn brake model.
clear
Vref=1.242; Vio=3.30; Rs=.030; amp=20; Vsupmax=25.2;
G=[1/19100,1/29400,1/10000,1/634000];
den=sum(G);
for high=0:1
    Imin=(Vref*G(1)+high*Vio*G(2))/(den*amp*Rs);
    Imax=Imin+Vio*G(4)/(den*amp*Rs);
    fprintf('Select %d  chopper trough %.4f A, peak %.4f A, mean %.4f A\n',high,Imin,Imax,(Imin+Imax)/2);
    if high==0; target=.60; else; target=1.60; end
    assert(abs((Imin+Imax)/2-target)<.05*target)
end
trip=Vref*100000/(100000+10000)/(amp*Rs);
Lmax=9.125; Ilimit=2.0; Rd=34; Rwmin=6.782; 
E=.5*Lmax*Ilimit^2;
% Volts at switched node vs ground for nominal 2A loss-of-power case.
Vdmax=Vsupmax+Ilimit*(Rd*1.05)+1.2;
% Rd nominal is two 68 ohm +/-5% 100W case-mount resistors in parallel.
PdumpPer=Ilimit^2*(Rd*1.05)/2;
% Slowest linear screen; specify 5% of initial current as an electrical
% marker only. Frictional torque and travel require physical evidence.
tau=Lmax/(Rwmin+Rd*.95+Rs);t5=-tau*log(.05);
% Demonstrate 25 J case within two 100 W *continuous* allocations if mounted
% at the specified thermal interface. Peak rating supplies a time-independent bound.
Istep=sqrt(2*25/Lmax);Pcase=Istep^2*Rd*1.05/2;
fprintf('Nominal latched overcurrent %.3f A, current transducer %.3f V/A\n',trip,amp*Rs);
fprintf('Lockout UV24 %.2f V / UV12 %.2f V\n',Vref*(150000+10000)/10000,Vref*(64900+10000)/10000);
fprintf('Stored %.2f J, 2A clamp node %.1f V before ringing, per resistor peak %.1f W at 2 A.\n',E,Vdmax,PdumpPer);
fprintf('Equivalent 25 J / %.3f H fixture peak %.1f W per resistor. Test with separate calibrated pulser.\n',Lmax,Pcase);
fprintf('Linearized worst-gap L/R time constant %.3f s; 5%% current tail %.3f s (not mechanical closure).\n',tau,t5);
assert(trip>1.72 && trip<1.98)
assert(E<25 && Vdmax<115 && Pcase<100)
