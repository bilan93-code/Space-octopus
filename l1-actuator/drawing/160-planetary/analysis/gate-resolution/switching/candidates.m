if ~exist('candidates','dir'),mkdir('candidates');end
f=fopen('candidate-cases.csv','w');fprintf(f,'id,ron_ohm,roff_ohm,case,phase_A,direction,positive_V,negative_magnitude_V,bus_nH,shared_nH,gate_nH,cgd_nF,clamp_ohm,clamp_nH,VTO_V,Rterminal_mohm,gate_internal_ohm,driver_source_ohm,driver_sink_ohm,diode_pF,step_ns\n');
% Vcc,|Vee|,bus/source/gate nH,Cgd nF,clamp R/L,VTO,rd,RGinternal,Rout+,Rout−,driver-diode C.
sc=[12 1.6 12 3 8 .9 .45 3 1.65 3.65 2.1 1.54 .26 120;
12.2 1.45 24 5 15 1.5 .8 8 1.65 3.65 2.1 1.0 .2 350;
12.2 1.45 24 5 15 1.5 .8 8 1.2 5.84 2.73 1.0 .2 350;
11.8 1.75 24 5 15 1.5 .8 8 1.2 5.84 2.73 12 .8 350;
12.2 1.45 40 8 20 1.5 1.0 12 1.2 5.84 2.73 1.0 .2 350;
11.8 1.75 40 8 20 1.5 1.0 12 1.2 5.84 2.73 12 .8 350;
12.2 1.75 24 5 15 1.5 .8 8 1.65 3.65 2.1 1.0 .2 350;
11.8 1.45 24 5 15 1.5 .8 8 1.2 5.84 2.73 12 .8 350];
n=0;
for ron=[62 68 75]
 for r=1:size(sc,1)
    t=sc(r,:);n=n+1;id=sprintf('g%03d',n);s=[14 54 t(1:2) ron 6.8 t(3:6) 5 t(7:11) 0 t(12:14) 1];write_cell(['candidates/' id],s);
    fprintf(f,'%s,%g,6.8,%d,14,0',id,ron,r);fprintf(f,',%g',t);fprintf(f,',1\n');
 end
end
fclose(f);
