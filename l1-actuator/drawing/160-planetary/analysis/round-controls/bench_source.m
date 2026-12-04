% First-power fixture limits. Energy allowances characterize a dummy source,
% not the unmeasured semiconductor safe operating area of the populated PCB.
sch=fileread('../../electronics/controller.circuit');
assert(contains(sch,'net.BR_FUSED24, BR_J1.P1, BR_J4.P1'));
assert(contains(sch,'net.BR_SUP24, BR_J3.P2, BR_J4.P2'));
assert(contains(sch,'BR_R25.P2, BR_C15.P1'));
v=25.2; currentLimit=2.0; onset=1.8; maxDelay=10e-6;
eventBudget=1e-3; sourceBudget=.60e-3; cableBudget=.05e-3;
capBudget=eventBudget-sourceBudget-cableBudget;
maxTotalC=2*capBudget/v^2; onBoardC=.1e-6*1.10;
maxExternalC=maxTotalC-onBoardC; maxCableL=2*cableBudget/currentLimit^2;
fprintf('Source fault: onset %.2f A, ceiling %.2f A, cutoff %.1f us, whole-event source charge <= %.2f uC.\n',onset,currentLimit,maxDelay*1e6,sourceBudget/v*1e6);
fprintf('Post-onset source ceiling %.4f mJ; whole-event source budget %.3f mJ.\n',v*currentLimit*maxDelay*1e3,sourceBudget*1e3);
fprintf('Whole-event charging, inductive, total fixture energy allocations: %.3f + %.3f + %.3f = %.3f mJ.\n',sourceBudget*1e3,capBudget*1e3,cableBudget*1e3,eventBudget*1e3);
fprintf('Maximum explicitly verified charged C downstream %.4f uF, including C15 %.3f uF; remaining %.4f uF. Cable L ceiling %.2f uH at 2 A.\n',maxTotalC*1e6,onBoardC*1e6,maxExternalC*1e6,maxCableL*1e6);
% Conservative after regulator opens, lossless simple series LC; for a circuit
% initially carrying I0, E0 = .5*C*V^2 + .5*L*I0^2. Ignores dumped coil energy
% in the separate recirculation circuit, active regulator, stray reservoirs.
for ell=[2e-6 20e-6]
 for i0=[0 1.68]
  allowableC=ell*(currentLimit^2-i0^2)/v^2;
  peak=sqrt(i0^2+onBoardC*v^2/ell);
  fprintf('Disconnected cap test: path %.1f uH, initial %.2f A gives C <= %.3f uF for 2.0 A; C15 alone (110 nF) lossless upper %.3f A.\n',ell*1e6,i0,allowableC*1e6,peak);
 end
end
% Ballast resistance is a measured minimum over actual thermal excursions.
rMin=13.3*.99; idummy=v/rMin; pRes=v^2/rMin;
ldummyMax=.010*(1+.10); eCoil=.5*ldummyMax*idummy^2;
fprintf('Ballasted remote harness short: Rmin %.3f ohm, I <= %.5f A, P <= %.3f W. 11 mH maximum magnetic energy %.3f mJ.\n',rMin,idummy,pRes,1e3*eCoil);
assert(maxExternalC>.99e-6 && maxExternalC<1e-6);
assert(v*currentLimit*maxDelay<sourceBudget && idummy<currentLimit && pRes<49);
assert(maxCableL>24.9e-6 && maxCableL<25.1e-6 && eCoil<.021);
