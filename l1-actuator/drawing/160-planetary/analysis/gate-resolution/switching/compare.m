if ~exist('compare','dir'),mkdir('compare');end
f=fopen('compare-cases.csv','w');fprintf(f,'id,ron_ohm,roff_ohm,phase_A,dir,case,bus_nH,shared_nH,gate_nH,positive_V,negative_magnitude_V,clamp_ohm,clamp_nH,VTO,rd_mohm,internalRg,driver_up,driver_down\n');
% Lbus, Lshared, Lgate, positive,|negative|,clamp-R and L, Vth, rd,rg,Rs,Rd.
zz=[24 8 15 12.2 1.45 .8 8 1.2 5.84 2.73 1 .2;
24 8 15 11.8 1.75 .8 8 1.2 5.84 2.73 12 .8;
24 8 15 12.2 1.75 .4 2 1.65 3.65 2.1 1 .2;
24 8 15 11.8 1.45 .8 8 1.2 5.84 2.73 12 .8;
24 8 15 12.15 1.5 .8 8 1.2 5.84 2.73 1 .2;
24 8 15 11.85 1.70 .8 8 1.2 5.84 2.73 12 .8];n=0;
for dir=[0 1]
 for ron=[62 68 75]
  for j=1:size(zz,1)
    t=zz(j,:);n=n+1;id=sprintf('h%03d',n);s=[14 54 t(4:5) ron 6.8 t(1:3) 1.5 5 t(6:10) dir t(11:12) 350 1 ];write_batch(['compare/' id],s);
    fprintf(f,'%s,%g,6.8,14,%d,%d',id,ron,dir,j);fprintf(f,',%g',t);fprintf(f,'\n');
  end
 end
end
fclose(f);
