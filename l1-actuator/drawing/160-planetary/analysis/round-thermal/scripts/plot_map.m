% Draw the actual 3 mm finite-volume cells. Read only the generated CSV.
raw=fileread('eco-map.csv');
rows=regexp(raw,'(?m)^([-0-9.]+),([-0-9.]+),([-0-9.]+),(pcb|plate)$','tokens');
assert(numel(rows)>3000);
f=fopen('eco-map.svg','w');
fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="830" height="420" viewBox="0 0 830 420"><title>Locked 220 N m, proposed interfaces</title><rect width="100%%" height="100%%" fill="#ffffff"/><g font-family="sans-serif" fill="#182935"><text x="20" y="30" font-size="21">Active hold, 220 N·m at the output</text><text x="20" y="53" font-size="14">Proposed thermal interfaces, +45 °C remote sink, 3 mm grid</text>');
pal=[39 57 102;31 118 155;50 169 145;185 204 91;248 174 72;181 65 54];
for j=1:numel(rows)
    a=rows{j};x=str2double(a{1});y=str2double(a{2});temp=str2double(a{3});
    cx=180;if strcmp(a{4},'plate');cx=525;end
    c=shade(temp,pal);fprintf(f,'<rect x="%.3f" y="%.3f" width="6.15" height="6.15" fill="%s"/>',cx+2*x-3,225-2*y-3,c);
end
fprintf(f,'<text x="180" y="393" text-anchor="middle" font-size="17">PCB laminate</text><text x="525" y="393" text-anchor="middle" font-size="17">Aluminium cold plate</text>');
for i=0:100
    v=45+i*.60;fprintf(f,'<rect x="716" y="%.2f" width="16" height="2.25" fill="%s"/>',310-2*i,shade(v,pal));
end
for v=45:15:105
    fprintf(f,'<text x="739" y="%.2f" font-size="13">%.0f °C</text>',315-(v-45)*200/60,v);
end
fprintf(f,'</g></svg>');fclose(f);
function hex=shade(t,p)
    u=max(0,min(1,(t-45)/60))*5;j=min(5,1+floor(u));c=round(p(j,:)+(u-(j-1))*(p(j+1,:)-p(j,:)));
    hex=sprintf('#%02X%02X%02X',c(1),c(2),c(3));
end
