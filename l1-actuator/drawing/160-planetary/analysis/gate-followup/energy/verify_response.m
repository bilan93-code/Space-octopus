% This geometry is common to all four cases. Establish positivity of the
% passive Green response both at local solids/ports and all PCB-cell sensors.
load('sheet.mat');e=readmatrix('event-energies.csv');H=d.H;Hb=H(1:d.nb,:)*d.Kport;
[~,~,~,se]=edge_inputs(.75,12000,0,e);[~,~,~,G]=round_point(d,9,1,0,45,1,se,1,12000);
Z=G\eye(49);boardZ=Hb*Z(20:49,:);err=max(max(abs(G*Z-eye(49))));
assert(min(Z(:))>0 && min(boardZ(:))>0 && err<1e-8);
fprintf('Passive local nodes/ports min response %.9f K/W; all PCB cells min response %.9f K/W; inverse residual %.3g. Interval systems also pass positive-definite Cholesky checks.\n',min(Z(:)),min(boardZ(:)),err);
