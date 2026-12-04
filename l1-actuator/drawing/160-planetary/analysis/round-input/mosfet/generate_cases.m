% Comparative TO-220 candidate, unchanged board pin order G/D/S and shunts.
% C values here are deliberately constant charge-equivalents; TI's supplied
% PSpice level-7 model is checked separately for native compatibility.
base='../../round-power/cases/static54/';
original=fileread([base 'cell.lib']); cir=fileread([base 'cell.circuit']);
% IDRIVEP A / IDRIVEN A, Cgd nF, shared source nH / bus nH / gate nH,
% current A, intrinsic gate ohm, local Cgs added nF, recovery TT ns.
labels={'nom','slow','drive100','strong','high_miller','high_L','charge_L','peak','peak_L','slow_cap','peak_cap','rated_1ns'};
v=[.15 .30 .34 3 24 30 11.432 1.4 0 8;
   .05 .30 .34 3 24 30 11.432 1.4 0 8;
   .100 .30 .34 3 24 30 11.432 1.4 0 8;
   .05 .60 .34 3 24 30 11.432 1.4 0 8;
   .05 .30 .51 3 24 30 11.432 2.8 0 30;
   .05 .30 .34 8 65 65 11.432 1.4 0 8;
   .05 .30 .51 8 65 65 11.432 2.8 0 30;
   .05 .30 .34 3 24 30 20 1.4 0 8;
   .05 .30 .51 8 65 65 20 2.8 0 30;
   .05 .30 .51 8 65 65 11.432 2.8 4.7 30;
   .05 .30 .51 8 65 65 20 2.8 4.7 30;
   .05 .30 .34 3 24 30 11.432 1.4 0 8];
for i=1:numel(labels)
    name=labels{i}; folder=['cases/' name]; if ~isfolder(folder);mkdir(folder);end
    s=original; c=cir;
    s=strrep(s,'11.07n','9.203n'); s=strrep(s,'0.4n','1.773n');
    s=strrep(s,'3.65m','2.12m'); s=strrep(s,'vto=1.65 kp=465','vto=2.5 kp=760');
    s=strrep(s,'0.9n',sprintf('%.3fn',v(i,3)));
    s=strrep(s,'-0.3,0.15',sprintf('-%.3f,%.3f',v(i,2),v(i,1)));
    s=strrep(s,'tt=8n',sprintf('tt=%gn',v(i,10)));
    s=strrep(s,'GHPIN 2.1',sprintf('GHPIN %.1f',v(i,8)));
    s=strrep(s,'GLO 2.1',sprintf('GLO %.1f',v(i,8)));
    s=strrep(s,' 3n',sprintf(' %gn',v(i,4)));
    s=strrep(s,' 24n',sprintf(' %gn',v(i,5)));
    s=strrep(s,' 30n',sprintf(' %gn',v(i,6)));
    s=strrep(s,'DC 11.432',sprintf('DC %.3f',v(i,7)));
    if v(i,9)>0; s=strrep(s,' 1f',sprintf(' %.1fn',v(i,9))); end
    if strcmp(name,'rated_1ns'); c=strrep(c,'2 ns','1 ns'); end
    source_avg=1.65+.05*v(i,7);
    c=regexprep(c,'min = 2.1966 V, max = 2.2466 V',sprintf('min = %.4f V, max = %.4f V',source_avg-.025,source_avg+.025));
    c=strrep(c,'min = 4.5 V','min = 6 V');
    write_text([folder '/cell.lib'],s); write_text([folder '/cell.circuit'],c);
end
function write_text(p,s)
fd=fopen(p,'w');assert(fd>=0);fprintf(fd,'%s',s);fclose(fd);
end
