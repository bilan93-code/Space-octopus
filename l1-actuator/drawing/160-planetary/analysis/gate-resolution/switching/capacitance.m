if ~exist('capac','dir'),mkdir('capac');end
f=fopen('capac-cases.csv','w');fprintf(f,'id,ron_ohm,add_nF,phase_A,positive_V,negative_magnitude_V,clamp_ohm,clamp_nH,VTO,shared_nH,gate_nH,bus_nH,driver_up,driver_down\n');n=0;
for cap=[1 2.2 4.7]
for ron=[56 62 68]
for ca=1:3
  if ca==1,ph=12.2;ne=1.75;vt=1.65;rd=3.65;rg=2.1;cr=.4;cl=2;du=1;dd=.2;else,ph=12.2;ne=1.45;vt=1.20;rd=5.84;rg=2.73;cr=.8;cl=8;du=1;dd=.2;end
  if ca==3,du=12;dd=.8;ph=11.8;ne=1.45;end
  id=sprintf('a%03d',n+1);n=n+1;s=[14.1 54 ph ne ron 6.8 24 8 15 1.5 5 cr cl vt rd rg 0 du dd 350 1 ];path=['capac/' id];write_batch(path,s);l=fileread([path '/cell.lib']);assert(numel(strfind(l,' 1f'))==2);l=strrep(l,' 1f',sprintf(' %gn',cap));z=fopen([path '/cell.lib'],'w');fprintf(z,'%s',l);fclose(z);
 fprintf(f,'%s,%g,%g,14.1,%g,%g,%g,%g,%g,8,15,24,%g,%g\n',id,ron,cap,ph,ne,cr,cl,vt,du,dd);
end
end
end
fclose(f);
