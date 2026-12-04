% Clamp scheduling after an initially fully charged outgoing gate, ns.
% Characterization envelope assumed for effective gate discharge.
Cg = (34.65 + 1.2*11.07 + 1.50 + 0.30)*1e-9;
R = 10.4;  Vf = 0.60;  Vspan = 12.45 + 1.65;
Qgd = 1.5e-9 * 80;
sense_to_clamp_ns = 300; transition_ns = 8; relative_prop_ns = 100;
fprintf('threshold_V,RC_ns,Miller_ns,deadtime_ns\n');
for threshold = [1.50, 1.80, 2.10]
  tRC = 1e9*R*Cg*log((Vspan-Vf)/(threshold-Vf));
  tM = 1e9*Qgd*R/(threshold-Vf);
  fprintf('%.2f,%.2f,%.2f,%.2f\n',threshold,tRC,tM,tRC+tM+sense_to_clamp_ns+transition_ns+relative_prop_ns);
end
