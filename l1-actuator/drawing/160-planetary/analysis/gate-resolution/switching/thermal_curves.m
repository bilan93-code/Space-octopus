function thermal_curves(folder,output)
% Use every available native result and count missing runs at each current.
% Hard and quiet maxima are calculated independently, including polarity and
% in-domain tolerance cases. Dwell compensation is described in README.md.
A=dlmread('qualification-inputs.csv',',',1,2);Ilist=unique(A(:,1));N=size(A,1);out=NaN(N,11);family=folder(1);if strcmp(folder,'qualified'),family='v';elseif strcmp(folder,'fitted'),family='f';elseif strcmp(folder,'enhanced'),family='z';end
for k=1:N
 id=sprintf('%s%03d',family,k);p=[folder '/' id '/wave.csv'];if exist(p,'file')
   if length(strtrim(fileread(p)))>8
     w=dlmread(p,',',0,1);out(k,:)=[w(17:20),w(17)+w(18),w(19)+w(20),w(3),w(4),w(11),w(31),w(32)];
   end
 end
end
f=fopen(output,'w');fprintf(f,'phase_A,solved,expected,hard_ON_max_uJ,hard_OFF_max_uJ,quiet_ON_max_uJ,quiet_OFF_max_uJ,hard_pair_max_uJ,quiet_pair_max_uJ,quiet_die_max_V,quiet_die_min_V,hard_VDS_max_V,max_command_to_4p5_us,max_command_to_6_us,hard_case,quiet_case\n');
for j=1:length(Ilist)
 cur=Ilist(j);idx=find(abs(A(:,1)-cur)<1e-8);ok=idx(isfinite(out(idx,5)));if isempty(ok),continue;end
 m=max(out(ok,:),[],1);m(8)=min(out(ok,8));[~,ph]=max(out(ok,5));[~,pq]=max(out(ok,6));fprintf(f,'%.12g,%d,%d',cur,length(ok),length(idx));fprintf(f,',%.8g',m);fprintf(f,',%s%03d,%s%03d\n',family,ok(ph),family,ok(pq));
end
fclose(f);
end
