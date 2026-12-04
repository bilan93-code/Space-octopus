% Actual rail-clamped coupon with a larger guard band in the negative rail.
base={'rated','rated42','long','longweak','long20','large_cgd','long_large_cgd','diode_high','fine'};mkdir('bias');
for j=1:length(base)
    for amp=[1.2 1.5]
        nm=base{j};id=sprintf('%s_%.0f',nm,10*amp);origin=['coupon-corners/' nm];path=['bias/' id];mkdir(path);
        l=fileread([origin '/cell.lib']);d=fileread([origin '/cell.circuit']);l=strrep(l,' -0.8',sprintf(' -%.1f',amp));d=strrep(d,'from = -0.8 V',sprintf('from = -%.1f V',amp));
        g=fopen([path '/cell.circuit'],'w');fprintf(g,'%s',d);fclose(g);g=fopen([path '/cell.lib'],'w');fprintf(g,'%s',l);fclose(g);
    end
end
