% Native numerical release checks, independent conservation/sign indicators and
% solver regularization cross-check. The physical limits still require testing.
fn={'enhanced','proof'};sf={'enhanced-waves.csv','proof-waves.csv'};ex=[176 108];
for j=1:2
 d=dlmread(sf{j},',',1,1);assert(size(d,1)==ex(j));assert(all(isfinite(d(:))));
 assert(all(d(:,3)<=.5 & d(:,4)>=-3 & d(:,5)<=.5 & d(:,6)>=-3));
 assert(all(d(:,7)<=14 & d(:,8)>=-3 & d(:,9)<=14 & d(:,10)>=-3));
 assert(all(d(:,11)<=80 & d(:,12)<=80 & d(:,13)<1e-6 & d(:,14)<1e-6));
 assert(all(d(:,34)>=-20 & d(:,35)<=20));
 fprintf('%s: %d / %d finite complete. Quiet die range %.6f..%.6f V. Quiet lead %.6f..%.6f V. Active die %.6f..%.6f V. VDS hard/quiet %.6f/%.6f V; shunt %.4f..%.4f A; max clamp current %.4f, min %.4f A.\n',fn{j},size(d,1),ex(j),min(d(:,4)),max(d(:,3)),min(d(:,6)),max(d(:,5)),min(d(:,8)),max(d(:,7)),max(d(:,11)),max(d(:,12)),min(d(:,34)),max(d(:,35)),max(d(:,15)),min(d(:,16)));
end
q=dlmread(sf{1},',',1,1);inputs=dlmread('qualification-inputs.csv',',',1,2);
sel=inputs(:,1)>.05;assert(all(abs(q(sel,25)-inputs(sel,1))<.32));assert(all(abs(q(sel,26)+inputs(sel,1))<.001));
f=fopen('numerical-controls.csv','w');fprintf(f,'id,delta_quiet_max_V,delta_quiet_min_V,delta_hard_pair_uJ,delta_quiet_pair_uJ,delta_hard_Vds_V\n');n=0;worst=zeros(1,5);
for i=[1 12 18 20 21 22 52 54 65 75 77 88 108 165]
 id=sprintf('z%03d',i);p=['enhanced/' id];aux=[p '/regularized/wave.csv'];assert(~strcmp(strtrim(fileread([p '/method.txt'])),'regularized'));
 a=dlmread(aux,',',0,1);v=[a(3)-q(i,3),a(4)-q(i,4),sum(a(17:18))-sum(q(i,17:18)),sum(a(19:20))-sum(q(i,19:20)),a(11)-q(i,11)];fprintf(f,'%s',id);fprintf(f,',%.9g',v);fprintf(f,'\n');n=n+1;worst=max(worst,abs(v));
end
fclose(f);assert(n>=10);fprintf('%d matched 100 MOhm/Gear numerical sensitivity controls: max |delta| %.6g/%.6g V quiet extrema, %.6g/%.6g uJ hard/quiet positive pair, %.6g V hard VDS.\n',n,worst);
