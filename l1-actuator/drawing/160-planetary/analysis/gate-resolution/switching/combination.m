if ~exist('combined','dir'),mkdir('combined');end
f=fopen('combined-inputs.csv','w');fprintf(f,'id,base_case,gate_source_nF,Ron_ohm,body_TT_ns,Cgs_nF,cap_ESL_nH,cap_ESR_ohm\n');n=0;
% Combined stresses are critical, the real diode recovery is not bounded by
% any one assumed transit time. The 39–47 nF runs are exploratory only.
for cap=[20.9 31.35 44.65]
for ron=[61.38 67.32]
for base={'y004','y016','y022','y034'}
 nm=base{1};q=['sensitivity/' nm];n=n+1;id=sprintf('e%03d',n);p=['combined/' id];if ~exist(p,'dir'),mkdir(p);end
 lib=fileread([q '/cell.lib']);lib=add_gate_caps(lib,cap,2,.07);lib=strrep(lib,' 67.32',' 71.8876');lib=strrep(lib,' 71.8876',sprintf(' %g',ron));lib=strrep(lib,'11.07n','8.86n');assert(numel(strfind(lib,'tt=16n'))==1);
 z=fopen([p '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);z=fopen([p '/cell.circuit'],'w');fprintf(z,'%s',fileread([q '/cell.circuit']));fclose(z);fprintf(f,'%s,%s,%g,%g,16,8.86,2,.07\n',id,nm,cap,ron);
end
end
end
fclose(f);
