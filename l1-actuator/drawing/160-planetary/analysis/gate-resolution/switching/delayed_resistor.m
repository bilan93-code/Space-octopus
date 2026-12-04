if ~exist('resistor','dir'),mkdir('resistor');end
f=fopen('resistor-inputs.csv','w');fprintf(f,'id,base_case,nominal_ron,actual_ron,quiet_clamp_connected,bus_V,positive_V,negative_magnitude_V,cap_ESL_nH,cap_ESR_ohm,phase_A,direction\n');n=0;
for ron=[68 71.5 75]
 for cl=[0 1]
  for j=[17 18 19 20 21 22 23 24]
   nm=sprintf('w%03d',j);q=['wide/' nm];n=n+1;id=sprintf('r%03d',n);p=['resistor/' id];if ~exist(p,'dir'),mkdir(p);end
   lib=fileread([q '/cell.lib']);lib=strrep(lib,' 67.32',sprintf(' %.7g',.99*ron));lib=strrep(lib,'RBL GLO SL 47k',sprintf('RBL GLPIN SEXT 47k\nRBH GHPIN SW 47k'));lib=strrep(lib,'CHL 2n','CHL 8n');lib=strrep(lib,'CLL 2n','CLL 8n');lib=strrep(lib,' 0.07',' 0.15');if cl==0,lib=regexprep(lib,'(?m)^RLOCAL [^\n]+\n','');lib=regexprep(lib,'(?m)^LLOCAL [^\n]+\n','');end
   z=fopen([p '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);z=fopen([p '/cell.circuit'],'w');fprintf(z,'%s',fileread([q '/cell.circuit']));fclose(z);
   k=mod(j-17,4);pos=12.45;if k==1||k==3,pos=12.15;end;neg=1.26;if k>=2,neg=1.65;end
   fprintf(f,'%s,%s,%g,%g,%d,54,%g,%g,8,.15,15,%d\n',id,nm,ron,.99*ron,cl,pos,neg,j>=21);
  end
 end
end
fclose(f);
