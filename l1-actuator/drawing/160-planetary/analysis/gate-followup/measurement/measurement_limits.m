% Native RunMat DPT error budget; all generated traces and allowances are illustrative.
Vbus=54; Ir=11.432; gmax=0.5; Rsh=0.010; f=20000;
fprintf('Synthetic sensitivities, no bench readings. Vbus %.1f V, phase %.3f A, carrier %.0f Hz.\n',Vbus,Ir,f);
for cmrr=[40 50 60 70]; fprintf('CMRR: %d dB -> %.4f V apparent for %.0f V common-mode step.\n',cmrr,Vbus*10^(-cmrr/20),Vbus);end
fprintf('Maximum 50mV of CM error at 54V requires %.2f dB at switching edge frequencies.\n',20*log10(Vbus/.050));
for slew=[.10 .5 2]; for delta=[.05 .25 1]; fprintf('Differencing two channels with %.2f V/ns edge, %.2f ns mismatch: %.3f V feedthrough.\n',slew,delta,slew*delta);end;end
for didt=[.1 .5 1]; for L=[.25 1 3];fprintf('L=%.2f nH, di/dt %.1f A/ns: %.3f V; at 10mOhm, %.2f A apparent.\n',L,didt,L*didt,L*didt/Rsh);end;end
fprintf('For 5mV inductive error in a 10mOhm shunt at 0.5 A/ns, uncorrected residual L must be <=%.0f pH.\n',.005/.50*1000);
ug=Vbus*10^(-60/20)+.015+.015+.040+.025;
fprintf('Example gate absolute U %.3f V; observed off maximum <=%.3f V, observed full VGS min >=%.3f V/max <=%.3f V, settled >=%.3f V.\n',ug,gmax-ug,-3+ug,14-ug,4.5+ug);
for tau=[.25 .5 1 2 5]; de=2*Vbus*Ir*tau*1e-3;fprintf('Pair monotone-edge skew sensitivity upper at %.2f ns: %.3f uJ, %.4f W/stream at 20kHz.\n',tau,de,de*1e-6*f);end
% Synthetic monotone second pulse edges, exact time skew re-integration for comparison.
t=(-300:.25:400)*1e-9; T=100e-9; r=min(max(t/T,0),1); v=Vbus*(1-r); i=Ir*r; m=t>=-150e-9 & t<=250e-9;
eref=trapz(t(m),v(m).*i(m));fprintf('Synthetic 100ns turn-on integral %.4f uJ (analytic %.4f uJ).\n',eref*1e6,Vbus*Ir*T/6*1e6);assert(abs(eref/(Vbus*Ir*T/6)-1)<1e-4);
for tau=[-2 -1 .5 1 2]; shifted=interp1(t,i,t(m)+tau*1e-9,'linear'); e=trapz(t(m),v(m).*shifted);fprintf('Synthetic turn-on skew %+g ns: energy %.4f uJ, change %+.4f uJ.\n',tau,1e6*e,1e6*(e-eref));end
fprintf('Illustrative triangular 4 A extra for 50 ns: %.1f nC, supply work scale %.2f uJ/edge or %.3f W/leg at 20kHz.\n',.5*4*50,.5*4*50*.001*Vbus,.5*4*50e-9*Vbus*f);
for tgap=[1 7 15];fprintf('Measured threshold-gap %.0f ns, 1ns common timing + 0.15V/0.05 V/ns per crossing: worst lower bound %.1f ns.\n',tgap,tgap-1-2*.15/.05);end
% Thermal mass/energy references from gate-limit.txt include 6 us of in-window conduction.
% Working example: two 1 us edges plus a six-us on-state. Conservative measured
% area surrogates, unipolar power here; actual record must integrate absolute values.
Tv=2e-6; Tc=6e-6; Tvtotal=Tv+Tc; Vcond=.080; ugain=.01+.02+.01*.02;
ai=Ir*Tvtotal;av=Vbus*Tv+Vcond*Tc; offset=(.10*(1+.02)*ai+.05*(1+.01)*av+.10*.05*Tvtotal)*1e6;
eskew=2*Vbus*Ir*1e-9*1e6; erepeat=1.5; uadd=offset+eskew+erepeat;
for target=[244.484 253.184]; top=(target-uadd)/(1+ugain);fprintf('20k all-leg reference %.3f uJ: illustrative absolute offset %.3f, skew %.3f, window/repeat %.1f uJ, gain %.2f%%; observed <=%.2f uJ if these bounds are proven.\n',target,offset,eskew,erepeat,100*ugain,top);end
for carrier=[10e3 12e3 20e3];fprintf('Carrier %.0fkHz: 10uJ/unmodeled hard-pair contributes %.2f W/device stream, %.2f W for 3 such equal streams.\n',carrier/1e3,10e-6*carrier,3*10e-6*carrier);end
L=.0003;C=470e-6;fprintf('Energy balance: nominal reactor at rated current %.4f mJ; 0.1 A endpoint change %.3f uJ. 10mV endpoint shift of 470uF at 54V %.3f uJ.\n',.5*L*Ir^2*1e3,.5*L*((Ir+.1)^2-Ir^2)*1e6,.5*C*((Vbus+.01)^2-Vbus^2)*1e6);
% Intrinsically ambiguous current signatures in a matched-off A/B control.
t=(-100:.25:150)'*1e-9; ns=t*1e9; qrr=3*max(0,1-abs(ns-30)/30); cap=1.2*max(0,1-abs(ns-40)/45); ref=qrr+cap;
ex=4*max(0,1-abs(ns-40)/25); win=[-10 100]*1e-9;
assert(abs(trapz(t,qrr)*1e9-90)<.01 && abs(trapz(t,cap)*1e9-54)<.01 && abs(trapz(t,ex)*1e9-100)<.01);
for k=1:3
 a=ref; if k==2; a=ref+ex; elseif k==3; a=ref+.10*ex;end
 [r,cls]=matched_residual(t,a,ref,win,.50e-9,.08,3e-9,.50,20e-9);
 fprintf('Synthetic paired case %d: peak bound [%.3f,%.3f] A, positive excess charge [%.2f,%.2f] nC, %s.\n',k,r(1),r(2),r(3)*1e9,r(4)*1e9,cls);
 if k==1;assert(strcmp(cls,'within stated detection limits')); elseif k==2;assert(strcmp(cls,'excess relative to control'));else;assert(strcmp(cls,'unresolved'));end
end
fprintf('Model charge scales: IRLB4030 typical Qrr 88/130 nC at vendor 110A, 85V, 100A/us, 25/125degC; vendor Qoss(80V) is %.1f nC, Eoss(80V) %.3f uJ from 80V effective capacitances, both per device.\n',1.14e-9*80*1e9,.5*.76e-9*80^2*1e6);
