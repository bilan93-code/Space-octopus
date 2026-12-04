if ~exist('zero','dir'),mkdir('zero');end
f=fopen('zero-inputs.csv','w');fprintf(f,'id,base_case,precharge_target,fixture_ohm\n');n=0;
for k=[1 12 56 89 100 144]
 q=sprintf('enhanced/z%03d',k);for v={'BUS','RET'}
 n=n+1;id=sprintf('n%02d',n);path=['zero/' id];if ~exist(path,'dir'),mkdir(path);end
 lib=fileread([q '/cell.lib']);assert(numel(strfind(lib,' DC 0'))==1);lib=strrep(lib,'.ends switchcell',sprintf('RHISTORY SW %s 1meg\n.ends switchcell',v{1}));
 z=fopen([path '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);z=fopen([path '/cell.circuit'],'w');fprintf(z,'%s',fileread([q '/cell.circuit']));fclose(z);fprintf(f,'%s,z%03d,%s,1000000\n',id,k,v{1});end
end
fclose(f);
