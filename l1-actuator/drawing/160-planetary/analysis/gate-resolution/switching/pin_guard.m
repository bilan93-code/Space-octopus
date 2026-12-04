if ~exist('guard','dir'),mkdir('guard');end
f=fopen('guard-inputs.csv','w');fprintf(f,'id,base_case,series_pin_resistor_ohm,C8_pF\n');n=0;
for re=[4.7 22 47 100]
 for cp=[1000 2200]
  for nm={'s041','s042','s043','s044'}
   orig=nm{1};q=['r75-operating/' orig];n=n+1;id=sprintf('g%03d',n);p=['guard/' id];if ~exist(p,'dir'),mkdir(p);end
   lib=fileread([q '/cell.lib']);lib=strrep(lib,'RGCLTR GCLT CLPIN7 .08',sprintf('RGCLTR GCLT CLPIN7 %g',re+.08));if mod(n,2)==0,cap=cp*1.05;else,cap=cp*.95;end;lib=regexprep(lib,'C8 CSDIE CLPIN8 [0-9.]+p',sprintf('C8 CSDIE CLPIN8 %gp',cap));z=fopen([p '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);z=fopen([p '/cell.circuit'],'w');fprintf(z,'%s',fileread([q '/cell.circuit']));fclose(z);fprintf(f,'%s,%s,%g,%g\n',id,orig,re,cap);
  end
 end
end
fclose(f);
