A=dlmread('qualification-inputs.csv',',',1,2);W=dlmread('enhanced-waves.csv',',',1,1);N=size(W,1);assert(N==176);curr=unique(A(:,1));
% Bound the maximum possible excess steady hard power credited. Use the fixed
% series R_d physical component only, allowing the full 9.8 us on this bound.
hard=W(:,17)+W(:,18);quiet=W(:,19)+W(:,20);
% A columns: phase,dir,Ron,Roff,bus,V+,|V-|, Lbus,Lsource,Lgate,Cgd,Ldiode,
% Rclamp,Lclamp,VTO,Rterminal_mOhm,Rg,Rout+,Rout-,Cdiode,dt.
extra=9.8*max(0,W(:,33).*W(:,25)-(A(:,16)*.001).*W(:,25).^2);
z=dlmread('zero-waves.csv',',',1,1);assert(size(z,1)==12);hz=max(z(:,17)+z(:,18));qz=max(z(:,19)+z(:,20));
f=fopen('energy-envelope.csv','w');fprintf(f,'phase_A,hard_positive_pair_uJ,quiet_positive_pair_uJ,hard_case,quiet_case,extra_hard_steady_bound_uJ\n');
for j=1:length(curr)
    x=curr(j);ii=find(abs(A(:,1)-x)<1e-8);if x<=.1,ii=find(A(:,1)<=.1);end
    [h,ih]=max(hard(ii)+extra(ii));[q,iq]=max(quiet(ii));if x<=.1,h=max(h,hz);q=max(q,qz);end
    if x<=.1 && q==qz,qname='n03';else,qname=sprintf('z%03d',ii(iq));end
    fprintf(f,'%.12g,%.8f,%.8f,z%03d,%s,%.8f\n',x,ceil(100*h)/100,ceil(100*q)/100,ii(ih),qname,extra(ii(ih)));
end
fclose(f);fprintf('Worst full-window steady-conduction credit correction %.6f uJ. Explicit full-load pin-precharge zero-current maxima hard %.6f quiet %.6f uJ.\n',max(extra),hz,qz);
