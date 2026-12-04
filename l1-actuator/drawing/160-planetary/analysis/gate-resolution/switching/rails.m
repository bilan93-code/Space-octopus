if ~exist('rails','dir'),mkdir('rails');end
f=fopen('rail-cases.csv','w');fprintf(f,'id,ron_ohm,phase_A,case,positive_V,negative_magnitude_V,clamp_ohm,clamp_nH,VTO,shared_nH,gate_nH,bus_nH,driver_up,driver_down\n');n=0;
% A higher positive set point preserves UVLO margin when reducing negative bias.
for ron=[62 68 75]
for j=1:7
 if j==1 || j==2 || j==3,ph=12.4;ne=1.375;vt=1.2;rd=5.84;rg=2.73;cr=.8;cl=8;du=1;dd=.2;else,ph=12.4;ne=1.545;vt=1.65;rd=3.65;rg=2.1;cr=.4;cl=2;du=1;dd=.2;end
 if j==1||j==4,ls=3;elseif j==2||j==5,ls=5;else,ls=8;end
 if j==7,ph=12.2;ne=1.375;vt=1.20;rd=5.84;rg=2.73;cr=.8;cl=8;du=12;dd=.8;end
 id=sprintf('u%03d',n+1);n=n+1;s=[14.1 54 ph ne ron 6.8 24 ls 15 1.5 5 cr cl vt rd rg 0 du dd 350 1 ];pa=['rails/' id];write_batch(pa,s);fprintf(f,'%s,%g,14.1,%d,%g,%g,%g,%g,%g,%g,15,24,%g,%g\n',id,ron,j,ph,ne,cr,cl,vt,ls,du,dd);
end
end
fclose(f);
