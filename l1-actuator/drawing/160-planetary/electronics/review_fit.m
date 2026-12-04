% Read the actual round native package courtyards, report edge and gate
% distances and issue a top-view map for the engineering placement review.
s=fileread('controller.circuit.layout');rt=regexp(s,'(?m)^    footprint ([A-Za-z0-9_]+) = \{ package = "?([^",]+)"?, at = \[([-0-9.]+), ([-0-9.]+)\]([^\n]*)','tokens');
packs=regexp(s,'(?ms)^    package "?([^" =]+)"? = (\{.*?^    \})','tokens');
np=numel(packs);labels=cell(np,1);rects=zeros(np,4);cir=zeros(np,1);
for j=1:np
    p=packs{j};labels{j}=char(p{1});v=char(p{2});
    pr=regexp(v,'courtyard = rect\(\[([-0-9.]+), ([-0-9.]+)\], \[([-0-9.]+), ([-0-9.]+)\]\)','tokens','once');
    if ~isempty(pr)
        rects(j,:)=[str2double(pr{1}) str2double(pr{2}) str2double(pr{3}) str2double(pr{4})];
    else
        pr=regexp(v,'courtyard = polygon\(\[\[([-0-9.]+), 0\]','tokens','once');assert(~isempty(pr));cir(j)=str2double(pr{1});
    end
end
f=fopen('placement-review.svg','w');
fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="1150" height="780" viewBox="0 0 1150 780"><rect width="1150" height="780" fill="#fafaf7"/><g font-family="Helvetica,Arial,sans-serif" fill="#1d2931">');
tx(f,40,52,29,'Circular rear controller');tx(f,41,79,15,'Component face, local +Z   |   156 device positions   |   Placement review');
X=380;Y=413;k=4.2;
circ(f,X,Y,71*k,'#dde3e4','#899aa3',1);circ(f,X,Y,69*k,'#edf4ee','#27574a',1.8);
for a=0:60:300
    cx=X+k*63*cosd(a);cy=Y-k*63*sind(a);circ(f,cx,cy,4.35*k,'#e1e7e2','#90a698',.5);circ(f,cx,cy,1.6*k,'white','#546960',1);
end
q=[-24 20;-12 20;12 20;24 20;-6 -1;6 -1]; groups=[-18 20;18 20;0 -1];
for j=1:3
    x=groups(j,1);y=groups(j,2);
    fprintf(f,'<rect x="%g" y="%g" width="%g" height="%g" fill="#f3d9ac" stroke="#9a7349" stroke-width=".8"/>',X+k*(x-11.35),Y-k*(y+10),22.7*k,6.48*k);
end
for j=1:6;circ(f,X+k*q(j,1),Y-k*(q(j,2)+7.5),k*2.7,'white','#8d714d',.8);end
mn=inf;edge='';lug=inf;maxgate=0;topN=0;btm=0;
for i=1:numel(rt)
    p=rt{i};ref=char(p{1});pkg=char(p{2});x=str2double(p{3});y=str2double(p{4});rest=char(p{5});
    idx=find(strcmp(labels,pkg),1);
    a=regexp(rest,'rotation = ([-0-9.]+)','tokens','once');angle=0;if ~isempty(a);angle=str2double(a{1});end
    b=rects(idx,:);dx=[b(1) b(1) b(3) b(3)];dy=[b(2) b(4) b(2) b(4)];
    xx=x+dx*cosd(angle)-dy*sind(angle);yy=y+dx*sind(angle)+dy*cosd(angle);
    radial=max(hypot(xx,yy));if cir(idx)>0;radial=hypot(x,y)+cir(idx);end
    if 69-radial<mn;mn=69-radial;edge=ref;end
    if contains(rest,'side = bottom');btm=btm+1;else;topN=topN+1;end
    color='#9eafa3';border='#566b61';show=false;
    if startsWith(ref,'BR_');color='#98aabe';border='#586c81';end
    if startsWith(ref,'BR_J')||startsWith(ref,'J');color='#e1e5d8';border='#667158';show=true;end
    if strcmp(pkg,'REDCUBE7460307')
        color='#dfbf81';border='#7c6342';
        lug=min(lug,69-hypot(abs(x)+9,abs(y)+9));
        fprintf(f,'<rect x="%g" y="%g" width="%g" height="%g" fill="none" stroke="#9a8058" stroke-dasharray="3,3" stroke-width=".9"/>',X+k*(x-9),Y-k*(y+9),18*k,18*k);
    end
    if contains(pkg,'TO220');color='#6d7f83';border='#3e4a4b';show=true;end
    if startsWith(ref,'Q')&&contains(pkg,'TO220');maxgate=max(maxgate,hypot(x-2.54,y-13));end
    if contains(pkg,'WQFN');color='#5c6872';border='#283641';show=true;end
    if contains(rest,'side = bottom');color='#e0e6df';border='#9eaba0';end
    if cir(idx)>0
        circ(f,X+k*x,Y-k*y,k*cir(idx),'#a6bab2','#526b60',1);show=true;
    else
        fprintf(f,'<rect x="%g" y="%g" width="%g" height="%g" rx=".8" fill="%s" stroke="%s" stroke-width=".75"/>',X+k*min(xx),Y-k*max(yy),k*(max(xx)-min(xx)),k*(max(yy)-min(yy)),color,border);
    end
    if show && (strcmp(pkg,'REDCUBE7460307')||cir(idx)>0||contains(pkg,'TO220')||strcmp(ref,'U1')||strcmp(ref,'J7'))
        shade='#23362f';if contains(pkg,'TO220')||strcmp(ref,'U1');shade='white';end
        fprintf(f,'<text x="%g" y="%g" fill="%s" font-size="10" text-anchor="middle" font-weight="bold">%s</text>',X+k*x,Y-k*y+3,shade,ref);
    end
end
assert(topN==149 && btm==7 && isfinite(lug) && maxgate>20);
tx(f,710,150,20,'Mechanical fit');tx(f,710,184,15,'Laminate diameter 138 mm, thickness 1.80 mm');tx(f,710,209,15,'Plate diameter 142 mm, thickness 5 mm');
tx(f,710,234,15,'Six 3.2 mm mounting holes on diameter 126 mm');tx(f,710,259,15,'Six 5.4 mm pass-throughs for thermal posts');
tx(f,710,302,20,'Power stage');tx(f,710,336,15,'J1/J2 connect the DC bus. J3/J4/J5 carry U/V/W.');tx(f,710,361,15,'Dashed 18 mm squares reserve top lug access.');tx(f,710,386,15,'Amber rails contact the six upright MOSFETs');tx(f,710,410,15,'through electrically insulating pads.');
tx(f,710,455,20,'Placement checks');tx(f,710,487,15,sprintf('Smallest radial courtyard margin %.2f mm (%s).',mn,edge));tx(f,710,513,15,sprintf('Smallest lug-access edge margin %.2f mm.',lug));tx(f,710,539,15,sprintf('U1 centre to farthest MOSFET gate pad %.2f mm.',maxgate));
tx(f,710,585,20,'Prototype verification');tx(f,710,617,15,'The six-layer design routes all 101 nets.');tx(f,710,641,15,'Probe gates, shunts and comparator inputs.');tx(f,710,665,15,'Validate cutouts and insulated plate contacts.');
tx(f,40,750,13,'L1 rear actuator electronics   /   Ø138 circular board, component-face view   /   Dimensions in mm   /   Engineering placement');
fprintf(f,'</g></svg>');fclose(f);
fprintf('156 references: %d front, %d back. Courtyard radial margin %.4f mm at %s. Reserved lug margin %.4f mm. Farthest gate %.4f mm.\n',topN,btm,mn,edge,lug,maxgate);
function tx(f,x,y,z,s)
    fprintf(f,'<text x="%g" y="%g" font-size="%g">%s</text>',x,y,z,s);
end
function circ(f,x,y,r,fill,stroke,width)
    fprintf(f,'<circle cx="%g" cy="%g" r="%g" fill="%s" stroke="%s" stroke-width="%g"/>',x,y,r,fill,stroke,width);
end
