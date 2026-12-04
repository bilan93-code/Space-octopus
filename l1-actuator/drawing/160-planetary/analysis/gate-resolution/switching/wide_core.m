if ~exist('wide','dir'),mkdir('wide');end
f=fopen('wide-inputs.csv','w');fprintf(f,'id,base_case,phase_A,nom_ron_ohm,actual_ron_ohm,gate_source_nF,positive_V,negative_magnitude_V,body_TT_ns,Cgs_nF,cap_ESL_nH,cap_ESR_ohm\n');n=0;
% Four independent extrema, upper/lower active. Every cell includes paired
% worst diode storage plus reduced intrinsic gate capacitance.
sets=[75 20.9;82 20.9;68 31.35];
for j=1:size(sets,1)
 for side=0:1
  for rail=1:4
    if rail==1 || rail==3,pos=12.45;else,pos=12.15;end;if rail==1 || rail==2,neg=1.26;else,neg=1.65;end
    if rail<3,base={'y004','y022'};else,base={'y016','y034'};end
    nm=base{1+side};q=['sensitivity/' nm];n=n+1;id=sprintf('w%03d',n);p=['wide/' id];if ~exist(p,'dir'),mkdir(p);end
    pp='12.4';if rail<3,nn='1.375';else,nn='1.545';end
    lib=fileread([q '/cell.lib']);lib=add_gate_caps(lib,sets(j,2),2,.07);lib=strrep(lib,' 67.32',sprintf(' %.7g',.99*sets(j,1)));lib=strrep(lib,'11.07n','8.86n');lib=strrep(lib,' DC 14.1',' DC 15');lib=strrep(lib,[' -' nn],sprintf(' -%g',neg));
    z=fopen([p '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);ck=fileread([q '/cell.circuit']);ck=strrep(ck,['from = -' nn ' V, to = ' pp ' V'],sprintf('from = %g V, to = %g V',-neg,pos));z=fopen([p '/cell.circuit'],'w');fprintf(z,'%s',ck);fclose(z);
    fprintf(f,'%s,%s,15,%g,%g,%g,%g,%g,16,8.86,2,.07\n',id,nm,sets(j,1),.99*sets(j,1),sets(j,2),pos,neg);
  end
 end
end
fclose(f);
