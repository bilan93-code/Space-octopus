if ~exist('geometry','dir'),mkdir('geometry');end
f=fopen('geometry-inputs.csv','w');fprintf(f,'id,scenario,phase_A,direction,ron_ohm,roff_ohm,bus_V,positive_V,negative_magnitude_V,bus_nH,shared_nH,gate_nH,cgd_nF,diode_nH,clamp_ohm,clamp_nH,VTO,Rterminal_mohm,internalRg_ohm,Rup_ohm,Rdown_ohm,diode_pF,dt_ns\n');n=0;
for which=1:2
 for lb=[12 18 24]
  for ls=[3 5.5 8]
   for lg=[5 10 15]
    if which==1,ph=12.4;ne=1.375;cr=.8;cl=8;vt=1.2;rd=5.84;rg=2.73;nm='fast_hot';else,ph=12.4;ne=1.545;cr=.4;cl=2;vt=1.65;rd=3.65;rg=2.1;nm='cold_deep';end
    n=n+1;id=sprintf('l%03d',n);u=[14.1 54 ph ne 67.32 6.732 lb ls lg 1.5 5 cr cl vt rd rg 0 1 .2 350 1 ];pa=['geometry/' id];write_batch(pa,u);fprintf(f,'%s,%s,14.1,0,%.4f,%.4f',id,nm,u(5),u(6));fprintf(f,',%g',u([2:4 7:16 18:21]));fprintf(f,'\n');
   end
  end
 end
end
fclose(f);
