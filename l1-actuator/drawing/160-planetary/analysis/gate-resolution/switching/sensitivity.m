if ~exist('sensitivity','dir'),mkdir('sensitivity');end
f=fopen('sensitivity-inputs.csv','w');fprintf(f,'id,variant,direction,phase_A,body_TT_ns,Cgs_nF,Cgd_nF,step_ns,bus_V,bus_nH,shared_nH,gate_nH,positive_V,negative_magnitude_V,clamp_ohm,clamp_nH,VTO,Rterminal_mohm,driver_up,driver_down\n');n=0;
% A representative 14.1 A 54 V corner, loss of off bias, and sensitivities.
% 16ns is a body-diode storage model stress, not a supplier maximum at 14 A.
params=[1 8 11.07 1.5 1 54 24 3 15 12.4 1.375 .8 8 1.2 5.84 1 .2;
2 8 11.07 1.5 .5 54 24 3 15 12.4 1.375 .8 8 1.2 5.84 1 .2;
3 8 11.07 1.5 2 54 24 3 15 12.4 1.375 .8 8 1.2 5.84 1 .2;
4 16 11.07 1.5 1 54 24 3 15 12.4 1.375 .8 8 1.2 5.84 1 .2;
5 4 11.07 1.5 1 54 24 3 15 12.4 1.375 .8 8 1.2 5.84 1 .2;
6 8 8.86 1.5 1 54 24 3 15 12.4 1.375 .8 8 1.2 5.84 1 .2;
7 8 13.28 1.5 1 54 24 3 15 12.4 1.375 .8 8 1.2 5.84 1 .2;
8 8 11.07 .29 1 54 24 3 15 12.4 1.375 .8 8 1.2 5.84 1 .2;
9 8 11.07 .9 1 54 24 3 15 12.4 1.375 .8 8 1.2 5.84 1 .2;
10 8 11.07 1.5 1 54 24 3 15 12.4 0 .8 8 1.2 5.84 1 .2;
11 8 11.07 1.5 1 54 24 3 15 12.4 1.375 0 0 1.2 5.84 1 .2;
12 8 11.07 1.5 1 54 40 8 20 12.4 1.375 1 12 1.2 5.84 1 .2;
13 8 11.07 1.5 1 54 24 8 15 12.4 1.545 .4 2 1.65 3.65 1 .2;
14 8 11.07 1.5 .5 54 24 8 15 12.4 1.545 .4 2 1.65 3.65 1 .2;
15 8 11.07 1.5 2 54 24 8 15 12.4 1.545 .4 2 1.65 3.65 1 .2;
16 16 11.07 1.5 1 54 24 8 15 12.4 1.545 .4 2 1.65 3.65 1 .2;
17 8 8.86 1.5 1 54 24 8 15 12.4 1.545 .4 2 1.65 3.65 1 .2;
18 8 13.28 1.5 1 54 24 8 15 12.4 1.545 .4 2 1.65 3.65 1 .2];
for dir=[0 1]
 for j=1:size(params,1)
 t=params(j,:);n=n+1;id=sprintf('y%03d',n);g=2.73;if t(14)>1.21,g=2.1;end
 u=[14.1 t(6) t(10:11) 67.32 6.732 t(7:9) t(4) 5 t(12:15) g dir t(16:17) 350 t(5)];p=['sensitivity/' id];write_batch(p,u);lib=fileread([p '/cell.lib']);lib=strrep(lib,'11.07n',sprintf('%gn',t(3)));lib=strrep(lib,'tt=8n',sprintf('tt=%gn',t(2)));z=fopen([p '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);
 fprintf(f,'%s,%d,%d,14.1',id,j,dir);fprintf(f,',%g',t(2:end));fprintf(f,'\n');
 end
end
fclose(f);
