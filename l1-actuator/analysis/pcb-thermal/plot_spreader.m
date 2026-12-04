% RunMat-only SVG rendering for a headless checkout.
x = readmatrix('plate-x-mm.csv');
y = readmatrix('plate-y-mm.csv');
t = readmatrix('plate-temperature.csv');
svg = fopen('pcb-spreader.svg','w');
assert(svg>0);
fprintf(svg,'<svg xmlns="http://www.w3.org/2000/svg" width="960" height="775" viewBox="0 0 960 775">\n');
fprintf(svg,'<rect width="960" height="775" fill="#ffffff"/>\n');
fprintf(svg,'<g font-family="Inter,DejaVu Sans,sans-serif" fill="#16293a">\n');
fprintf(svg,'<text x="54" y="52" font-size="27" font-weight="700">PCB temperatures at locked 220 N&#183;m</text>\n');
fprintf(svg,'<text x="54" y="83" font-size="15">2.5 mm cells &#183; 45 &#176;C baseplate &#183; low copper spreading case &#183; target contact conductances</text>\n');
scale=3.55;
x0=105;
y0=674;
palette=[36 46 86;39 96 128;36 141 140;108 181 121;209 205 113;253 210 83];
ticks=linspace(45,67,size(palette,1));
dx=x(2)-x(1);
dy=y(2)-y(1);
for ix=1:length(x)
    for iy=1:length(y)
        rgb=round(interp1(ticks,palette,min(max(t(iy,ix),45),67)));
        fprintf(svg,'<rect x="%.3f" y="%.3f" width="%.3f" height="%.3f" fill="#%02x%02x%02x"/>\n', ...
            x0+(x(ix)-0.5*dx)*scale,y0-(y(iy)+0.5*dy)*scale,dx*scale+0.1,dy*scale+0.1,rgb(1),rgb(2),rgb(3));
    end
end
fprintf(svg,'<rect x="%g" y="%g" width="%g" height="%g" fill="none" stroke="#142b44" stroke-width="1.5"/>\n',x0,y0-158*scale,137*scale,158*scale);
for xmark=0:20:120
    fprintf(svg,'<text x="%g" y="%g" font-size="12" text-anchor="middle">%g</text>\n',x0+xmark*scale,y0+22,xmark);
end
for ymark=0:20:140
    fprintf(svg,'<text x="%g" y="%g" font-size="12" text-anchor="end">%g</text>\n',x0-10,y0-ymark*scale+4,ymark);
end
fprintf(svg,'<text x="340" y="724" font-size="14">Board X (mm)</text>\n');
fprintf(svg,'<text x="45" y="410" font-size="14" transform="rotate(-90 45 410)">Board Y (mm)</text>\n');
contacts=[34 116 138 147;64 83 111 123;46 107 49 65];
for j=1:3
    q=contacts(j,:);
    fprintf(svg,'<rect x="%g" y="%g" width="%g" height="%g" rx="3" fill="none" stroke="#ffffff" stroke-width="2" stroke-dasharray="6 4"/>\n', ...
        x0+q(1)*scale,y0-q(4)*scale,(q(2)-q(1))*scale,(q(4)-q(3))*scale);
end
fprintf(svg,'<text x="630" y="130" font-size="15" font-weight="700">Laminate temperature</text>\n');
for s=0:119
    rgb=round(interp1(ticks,palette,45+(s+0.5)*22/120));
    fprintf(svg,'<rect x="630" y="%.2f" width="20" height="1.1" fill="#%02x%02x%02x"/>\n',279-s,rgb(1),rgb(2),rgb(3));
end
for tt=[45 50 55 60 65 67]
    fprintf(svg,'<text x="660" y="%.2f" font-size="12">%d &#176;C</text>\n',284-(tt-45)*120/22,tt);
end
fprintf(svg,'<text x="630" y="326" font-size="15" font-weight="700">Proposed isolated contacts</text>\n');
fprintf(svg,'<text x="630" y="355" font-size="14">Shunt row &#183; 0.90 W/K</text>\n');
fprintf(svg,'<text x="630" y="379" font-size="14">Motor gate driver &#183; 0.30 W/K</text>\n');
fprintf(svg,'<text x="630" y="403" font-size="14">Brake driver &#183; 0.45 W/K</text>\n');
fprintf(svg,'<text x="630" y="464" font-size="14">Component junction temperatures</text>\n');
fprintf(svg,'<text x="630" y="486" font-size="14">require separate package and</text>\n');
fprintf(svg,'<text x="630" y="508" font-size="14">through-thickness measurements.</text>\n');
fprintf(svg,'</g></svg>\n');
assert(fclose(svg)==0);
