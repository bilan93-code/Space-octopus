% Reduce all of the reviewed physical-parameter and clamp-fault trajectories.
sets={'operating','layout_grid','component_grid','energy_grid','zero_grid','rail_corner'};expected=[352 216 96 132 24 132];
phase=[];guarded=[];quiet=[];hard=[];offmax=[];offmin=[];p7min=[];p7max=[];ond=[];offd=[];onq=[];offq=[];added=[];groups=[];ids=[];clamps=[];pole=[];t45=[];t6=[];
fout=fopen('75-checks.txt','w');
for j=1:length(sets)
    key=['r75-' sets{j}];w=dlmread([key '-waves.csv'],',',1,1);a=dlmread([key '-parameters.csv'],',',1,1);assert(size(w,1)==expected(j) && size(w,2)==38);assert(size(a,1)==size(w,1) && all(isfinite(w(:))));
    ex=9.8*max(0,w(:,33).*w(:,25)-(a(:,2)*.001).*w(:,25).^2);
    phase=[phase;a(:,1)];added=[added;ex];hard=[hard;w(:,17)+w(:,18)];guarded=[guarded;w(:,17)+w(:,18)+ex];quiet=[quiet;w(:,19)+w(:,20)];
    offmax=[offmax;w(:,3)];offmin=[offmin;w(:,4)];p7min=[p7min;w(:,37)];p7max=[p7max;w(:,38)];clamps=[clamps;a(:,5)];pole=[pole;w(:,2)];t45=[t45;w(:,31)];t6=[t6;w(:,32)];ond=[ond;w(:,17)];offd=[offd;w(:,18)];onq=[onq;w(:,19)];offq=[offq;w(:,20)];groups=[groups;j*ones(size(w,1),1)];ids=[ids;(1:size(w,1))'];
    ok=w(:,3)<=.5 & w(:,4)>=-3 & w(:,5)<=.5 & w(:,6)>=-3 & w(:,7)<=14 & w(:,8)>=-3 & w(:,9)<=14 & w(:,10)>=-3 & w(:,11)<=80 & w(:,12)<=80 & w(:,34)>=-20 & w(:,35)<=20;
    fprintf(fout,'%s %d/%d MOS/terminal/shunt screens. Quiet die %.6f..%.6f V; quiet lead %.6f..%.6f V. Peak hard/quiet VDS %.6f/%.6f V. Shunt %.5f..%.5f A. Forward overlap %.8g A.\n',sets{j},sum(ok),length(ok),min(w(:,4)),max(w(:,3)),min(w(:,6)),max(w(:,5)),max(w(:,11)),max(w(:,12)),min(w(:,34)),max(w(:,35)),max(w(:,14)));
    assert(all(ok));
    for state=[0 1]
        idx=a(:,5)==state;fprintf(fout,'  clamp sink %d: IC pin7 minus pin8 min %.6f V max %.6f V; %d/%d drop below absolute -0.30 V.\n',state,min(w(idx,37)),max(w(idx,38)),sum(w(idx,37)<-.30),sum(idx));
    end
end
fprintf(fout,'Peak nonzero phase time to 4.5 V %.6f us and 6 V %.6f us. Maximum steady credit guard %.8g uJ.\n',max(t45(phase>0)),max(t6(phase>0)),max(added));fclose(fout);
% Include all independently repeated timestep/method controls in thermal extrema.
methods=zeros(size(groups));
w=dlmread('75-numerics.csv',',',1,1);
b=dlmread('75-numerics-parameters.csv',',',1,1);
assert(size(w,1)==30 && size(w,2)==38 && size(b,1)==30 && size(b,2)==8 && all(isfinite(w(:))));
ex=9.8*max(0,w(:,33).*w(:,25)-(b(:,2)*.001).*w(:,25).^2);
phase=[phase;b(:,1)];added=[added;ex];hard=[hard;w(:,17)+w(:,18)];guarded=[guarded;w(:,17)+w(:,18)+ex];quiet=[quiet;w(:,19)+w(:,20)];
offmax=[offmax;w(:,3)];offmin=[offmin;w(:,4)];p7min=[p7min;w(:,37)];p7max=[p7max;w(:,38)];clamps=[clamps;b(:,5)];groups=[groups;b(:,6)];ids=[ids;b(:,7)];methods=[methods;b(:,8)];
ond=[ond;w(:,17)];offd=[offd;w(:,18)];onq=[onq;w(:,19)];offq=[offq;w(:,20)];
f=fopen('75-energy-envelope.csv','w');fprintf(f,'phase_A,hard_positive_pair_uJ,quiet_positive_pair_uJ,hard_case,quiet_case,extra_hard_steady_bound_uJ\n');
g=fopen('75-energy-details.csv','w');fprintf(g,'phase_A,trajectories,hard_on_max_uJ,hard_off_max_uJ,quiet_on_max_uJ,quiet_off_max_uJ,quiet_die_max_V,quiet_die_min_V,chip_min_enabled_V,chip_min_open_V\n');
u=unique(phase);for j=1:length(u)
  c=u(j);ii=find(abs(phase-c)<1e-8);if c<=.1,ii=find(phase<=.1);end
  [hh,ih]=max(guarded(ii));[qq,iq]=max(quiet(ii));ih=ii(ih);iq=ii(iq);
  fprintf(f,'%.12g,%.8f,%.8f,%s,%s,%.8f\n',c,ceil(100*hh)/100,ceil(100*qq)/100,label75(groups,ids,methods,ih),label75(groups,ids,methods,iq),added(ih));
  enabled=ii(clamps(ii)==1);failed=ii(clamps(ii)==0);
  fprintf(g,'%.12g,%d,%.8g,%.8g,%.8g,%.8g,%.8g,%.8g,%.8g,%.8g\n',c,length(ii),max(ond(ii)),max(offd(ii)),max(onq(ii)),max(offq(ii)),max(offmax(ii)),min(offmin(ii)),min(p7min(enabled)),min(p7min(failed)));
end
fclose(f);fclose(g);
