function make_rebased(p)
 q=[p '/rebased'];if ~exist(q,'dir'),mkdir(q);end
 [l,c]=gauge(fileread([p '/cell.lib']),fileread([p '/cell.circuit']));
 f=fopen([q '/cell.lib'],'w');fprintf(f,'%s',l);fclose(f);f=fopen([q '/cell.circuit'],'w');fprintf(f,'%s',c);fclose(f);
end
