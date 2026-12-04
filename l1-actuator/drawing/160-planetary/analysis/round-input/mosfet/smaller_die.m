% Pin-compatible 100 V TO-220 CSD19531KCS. Cap and topology sensitivities.
parent='cases/slow/';
circuit=fileread([parent 'cell.circuit']); lib=fileread([parent 'cell.lib']);
names={'as_is','short','long','cap22','cap47','cap10','cap22_long','cap47_long','cap10_long','cap47_stress','cap10_stress','upper_R_and_Q'};
% Added C in nF, bus/source/gate nH, current, extra capacitance scale, TT.
v=[0 24 3 30 11.432 1 8;0 10 1 5 11.432 1 8;0 65 8 65 11.432 1 30;
2.2 24 3 30 11.432 1 8;4.7 24 3 30 11.432 1 8;10 24 3 30 11.432 1 8;
2.2 65 8 65 11.432 1.5 30;4.7 65 8 65 11.432 1.5 30;10 65 8 65 11.432 1.5 30;
4.7 65 8 65 20 1.5 30;10 65 8 65 20 1.5 30;10 65 8 65 15.589 1.5 30];
for k=1:numel(names)
    s=lib; c=circuit;
    s=strrep(s,'9.203n','2.967n'); s=strrep(s,'1.773n','0.547n');
    s=strrep(s,'0.340n',sprintf('%.4fn',0.15*v(k,6)));
    s=strrep(s,'vto=2.5 kp=760','vto=2.7 kp=186');
    s=strrep(s,'2.12m','5.65m'); rg=1.3;
    if v(k,6)>1;rg=2.6;end
    s=strrep(s,'GHPIN 1.4',sprintf('GHPIN %.1f',rg));s=strrep(s,'GLO 1.4',sprintf('GLO %.1f',rg));
    if v(k,1)>0;s=strrep(s,' 1f',sprintf(' %.1fn',v(k,1)));end
    s=strrep(s,' 24n',sprintf(' %gn',v(k,2)));s=strrep(s,' 3n',sprintf(' %gn',v(k,3)));s=strrep(s,' 30n',sprintf(' %gn',v(k,4)));
    s=strrep(s,'DC 11.432',sprintf('DC %.3f',v(k,5)));s=strrep(s,'tt=8n',sprintf('tt=%gn',v(k,7)));
    av=1.65+.05*v(k,5);c=regexprep(c,'min = 2.1966 V, max = 2.2466 V',sprintf('min = %.4f V, max = %.4f V',av-.025,av+.025));
    out=['small/' names{k}]; if ~isfolder(out); mkdir(out);end
    f=fopen([out '/cell.lib'],'w'); fprintf(f,'%s',s);fclose(f);
    f=fopen([out '/cell.circuit'],'w'); fprintf(f,'%s',c);fclose(f);
end
