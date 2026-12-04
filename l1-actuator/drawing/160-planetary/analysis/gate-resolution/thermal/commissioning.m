% Select authorized 12k cases with conservative one-sided ripple. The
% permitted <=0.25rpm takeover uses the already larger dedicated 0.6643A
% allowance, full moving heat, and stationary-sector concentration.
a=readmatrix('33nF-4mm-asymmetric-setpoint.csv');b=readmatrix('33nF-3mm-asymmetric-setpoint.csv');
x=readmatrix('33nF-placed-setpoint.csv');y=readmatrix('33nF-fine-setpoint.csv');
a=[a(a(:,2)==2,:);x(x(:,2)==3,:)];b=[b(b(:,2)==2,:);y(y(:,2)==3,:)];
c=readmatrix('33nF-4mm-asymmetric-traces.csv');d=readmatrix('33nF-3mm-asymmetric-traces.csv');
p=readmatrix('33nF-placed-traces.csv');q=readmatrix('33nF-fine-traces.csv');
c=[c(c(:,2)==2,:);p(p(:,2)==3,:)];d=[d(d(:,2)==2,:);q(q(:,2)==3,:)];
assert(all(all(a(:,1:3)==c(:,1:3))) && all(all(a(:,1:3)==d(:,1:3))));
assert(all(all(a(:,1:3)==b(:,1:3))));
f=fopen('commissioning.csv','w');fprintf(f,'mode,profile,sink_C,winding_C,brake_C,FET_C,shunt_C,analog_C,cap_core_C,board_C,tile_C,local_heat_W,plate_C,spare_after_2K_K,nodal_residual_W,total_balance_W\n');
for k=1:size(a,1)
 r=[a(k,1:3),max([a(k,4:13);b(k,4:13);c(k,13:22);d(k,13:22)],[],1),min([a(k,14) b(k,14) c(k,23) d(k,23)]),max(a(k,15:16),b(k,15:16))];
 fprintf(f,'%d,%d,%d,%.7f,%.7f,%.7f,%.7f,%.7f,%.7f,%.7f,%.7f,%.7f,%.7f,%.7f,%.9g,%.9g\n',r);
 fprintf('mode %d profile %d sink %.0f C: winding %.2f, brake %.2f, FET %.2f, shunt %.2f, electronics %.2f, capacitor %.2f, PCB %.2f, gate tile %.2f °C; local %.2f W, plate %.2f °C, remaining %.2f K.\n',r(1:14));
end
fclose(f);
