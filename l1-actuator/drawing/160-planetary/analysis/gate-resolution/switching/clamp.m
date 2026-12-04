if ~exist('clamp','dir'),mkdir('clamp');end
f=fopen('clamp-cases.csv','w');fprintf(f,'id,ron_ohm,phase_A,positive_V,negative_magnitude_V,clamp_ohm,clamp_nH,VTO,shared_nH,gate_nH,bus_nH,diode_nH\n');n=0;
% Separate positive and negative rebound mechanisms at the four voltage corners.
for cr=[.4 .8 1.2]
for cl=[2 5 8]
for ca=1:2
  if ca==1,ph=12.2;ne=1.75;vt=1.65;rd=3.65;rg=2.1;else,ph=12.2;ne=1.45;vt=1.20;rd=5.84;rg=2.73;end
  id=sprintf('j%03d',n+1);n=n+1;s=[14.1 54 ph ne 62 6.8 24 8 15 1.5 5 cr cl vt rd rg 0 1 .2 350 1 ];write_batch(['clamp/' id],s);fprintf(f,'%s,62,14.1,%g,%g,%g,%g,%g,8,15,24,5\n',id,ph,ne,cr,cl,vt);
end
end
end
fclose(f);
