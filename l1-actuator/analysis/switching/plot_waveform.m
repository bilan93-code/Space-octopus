% Package-terminal drain voltage and complementary-device gate rebound, 10 ns export.
wave=readmatrix('nominal-waveform.csv','NumHeaderLines',1);
mask=wave(:,1)<=1400;
x=wave(mask,1);
f=fopen('commutation.svg','w');
fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="760" height="420" viewBox="0 0 760 420"><rect width="760" height="420" fill="white"/><g font-family="sans-serif" fill="#143047">\n');
fprintf(f,'<text x="60" y="30" font-size="21">Low-side turn-on at 54 V and 15.242 A</text>\n');
ranges=[-5 75;-0.5 2]; cols=[3 5]; titles={'Low-side drain-to-source (V)','Off high-side gate-to-source (V)'};
for p=1:2
    top=65+(p-1)*155; bottom=top+105; lo=ranges(p,1); hi=ranges(p,2);
    fprintf(f,'<text x="60" y="%d" font-size="14">%s</text>\n',top-8,titles{p});
    for y=linspace(lo,hi,3)
        py=bottom-105*(y-lo)/(hi-lo);
        fprintf(f,'<path d="M60 %.2f H720" stroke="#dbe4e8"/><text x="52" y="%.2f" text-anchor="end" font-size="12">%.2g</text>\n',py,py+4,y);
    end
    if p==2
        py=bottom-105*(0.5-lo)/(hi-lo);
        fprintf(f,'<path d="M60 %.2f H720" stroke="#ab3f3f" stroke-dasharray="5 4"/><text x="715" y="%.2f" text-anchor="end" font-size="12" fill="#923838">0.50 V screening limit</text>\n',py,py-5);
    end
    fprintf(f,'<polyline fill="none" stroke="#166681" stroke-width="1.8" points="');
    xy=[60+660*x/1400,bottom-105*(wave(mask,cols(p))-lo)/(hi-lo)];
    fprintf(f,'%.2f,%.2f ',xy'); fprintf(f,'"/>\n');
end
for t=0:200:1400
    fprintf(f,'<text x="%.2f" y="348" text-anchor="middle" font-size="12">%d</text>\n',60+660*t/1400,t);
end
fprintf(f,'<text x="390" y="375" text-anchor="middle" font-size="13">Time (ns)</text><text x="60" y="405" font-size="12">Native RunMat transistor-level model. The reported scalar extrema use the solver time grid.</text></g></svg>\n');
fclose(f);
