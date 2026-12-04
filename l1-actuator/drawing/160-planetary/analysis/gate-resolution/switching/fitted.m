if ~exist('fitted','dir'),mkdir('fitted');end
f=fopen('fitted-inputs.csv','w');fprintf(f,'id,base_case,gate_source_nF,cap_ESL_nH,cap_ESR_ohm\n');
for j=1:176
 id=sprintf('f%03d',j);orig=sprintf('v%03d',j);q=['qualified/' orig];p=['fitted/' id];if ~exist(p,'dir'),mkdir(p);end
 % Capacitor tolerance ±5%. Faster gate edges use minimum C and hot/slow
 % thermal corners use maximum C. Nominal capture uses nominal capacitance.
 scen=mod(floor((j-1)/11),8)+1;if scen==1,cap=22;elseif scen==6||scen==7,cap=23.1;else,cap=20.9;end
 lib=add_gate_caps(fileread([q '/cell.lib']),cap,2,.07);
 z=fopen([p '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);z=fopen([p '/cell.circuit'],'w');fprintf(z,'%s',fileread([q '/cell.circuit']));fclose(z);fprintf(f,'%s,%s,%g,2,.07\n',id,orig,cap);
end
fclose(f);
