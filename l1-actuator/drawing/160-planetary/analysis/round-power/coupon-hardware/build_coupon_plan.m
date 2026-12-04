% Native RunMat dimensional design for the independent, de-energized coupon review.
% XY are provisional board millimetres. This program emits no routed copper.
% TI UCC21520 DW0016B (HV alternative), Vishay SS14 / document 88746.
f=fopen('coupon_packages.circuit','w');assert(f>=0);
fprintf(f,'runmat 0.7\nstd 1\n\n// TI DW0016B high-voltage / isolation land pattern. Dimensions in millimetres.\nfootprint SOIC16_DW_WIDE = {\n    pads = [\n');
for pin=1:16
 if pin<=8;x=-4.875;y=(4.5-pin)*1.27;else;x=4.875;y=(pin-12.5)*1.27;end
 comma=',';if pin==16;comma='';end
 fprintf(f,'        { number = "%d", shape = roundrect, size = [1.65, 0.60], at = [%.4f, %.4f], layers = smd, ratio = 0.08 }%s\n',pin,x,y,comma);
end
fprintf(f,'    ],\n    courtyard = rect([-5.95, -5.50], [5.95, 5.50]),\n    fab = [rect([-3.80, -5.25], [3.80, 5.25])],\n    silk = [circle([-4.9, 5.31], 0.15, fill = true)],\n    body = { height = 2.65, size = [7.6, 10.5] }\n}\n\n');
fprintf(f,'// Vishay SS14-E3/61T, SMA / DO-214AC, doc 88746. Pad 1 is the banded cathode.\nfootprint SMA_DO214AC = {\n    pads = [\n        { number = "1", shape = rect, size = [1.75, 1.80], at = [-1.765, 0], layers = smd },\n        { number = "2", shape = rect, size = [1.75, 1.80], at = [1.765, 0], layers = smd }\n    ],\n    courtyard = rect([-2.94, -1.70], [2.94, 1.70]),\n    fab = [rect([-2.25, -1.395], [2.25, 1.395])],\n    silk = [line([-2.70, -1.30], [-2.70, 1.30])],\n    body = { height = 2.29, size = [4.50, 2.79] }\n}\n');
fclose(f);
% Row format: reference, package class, x, y, positive anticlockwise rotation.
names={'U1','Q1','Q2','D1','D2','D3','D4','RG1','RG2','RG3','RG4','RGS1','RGS2','R1','R2','R3','R4','RB1','RB2','C1','C2','C3','C4','C5','C6','C7','C8','C9','C10','C11','C12','CB1','RS1','J1','J2','J3','J4','J5','J6','J7','J8','J9','J10','J11'};
kinds={'DW','TO220','TO220','SMA','SMA','SMA','SMA','1206','1206','1206','1206','0805','0805','0805','0805','0805','0805','1206','1206','0805','0805','0805','0805','0805','1206','0805','0805','1206','0805','1210','1210','CAN','2512','M4','M4','M4','H6','H3','H3','H2','H2','H2','H2','H2'};
pose=[32 43 0;61 52 0;61 34 0;52 52 0;54 46.7 180;52 34 0;54 39.6 180;47 48.55 0;48 55.8 0;46.4 37.5 0;48 30.5 0;62 47 0;62 39.5 0;18 52 0;22.2 36.2 90;16 56 0;16 32.5 0;81 34 0;81 29 0;23.1 43.8 90;21.5 48.5 0;18 37.5 0;18 43 0;42.2 47.7 0;41.5 53 90;44 59.5 0;41.6 38 0;41.5 32 90;44 26.8 0;70 47.5 90;70 41.5 90;81 62 0;69 29 0;100 69 0;100 17 0;100 43 0;9 43 90;49 72 0;49 14 0;60 60.5 0;59 25.2 0;71 21.5 0;79.5 43 90;70 35.5 0];
n=numel(names);assert(n==44 && size(pose,1)==n && numel(kinds)==n);
cut=[27.95 36.05];bw=116;bh=86;
assert(abs((9.75-1.65)-8.10)<1e-8 && abs((3*1.27-.60)-3.21)<1e-8);
assert(abs((2*1.765-1.75)-1.78)<1e-8 && (2*1.765+1.75)-5.28<1e-8);
assert(1.75>=1.52 && 1.80>=1.68 && 1.78<=1.88);
bound=zeros(n,4);emin=Inf;gmin=Inf;ia=0;ib=0;
for i=1:n
 b=box(kinds{i});x=pose(i,1);y=pose(i,2);a=pose(i,3);
 px=[b(1) b(1) b(3) b(3)];py=[b(2) b(4) b(2) b(4)];rx=x+px*cosd(a)-py*sind(a);ry=y+px*sind(a)+py*cosd(a);bound(i,:)=[min(rx) min(ry) max(rx) max(ry)];
 emin=min([emin, min(rx),bw-max(rx),min(ry),bh-max(ry)]);
 for j=1:i-1
   v=bound(i,:);w=bound(j,:);dx=max([0,v(1)-w(3),w(1)-v(3)]);dy=max([0,v(2)-w(4),w(2)-v(4)]);sep=hypot(dx,dy);
   if sep<0.26;fprintf('Courtyard pairs inside 0.26 mm: %s / %s %.3f\n',names{i},names{j},sep);end
   if sep<gmin;gmin=sep;ia=i;ib=j;end
 end
 if i~=1;assert(bound(i,3)<=cut(1)||bound(i,1)>=cut(2));end
end
fprintf('References %d, minimum provisional rectangular courtyard separation %.3f mm (%s / %s), edge %.3f mm.\n',n,gmin,names{ia},names{ib},emin);
assert(gmin>0.25 && emin>2);
for j=1:3
  idx=find(strcmp(names,sprintf('J%d',j)),1);b=pose(idx,1:2);
  for k=1:n
    if k==idx;continue;end
    p=bound(k,:);dx=max([0,p(1)-(b(1)+9),b(1)-9-p(3)]);dy=max([0,p(2)-(b(2)+9),b(2)-9-p(4)]);assert(hypot(dx,dy)>0);
  end
end
fprintf('M4 tool squares 18 mm, clear of all other planned courtyards. I/O land edges 8.10 mm, high/low live output lands 3.21 mm (NC lands between).\n');
model={'VGS_H','VGS_L','VSHUNT','VBUS','VDS_L'};
jn={'J7','J8','J9','J10','J11'};
points={'Q1.1 + Q1.3','Q2.1 + Q2.3','RS1.1 + RS1.2','C11.1 + C11.2','Q2.2 + Q2.3'};
probe=[58.46 52 63.54 52;58.46 34 63.54 34;66.145 29 71.855 29;70 46.075 70 48.925;61 34 63.54 34];
f=fopen('coupon-positions.tsv','w');fprintf(f,'reference\tclass\tx_mm\ty_mm\trotation_deg\tcourtyard_left_mm\tcourtyard_bottom_mm\tcourtyard_right_mm\tcourtyard_top_mm\n');for i=1:n;fprintf(f,'%s\t%s\t%.3f\t%.3f\t%.0f\t%.3f\t%.3f\t%.3f\t%.3f\n',names{i},kinds{i},pose(i,1),pose(i,2),pose(i,3),bound(i,1),bound(i,2),bound(i,3),bound(i,4));end;fclose(f);
f=fopen('coupon-probe-pairs.tsv','w');fprintf(f,'pair\theader\tdevice_contacts\tpositive_x_mm\tpositive_y_mm\tnegative_x_mm\tnegative_y_mm\n');for i=1:5;fprintf(f,'%s\t%s\t%s\t%.3f\t%.3f\t%.3f\t%.3f\n',model{i},jn{i},points{i},probe(i,1),probe(i,2),probe(i,3),probe(i,4));end;fclose(f);
function b=box(t)
 if strcmp(t,'DW');b=[-5.95 -5.5 5.95 5.5];elseif strcmp(t,'SMA');b=[-2.94 -1.70 2.94 1.70];elseif strcmp(t,'TO220');b=[-5.65 -2.45 5.65 3.30];elseif strcmp(t,'CAN');b=[-8.55 -8.55 8.55 8.55];elseif strcmp(t,'M4');b=[-7.55 -7.55 7.55 7.55];elseif strcmp(t,'2512');b=[-3.94 -2.10 3.94 2.10];elseif strcmp(t,'1210');b=[-2.55 -1.80 2.55 1.80];elseif strcmp(t,'1206');b=[-2.45 -1.05 2.45 1.05];elseif strcmp(t,'0805');b=[-1.80 -1.05 1.80 1.05];else;n=str2double(t(2:end));b=[-n*1.27-.25 -1.52 n*1.27+.25 1.52];end
end
