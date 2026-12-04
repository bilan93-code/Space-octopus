if ~exist('damped','dir'),mkdir('damped');end
idbase={'l001','l007','l019','l025','l028','l034','l043','l052'};
f=fopen('damped-inputs.csv','w');fprintf(f,'id,base_case,gate_source_nF\n');n=0;
for cap=[1.0 2.09 3.135 4.465]
 for j=1:length(idbase)
    n=n+1;id=sprintf('k%03d',n);q=['geometry/' idbase{j}];p=['damped/' id];if ~exist(p,'dir'),mkdir(p);end
    lib=fileread([q '/cell.lib']);str=sprintf(' %gn',cap);lib=strrep(lib,' 1f',str);f1=fopen([p '/cell.lib'],'w');fprintf(f1,'%s',lib);fclose(f1);f1=fopen([p '/cell.circuit'],'w');fprintf(f1,'%s',fileread([q '/cell.circuit']));fclose(f1);fprintf(f,'%s,%s,%.8g\n',id,idbase{j},cap);
 end
end
fclose(f);
