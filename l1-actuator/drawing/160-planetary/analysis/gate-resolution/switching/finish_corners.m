if ~exist('cornerfinal','dir'),mkdir('cornerfinal');end
f=fopen('final-corner-inputs.csv','w');fprintf(f,'id,base_case,phase_A,nom_ron_ohm,actual_ron_ohm,actual_roff_ohm,gate_source_nF,body_TT_ns,Cgs_nF,cap_ESL_nH,cap_ESR_ohm\n');n=0;
for ron=[75 82]
for amps=[14.1 15]
for base={'y004','y016','y022','y034'}
 nm=base{1};q=['sensitivity/' nm];n=n+1;id=sprintf('x%03d',n);p=['cornerfinal/' id];if ~exist(p,'dir'),mkdir(p);end
 lib=fileread([q '/cell.lib']);lib=add_gate_caps(lib,20.9,2,.07);lib=strrep(lib,' 67.32',sprintf(' %.7g',.99*ron));lib=strrep(lib,'11.07n','8.86n');lib=strrep(lib,' DC 14.1',sprintf(' DC %g',amps));assert(numel(strfind(lib,'tt=16n'))==1);
 z=fopen([p '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);z=fopen([p '/cell.circuit'],'w');fprintf(z,'%s',fileread([q '/cell.circuit']));fclose(z);fprintf(f,'%s,%s,%g,%g,%g,6.732,20.9,16,8.86,2,.07\n',id,nm,amps,ron,.99*ron);
end
end
end
fclose(f);
