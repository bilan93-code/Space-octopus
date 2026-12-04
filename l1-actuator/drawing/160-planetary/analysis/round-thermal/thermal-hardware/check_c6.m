% Distances from final underside 0805 envelope to existing and proposed
% backside metal/thermal fixtures. Insulation distances require 3-D testing.
layout=fileread('../../../electronics/controller.circuit.layout');
mcad=fileread('../../../electronics/round_controller.assembly');
c6=regexp(layout,'(?m)^    footprint C6 = ([^\n]+)','tokens','once');assert(contains(c6{1},'side = bottom'));
assert(contains(c6{1},'at = [7.50000, 11.50000]') && contains(c6{1},'rotation = 180'));
assert(contains(mcad,'[7.50000 mm, 11.50000 mm, 10.75000 mm]'));
center=[7.5 11.5];half=[1.0 .625];
refs={'RS1','RS2','RS3','U1','BR_RS1','U2','U3','BR_U8','CB1','CB2','CB3'};
width=[5 5 5 8 7 7 7 7 12.4 12.4 12.4];depth=[7 7 7 8 4 7 7 7 9 9 9];
gap=zeros(1,numel(refs));
for i=1:numel(refs)
    m=regexp(layout,['footprint ' refs{i} ' = \{[^\n]*?at = \[([^\]]+)\]'],'tokens','once');
    xy=sscanf(m{1},'%f, %f')';g=max(0,abs(center-xy)-half-[width(i) depth(i)]/2);
    gap(i)=norm(g);
end
[v,i]=min(gap);g=max(0,abs(center-[6 6.5])-half);
fprintf('Final C6 center [7.5,11.5] lower face of PCB, 180 degrees, 2.00 x 1.25 x 1.25 mm body. Closest projected shoe %s, lateral clearance %.4f mm.\n',refs{i},v);
fprintf('Closest R3.0 supported-board guide ([6,6.5]) to C6 lateral body clearance %.4f mm. Its R2.3 metal post clears by %.4f mm.\n',norm(g)-3,norm(g)-2.3);
assert(v>2.4 && norm(g)>4.39);
