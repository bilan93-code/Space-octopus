% Three phase currents sampled together during the center-aligned, all-low dwell.
% The comparator observes only conducting low shunts; overcurrent source energy is independent.
theta=(0:359)*pi/180; ax=[theta;theta-2*pi/3;theta+2*pi/3];
Kt=.2268; N=160; iq=sqrt(2)*220/(N*.75*Kt); T=50; need=5; guard=.5+.25;
R=[.083*.90/2*(1+.00393*(-45)),.083*1.10/2*(1+.00393*75)];
L=.00039*[.8 1.2]/2; flux=17.1*sqrt(2/3)/(1000*(2*pi/60)*10)*[.8 1.1];
cases=0; spanmax=0; minimum=Inf;
for rpm=[-1 0 1]
 for bus=[42 48 54]
  for r=R
   for l=L
    for p=flux
     for sign_i=[-1 1]
      w=10*N*rpm*2*pi/60; id=0; q=sign_i*iq;
      vd=-w*l*q; vq=r*q+w*p; va=vd*cos(ax)-vq*sin(ax);
      span=max((max(va)-min(va))/bus); width=T*(1-span)/2; before=width/2-guard;
      cases=cases+numel(theta); spanmax=max(spanmax,span); minimum=min(minimum,before);
     end
    end
   end
  end
 end
end
fprintf('160:1 at 220Nm, iq %.5f A peak. %d steady electrical-angle/torque/speed/rail/parameter cases. Max duty spread %.6f; worst interval before sample %.3f us.\n',iq,cases,spanmax,minimum);
for tvalid=[2 5 8 10]
 ceiling=1-4*(tvalid+guard)/T;
 fprintf('If measured edge-to-valid signal %.1f us, maximum duty spread %.1f%% at 20kHz / 1.00us aperture / +/-0.25us trigger jitter.\n',tvalid,100*ceiling);
end
fprintf('At 54%% commissioning cap: %.3f us from switching edge to earliest aperture; 90%% gives %.3f us.\n',T*(1-.54)/4-guard,T*(1-.9)/4-guard);
fs=20e3; pp=54/(3*min(L)*fs); deltaI=pp/2;
Pfixed=.010*1.02*(iq+deltaI)^2; Tfixed=45; G=.90;
fprintf('Fixed-angle largest leg %.3f A, plus conservative full-modulation half-ripple %.3f A; peak shunt dissipation %.3f W.\n',iq,deltaI,Pfixed);
fprintf('Forcing 100%% of that instant power continuously through 0.90 W/K would add %.2f K at the qualified shunt shoe. Real local source-to-package/W per leg and shared sink rise need testing.\n',Pfixed/G);
assert(cases==51840 && minimum>need && abs(T*(1-.54)/4-guard-need)<1e-8 && iq+deltaI<20);
