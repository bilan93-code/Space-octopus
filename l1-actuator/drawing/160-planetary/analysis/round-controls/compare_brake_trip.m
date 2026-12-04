% Bound the latest destructive-side trip and earliest nuisance-side trip.
% Each row uses independent adverse tolerances; same-unit peak separation
% includes common reference and gain/shunt correlations in both comparators.
idx=0:1023; s=zeros(10,length(idx));
for bit=1:10; s(bit,:)=2*mod(floor(idx/2^(bit-1)),2)-1; end
r=[19100;29400;10000;634000]; G=zeros(4,length(idx));
for j=1:4; G(j,:)=1./(r(j)*(1+.01*s(j,:))); end
gsum=sum(G); io=3.30*(1+.05*s(6,:)); csa=20*(1+.0025*s(9,:)); sh=.03*(1+.02*s(10,:));
for series=1:2
 if series==1; refl=1.198; refh=1.286; else; refl=1.212; refh=1.271; end
 vref=(refh+refl)/2+(refh-refl)*s(5,:)/2;
 high=io-.025*(1+s(7,:)); fb=io-.025*(1+s(8,:));
 for mode=0:1
  select=high; if mode==0; select=.025*(1+s(7,:)); end
  high_v=(vref.*G(1,:)+select.*G(2,:)+fb.*G(4,:))./gsum;
  low_v=(vref.*G(1,:)+select.*G(2,:)+.025*(1+s(8,:)).*G(4,:))./gsum;
  low_I=((low_v-.006)./csa-.0001)./sh; high_I=((high_v+.006)./csa+.0001)./sh;
  fprintf('Series %d mode %d population chopper min trough %.5f, max peak %.5f A\n',series,mode,min(low_I),max(high_I));
 end
 for x=[12.7 13 13.3 13.7 14 14.3 14.7 15]
  low=99/(99+1.01*x); high=101/(101+.99*x);
  earliest=((refl*low-.020)/(20*1.0025)-.0001)/(.03*1.02);
  latest=((refh*high+.020+.020)/(20*.9975)+.0001)/(.03*.98)+25.2*25e-6/.30;
  same=min((vref*low-.020-high_v-.006)./(csa.*sh));
  % Of four cases approximating 25 us of chopper dynamic lag at max full bus,
  % at L>=0.3 H, peak drift <=2.1 mA. Remaining margin must include measurement.
  fprintf('Series %d, R26 %.1fk: earliest %.5f, max incl 20mV+25us %.5f; own peak separation %.5f A\n',series,x,earliest,latest,same);
  if series==2 && x==13.3; assert(earliest>1.69 && latest<2 && same>.04); end
 end
end
