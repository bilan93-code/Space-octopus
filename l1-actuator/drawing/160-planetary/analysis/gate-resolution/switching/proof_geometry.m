if ~exist('proof','dir'),mkdir('proof');end
f=fopen('proof-inputs.csv','w');fprintf(f,'id,base_case,phase_A,cap_nF,cap_ESL_nH,cap_ESR_ohm,body_TT_ns,Cgs_nF,positive_V,negative_magnitude_V\n');n=0;
for j=1:54
 orig=sprintf('l%03d',j);q=['geometry/' orig];lp=fileread([q '/cell.lib']);sp=fileread([q '/cell.circuit']);
 for les=[2 8]
  n=n+1;id=sprintf('t%03d',n);p=['proof/' id];if ~exist(p,'dir'),mkdir(p);end
  if j<=27,oldn=1.375;neg=1.26;else,oldn=1.545;neg=1.65;end
  lib=add_gate_caps(lp,31.35,les,.07);lib=strrep(lib,'tt=8n','tt=16n');lib=strrep(lib,'11.07n','8.86n');lib=strrep(lib,'RBL GLO SL 47k',sprintf('RBL GLPIN SEXT 47k\nRBH GHPIN SW 47k'));lib=strrep(lib,sprintf(' -%g',oldn),sprintf(' -%g',neg));
  deck=strrep(sp,sprintf('from = %g V, to = 12.4 V',-oldn),sprintf('from = %g V, to = 12.45 V',-neg));
  z=fopen([p '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);z=fopen([p '/cell.circuit'],'w');fprintf(z,'%s',deck);fclose(z);fprintf(f,'%s,%s,14.1,31.35,%g,.07,16,8.86,12.45,%g\n',id,orig,les,neg);
 end
end
fclose(f);
