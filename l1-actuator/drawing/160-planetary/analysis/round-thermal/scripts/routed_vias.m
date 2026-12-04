addpath('../../../../analysis/thermal');
[g,vg]=route_shoes();fprintf('PCB-to-plate series G RS1..3, U1, BR_RS1 (W/K): ');fprintf('%.5f ',g);fprintf('\n');
fprintf('Vertical copper-only G RS1..3, U1, BR_RS1 (W/K): ');fprintf('%.5f ',vg);fprintf('\n');
d=round_sheet(4,7);
for mode=[0 1 2]
    angles=0;if mode==1;angles=0:10:350;end
    r=zeros(numel(angles),18);
    for j=1:numel(angles);r(j,:)=round_point(d,7,mode,angles(j),45,1);end
    v=max(r,[],1);
    fprintf('Routed-via sensitivity mode %d, 4mm mesh: ',mode);fprintf('%.3f ',v(1:13));
    fprintf('; max energy residual %.3g W\n',v(17));
end
