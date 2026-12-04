% A freewheel Schottky from each local negative gate rail to its gate pin gives
% a return for negative Miller current independently of the turn-on resistor.
list=[1 2 3 4 5 6 8 9 10 14];mkdir('railclamp');
for j=1:length(list)
    n=sprintf('g%02d',list(j));p=['railclamp/' n];mkdir(p);lib=fileread(['coupon/' n '/cell.lib']);dk=fileread(['coupon/' n '/cell.circuit']);
    ix=strfind(lib,'VNEG NEG SW ');sub=lib(ix(1)+12:end);bias=sscanf(sub,'%f',1);
    part=sprintf('VNL NLOW SEXT %g\nDNLOW NLOW NCL DFAST\nLNC NCL GLPIN 2n\nDNHIGH NEG HCL DFAST\nLHC HCL GHPIN 2n\n',bias);
    lib=strrep(lib,'.ends switchcell',[part '.ends switchcell']);
    g=fopen([p '/cell.circuit'],'w');fprintf(g,'%s',dk);fclose(g);g=fopen([p '/cell.lib'],'w');fprintf(g,'%s',lib);fclose(g);
end
