if ~exist('scaling','dir'),mkdir('scaling');end
f=fopen('scaling-inputs.csv','w');fprintf(f,'id,base_case,scale_case,phase_A,cap_ESL_nH,cap_ESR_ohm,gate_nH\n');n=0;curr=[0 .1 .5 3 6 9 11.432 12.2 13.190500937885 14.1 15];
for j=1:6
 % Large low-ESR and high-ESR cap loop applied to the fast imposed-current
 % and slow-loss corners. Two polarity reps at each geometry.
 origins=[12 100 56 144 12 100];es=[.15 .15 .15 .15 .015 .015];lg=[10 10 15 15 5 5];
 for i=1:length(curr)
    k=origins(j)+i-1;nm=sprintf('z%03d',k);q=['enhanced/' nm];n=n+1;id=sprintf('m%03d',n);p=['scaling/' id];if ~exist(p,'dir'),mkdir(p);end
    lib=fileread([q '/cell.lib']);lib=strrep(lib,'CHL 2n','CHL 8n');lib=strrep(lib,'CLL 2n','CLL 8n');lib=strrep(lib,' 0.07',sprintf(' %.6g',es(j)));lib=strrep(lib,'LGATE OUT GF 15n',sprintf('LGATE OUT GF %gn',lg(j)));lib=strrep(lib,'LGH GHLEAD NEG 15n',sprintf('LGH GHLEAD NEG %gn',lg(j)));
    z=fopen([p '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);z=fopen([p '/cell.circuit'],'w');fprintf(z,'%s',fileread([q '/cell.circuit']));fclose(z);fprintf(f,'%s,%s,%d,%.12g,8,%g,%g\n',id,nm,j,curr(i),es(j),lg(j));
 end
end
fclose(f);
