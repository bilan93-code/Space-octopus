if ~exist('sink','dir'),mkdir('sink');end
f=fopen('sink-cases.csv','w');fprintf(f,'id,ron_ohm,roff_ohm,case,shared_nH,positive_V,negative_magnitude_V,clamp_ohm,clamp_nH,VTO,Rterminal_mohm,internalRg,driver_up,driver_down\n');n=0;
% Source inductance is independent of controllable board gate/commutation loops.
sc=[8 12.2 1.75 .4 2 1.65 3.65 2.1 1 .2;8 12.15 1.65 .4 2 1.65 3.65 2.1 1 .2;3 12.2 1.75 .4 2 1.65 3.65 2.1 1 .2;5 12.2 1.45 .8 8 1.2 5.84 2.73 1 .2;8 11.8 1.45 .8 8 1.2 5.84 2.73 12 .8];
for ro=[6.8 8.2 10 12 15]
for j=1:size(sc,1)
 t=sc(j,:);id=sprintf('s%03d',n+1);n=n+1;s=[14.1 54 t(2:3) 62 ro 24 t(1) 15 1.5 5 t(4:8) 0 t(9:10) 350 1 ];write_batch(['sink/' id],s);fprintf(f,'%s,62,%g,%d',id,ro,j);fprintf(f,',%g',t);fprintf(f,'\n');
end
end
fclose(f);
