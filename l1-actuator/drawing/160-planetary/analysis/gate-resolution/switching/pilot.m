% Bounded local-layout pilot. All screens use 54 V, adverse-transfer phase crest.
% Loop columns Lbus/Lshared/Lgate, high and low MOSFET model symmetrical.
if ~exist('pilot','dir'),mkdir('pilot');end
f=fopen('pilot-cases.csv','w');fprintf(f,'id,ron,roff,corner,bus_nH,shared_nH,gate_nH,cgd_nF,positive_V,negative_magnitude_V,clamp_ohm,clamp_nH,VTO_V,Rterminal_mohm\n');
scenarios=[12 3 8 .9 12 2 .55 3 1.65 3.65 2.1;24 5 15 1.5 13.2 1.8 .8 8 1.65 3.65 2.1;40 8 20 1.5 13.2 1.8 .8 8 1.20 5.84 2.73;24 5 15 1.5 10.8 2.2 .8 8 1.65 3.65 2.1;24 5 15 1.5 13.2 1.8 0 0 1.65 3.65 2.1;24 5 15 1.5 12.6 1.9 .8 8 1.20 5.84 2.73];
n=0;
for ron=[33 47 62 75 91]
 for r=1:size(scenarios,1)
    t=scenarios(r,:);n=n+1;id=sprintf('p%03d',n);s=[13.190500937885 54 t(5) t(6) ron 6.8 t(1:4) 5 t(7:8) t(9:11) 0 2 1 350 1];
    write_cell(['pilot/' id],s);fprintf(f,'%s,%g,6.8,%d',id,ron,r);fprintf(f,',%g',t(1:10));fprintf(f,'\n');
 end
end
fclose(f);
