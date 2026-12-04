% Separate geometry sensitivity. Lumped components are circuit assumptions, never an extraction from the routed lengths.
base='../../round-power/cases/static54/'; lib0=fileread([base 'cell.lib']); cir=fileread([base 'cell.circuit']);
% Lbus, Lcommon-source (per power device), Lgate (each), positive limited drive mA, Miller nF.
rows=[24 3 30 150 .9;24 3 5 150 .9;24 1 5 150 .9;10 1 5 150 .9;24 3 30 50 .9;24 3 5 50 .9;24 1 5 50 .9;10 1 5 50 .9;10 1 5 50 1.5;24 .5 2 50 .9;24 .5 2 50 1.5;24 1 5 50 .29];
mkdir('geometry-cases');f=fopen('geometry-inputs.csv','w');fprintf(f,'case,L_bus_nH,L_source_nH,L_gate_nH,drive_on_mA,Cgd_nF\n');
for j=1:size(rows,1)
 r=rows(j,:);id=sprintf('g%02d',j);path=['geometry-cases/' id '/'];mkdir(path);
 lib=strrep(lib0,'LBUS BPRE DH 24n',sprintf('LBUS BPRE DH %gn',r(1)));
 lib=strrep(lib,'LSH SHI SW 3n',sprintf('LSH SHI SW %gn',r(2))); lib=strrep(lib,'LSL SL SEXT 3n',sprintf('LSL SL SEXT %gn',r(2)));
 lib=strrep(lib,'LGATE OUT GF 30n',sprintf('LGATE OUT GF %gn',r(3)));lib=strrep(lib,'LGH GHLEAD SW 30n',sprintf('LGH GHLEAD SW %gn',r(3)));
 lib=strrep(lib,'-0.3,0.15',sprintf('-0.3,%g',r(4)*.001));lib=strrep(lib,' 0.9n',sprintf(' %gn',r(5)));
 fn=fopen([path 'cell.lib'],'w');fwrite(fn,lib);fclose(fn);fn=fopen([path 'cell.circuit'],'w');fwrite(fn,cir);fclose(fn);
 fprintf(f,'%s,%g,%g,%g,%g,%g\n',id,r);
end
fclose(f);
