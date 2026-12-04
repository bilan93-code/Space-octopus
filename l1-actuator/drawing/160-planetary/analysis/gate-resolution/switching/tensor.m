% Candidate qualification and all-angle loss input. All supply/capacitance/inductance
% combinations below are stated explicitly; both hard-device directions are simulated.
if ~exist('qualified','dir'),mkdir('qualified');end
f=fopen('qualification-inputs.csv','w');fprintf(f,'id,scenario,phase_A,direction,ron,roff,bus_V,positive_V,negative_magnitude_V,bus_nH,shared_nH,gate_nH,cgd_nF,diode_nH,clamp_ohm,clamp_nH,VTO,Rterminal_mohm,internalRg_ohm,Rup_ohm,Rdown_ohm,diode_pF,dt_ns\n');
% Vbus, Vpositive, |Vnegative|, Lbus,Lsource,Lgate, Cgd,Ldiode,Rclamp,Lclamp,
% threshold,Rd,internal Rg, source Rout, sink Rout, diode junction C, dt, ±Rg tolerance.
zz=[54 12.30 1.46 12 3 8 .9 3 .55 5 1.65 3.65 2.10 1.54 .26 120 1 1;
54 12.40 1.375 24 3 15 1.5 5 .8 8 1.20 5.84 2.73 1 .2 350 1 .99;
54 12.40 1.375 24 5 15 1.5 5 .8 8 1.20 5.84 2.73 1 .2 350 1 .99;
54 12.40 1.375 24 8 15 1.5 5 .8 8 1.20 5.84 2.73 1 .2 350 1 .99;
54 12.40 1.545 24 8 15 1.5 5 .4 2 1.65 3.65 2.10 1 .2 350 1 .99;
54 12.20 1.375 24 5 15 1.5 5 .8 8 1.20 5.84 2.73 12 .8 350 1 1.01;
54 12.20 1.375 24 3 15 1.5 5 .8 8 1.20 5.84 2.73 12 .8 350 1 1.01;
42 12.40 1.375 24 5 15 1.5 5 .8 8 1.20 5.84 2.73 1 .2 350 1 .99];
labels={'nominal','warm_fast_3','warm_fast_5','warm_fast_8','negative_8','warm_slow_5','warm_slow_3','bus42_warm'};
Ilist=[0 .1 .5 3 6 9 11.432 12.2 13.190500937885 14.1 15];n=0;
for dir=[0 1]
 for j=1:size(zz,1)
  t=zz(j,:);
  for current=Ilist
   n=n+1;id=sprintf('v%03d',n);s=[current t(1:3) 68*t(18) 6.8*t(18) t(4:13) dir t(14:17)];write_batch(['qualified/' id],s);
   fprintf(f,'%s,%s,%.12g,%d,%.5g,%.5g',id,labels{j},current,dir,s(5),s(6));fprintf(f,',%g',t(1:17));fprintf(f,'\n');
  end
 end
end
fclose(f);fprintf('%d native compensated-rail configurations.\n',n);
