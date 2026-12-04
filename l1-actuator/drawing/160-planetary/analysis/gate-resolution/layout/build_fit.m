% Native nominal envelope investigation. Gate tile laminate bottom is z=0.
mkdir('mechanical');b=char(fileread('placed.layout'));cy=[-6.3 -11.2 8.2 17.2];q=[-34 25;-17 25;9 25;26 25;-9 -9;8 -9];x0=q-[2.54*ones(6,1) zeros(6,1)];
part('tile_laminate',cy,.84,'#125235',[0 0 .70;2.54 0 1.0;5.08 0 .70]);
ids={'TID','R12','S08','SMA','C1206','C1210','C0603'};dims=[4.0 5.0 1.75;3.2 1.6 .61;2.0 1.25 1.25;4.50 2.79 2.29;3.2 1.6 1.8;3.2 2.5 2.7;1.6 .8 .9];
for i=1:numel(ids);part(['tile_' ids{i}],[-dims(i,1:2)/2 dims(i,1:2)/2],dims(i,3),'#71685d',zeros(0,3));end
f=fopen('mechanical/gate_tile_assy.assembly','w');fprintf(f,'runmat 0.7\nstd 1\nassembly gate_tile_assy {\n');occ(f,'part','tile_laminate','card',[0 0 0 0]);
rr=regexp(b,'(?m)^ footprint ([A-Z0-9]+) = \{package=([A-Za-z0-9]+), at=\[([-\d.]+),([-\d.]+)\], rotation=([-\d.]+), ([^\n]*)','tokens');
for j=1:numel(rr);a=rr{j};idx=find(strcmp(ids,a{2}),1);if ~isempty(idx);X=str2double(a{3});Y=str2double(a{4});rot=str2double(a{5});h=.84;if contains(a{6},'side=bottom');h=-dims(idx,3);end;occ(f,'part',['tile_' ids{idx}],a{1},[X Y h rot]);end;end
fprintf(f,'}\n');fclose(f);
% Old FET XY and proposed new locations, independent of original populated PCB.
old=[-24 20;-12 20;12 20;24 20;-6 -1;6 -1];
f=fopen('six-cell-fit.csv','w');fprintf(f,'switch,frozen_drain_x_mm,frozen_drain_y_mm,proposed_drain_x_mm,proposed_drain_y_mm,tile_xmin_mm,tile_ymin_mm,tile_xmax_mm,tile_ymax_mm,min_radial_edge_margin_mm\n');
box=zeros(6,4);for j=1:6;box(j,:)=cy+[x0(j,:) x0(j,:)];a=box(j,:);rx=max(abs(a([1 3])));ry=max(abs(a([2 4])));mm=69-hypot(rx,ry);assert(mm>0);fprintf(f,'Q%d,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.3f\n',j,old(j,:),q(j,:),a,mm);end;fclose(f);
% Candidate carrier reservations: 3 x drain current shunt, 3 x fast comparator, 1 aggregate block.
cent=[-34 47;-17.8 48.5;9 47;25 48.5;-9 -24.0;6.0 -26.0;44 -8];sz=[9.5 6;11 10;9.5 6;11 10;9.5 6;11 10;25 20];reserve=[cent-sz/2 cent+sz/2];allb=[box;reserve];minsep=inf;minrim=inf;
for i=1:size(allb,1);a=allb(i,:);minrim=min(minrim,69-hypot(max(abs(a([1 3]))),max(abs(a([2 4])))));for j=i+1:size(allb,1);c=allb(j,:);dx=max([0 c(1)-a(3) a(1)-c(3)]);dy=max([0 c(2)-a(4) a(2)-c(4)]);sep=hypot(dx,dy);assert(sep>0);minsep=min(minsep,sep);end;end
f=fopen('mechanical/six_tiles.assembly','w');fprintf(f,'runmat 0.7\nstd 1\nassembly six_tiles {\n');for j=1:6;occ(f,'assembly','gate_tile_assy',sprintf('gate_Q%d',j),[x0(j,:) 0 0]);end;fprintf(f,'}\n');fclose(f);
f=fopen('six-fit.txt','w');fprintf(f,'Tile alone 14.500 x 28.400 mm; F.Cu = +0.84, body envelopes z [-2.29,+3.54] mm. Logic/rail wire tails, device legs, solder, mounting support and harness are outside the nominal assembly model.\n');fprintf(f,'Six tile rectangles and 7 independent carrier reserve rectangles: minimum spacing %.3f mm, minimum radial margin inside diameter 138 mm %.3f mm.\n',minsep,minrim);fprintf(f,'At the frozen six switch positions the adjacent U/V/W tile rectangles overlap by 2.50 mm. The independent re-spaced candidate requires a new carrier/plate/clamp layout.\n');fclose(f);
% Scaled combined floor plan (all dimensions in mm; FET G/D/S along X).
f=fopen('six-cell-floorplan.svg','w');fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="900" height="700"><rect width="900" height="700" fill="white"/><style>text{font-family:Arial,sans-serif;fill:#12313c}</style><text x="28" y="38" font-size="25" font-weight="bold">Six independent gate tiles on a proposed Ø138 mm carrier</text><text x="28" y="66" font-size="16">Top view of the reserved rectangles. Copper, bus bar, plate, harness and host supervision remain carrier design work.</text>');
scale=4.05;ox=343;oy=379;fprintf(f,'<circle cx="%g" cy="%g" r="%g" fill="#f2f5ef" stroke="#356343" stroke-width="2"/>',ox,oy,scale*69);
for i=1:size(allb,1);a=allb(i,:);if i<=6;col='#b5dbe2';label=sprintf('Q%d',i);else;col='#f7dbab';n={'ShU','CmpU','ShV','CmpV','ShW','CmpW','Fault I/O'};label=n{i-6};end;x=ox+a(1)*scale;y=oy-a(4)*scale;ww=(a(3)-a(1))*scale;hh=(a(4)-a(2))*scale;fprintf(f,'<rect x="%.2f" y="%.2f" width="%.2f" height="%.2f" fill="%s" stroke="#45616b"/><text x="%.2f" y="%.2f" font-size="11" text-anchor="middle">%s</text>',x,y,ww,hh,col,x+ww/2,y+hh/2,label);end
fprintf(f,'<text x="640" y="137" font-size="18" font-weight="bold">Reserved areas</text><text x="640" y="169" font-size="15">Blue: 14.5 × 28.4 gate tile</text><text x="640" y="202" font-size="15">Sh: 9.5 × 6 current shunt</text><text x="640" y="235" font-size="15">Cmp: 11 × 10 comparator</text><text x="640" y="268" font-size="15">Fault I/O: 25 × 20</text><text x="640" y="315" font-size="15">Envelope fit only.</text><text x="640" y="342" font-size="15">Ground prototype study.</text></svg>');fclose(f);
function occ(f,kind,id,name,p)
 fprintf(f,' use %s %s as %s { placement = { placement = offset, offset = { translation = [%.4f mm,%.4f mm,%.4f mm], rotation = { rotation=axis_angle,axis=[0,0,1],angle=%.4f deg } } } }\n',kind,id,name,p);
end
function part(id,a,h,col,holes)
 f=fopen(['mechanical/' id '.part'],'w');fprintf(f,'runmat 0.7\nstd 1\npart %s { sketch s on origin.xy {\n',id);p=[a(1:2);a(3) a(2);a(3:4);a(1) a(4);a(1:2)];for j=1:4;fprintf(f,' e%d=line(start=[%.4f mm,%.4f mm],end=[%.4f mm,%.4f mm])\n',j,p(j,:),p(j+1,:));end;for j=1:size(holes,1);fprintf(f,' h%d=circle(center=[%.4f mm,%.4f mm],radius=%.4f mm)\n',j,holes(j,:));end;fprintf(f,' }\n feature b=extrude(profile=sketch.s,distance=%.4f mm,mode=new)\n output %s={body=feature.b.body,color="%s"}\n}\n',h,id,col);fclose(f);
end
