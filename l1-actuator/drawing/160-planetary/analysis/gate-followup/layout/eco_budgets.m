% Initial copper-only sensitivity for an ideal homogeneous broadside pair.
% L' ~= mu0*h/w for long wide parallel sheets (w >> h); excludes ends, vias,
% package, fringing, current redistribution, other conductors and dielectric loss.
mu=4*pi*1e-7;hmm=.16; f=fopen('eco-budgets.txt','w');
for wmm=[.8 1.2]
  for lmm=[15 25 35];nH=mu*(hmm/wmm)*lmm*1e6; fprintf(f,'Ideal broadside h %.2f mm / w %.1f mm / run %g mm: %.3f nH.\n',hmm,wmm,lmm,nH);end
end
for d=[.1 .25 1];fprintf(f,'Shared-source slope %.2f A/ns: %.3f nH produces 0.10 V.\n',d,.1/d);end
for dur=[8 20];fprintf(f,'Gate current change 0.3 A in %d ns: %.3f nH produces 0.10 V.\n',dur,.1/(.3/dur));end
fprintf(f,'10 mohm shunt at 11.432/20 A: %.2f / %.2f mV, static burden excluded from gate-to-SP differential.\n',.01*[11.432 20]*1000);
fclose(f);
