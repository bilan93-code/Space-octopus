function audit_pressfit(layout_file)
s=fileread(layout_file);
w=package(s,'REDCUBE7460307');pts=regexp(w,'number = "(\d+)", shape = circle, size = \[([\d.]+), ([\d.]+)\], at = \[([-\d.]+), ([-\d.]+)\], layers = through, drill = ([\d.]+)','tokens');assert(numel(pts)==8);
offset=zeros(8,2);
for j=1:8
 v=pts{j};id=str2double(v{1});offset(id,:)=[str2double(v{4}),str2double(v{5})];
 assert(abs(str2double(v{2})-2.20)<1e-8 && abs(str2double(v{3})-2.20)<1e-8 && abs(str2double(v{6})-1.475)<1e-8);
end
assert(max(abs(sort(offset(:,1))'-[-3.81,-3.81,-1.27,-1.27,1.27,1.27,3.81,3.81]))<1e-8);
assert(sum(abs(offset(:,2)-3.81)<1e-8)==4 && sum(abs(offset(:,2)+3.81)<1e-8)==4);
packs=regexp(s,'(?ms)^    package "?([^" =]+)"? = (\{.*?^    \})','tokens');labels={};b=zeros(numel(packs),4);cir=zeros(numel(packs),1);
for j=1:numel(packs)
 v=packs{j}; labels{j}=char(v{1});p=char(v{2}); rec=regexp(p,'courtyard = rect\(\[([-\d.]+), ([-\d.]+)\], \[([-\d.]+), ([-\d.]+)\]\)','tokens','once');
 if ~isempty(rec);b(j,:)=[str2double(rec{1}) str2double(rec{2}) str2double(rec{3}) str2double(rec{4})];cir(j)=0;
 else;radius=regexp(p,'courtyard = polygon\(\[\[([\d.]+), 0\]','tokens','once');assert(~isempty(radius));cir(j)=str2double(radius{1});b(j,:)=[0,0,0,0];end
end
place=regexp(s,'(?m)^    footprint (\w+) = \{ package = "?([^", ]+)"?, at = \[([-\d.]+), ([-\d.]+)\]([^\n]*)','tokens');n=numel(place);assert(n==156);
refs={};bounds=zeros(n,4);cen=zeros(n,2);r=zeros(n,1);rot=zeros(n,1);
for j=1:n
 v=place{j};refs{j}=char(v{1});ip=find(strcmp(labels,v{2}),1);
 cen(j,:)=[str2double(v{3}) str2double(v{4})]; a=regexp(char(v{5}),'rotation = ([-\d.]+)','tokens','once');if ~isempty(a);rot(j)=str2double(a{1});end
 assert(mod(rot(j),90)==0);p=b(ip,:);bx=[p(1) p(3) p(1) p(3)];by=[p(2) p(2) p(4) p(4)];
 if contains(v{5},'side = bottom');bx=-bx;end
 xx=cen(j,1)+bx*cosd(rot(j))-by*sind(rot(j));yy=cen(j,2)+bx*sind(rot(j))+by*cosd(rot(j));
 bounds(j,:)=[min(xx),min(yy),max(xx),max(yy)];r(j)=cir(ip);
end
edge=Inf;neighbor=Inf;cut=Inf;limiting='';cuts=regexp(s,'(?m)^    cutout = \[([^\n]+)','tokens');assert(numel(cuts)==12);cc=zeros(12,2);rr=zeros(12,1);
for j=1:12
 v=cuts{j}; p=regexp(v{1},'\[([-\d.]+), ([-\d.]+)\]','tokens'); a=p{1};z=p{1+numel(p)/2};cc(j,:)=([str2double(a{1}) str2double(a{2})]+[str2double(z{1}) str2double(z{2})])/2;rr(j)=norm([str2double(a{1}) str2double(a{2})]-cc(j,:));
end
for j=1:5
 id=find(strcmp(refs,sprintf('J%d',j)),1);p=offset*[cosd(rot(id)) sind(rot(id));-sind(rot(id)) cosd(rot(id))]+cen(id,:);
 for k=1:8
   x=p(k,1);y=p(k,2); % distance from the finished hole WALL to the conservative component courtyard
   dx=max(max(bounds(:,1)-x,x-bounds(:,3)),0);dy=max(max(bounds(:,2)-y,y-bounds(:,4)),0);
   d=hypot(dx,dy);ii=find(r>0);d(ii)=hypot(cen(ii,1)-x,cen(ii,2)-y)-r(ii);d(id)=inf;
   [md,ii]=min(d); md=md-1.475/2;if md<neighbor;neighbor=md;limiting=sprintf('J%d.%d to %s',j,k,char(refs{ii}));end
   % Native outer ring has 240 chords. Inscribed radius gives a conservative edge lower bound.
   edge=min(edge,69*cos(pi/240)-hypot(x,y)-1.475/2);cut=min(cut,min(hypot(cc(:,1)-x,cc(:,2)-y)-rr)-1.475/2);
 end
end
fprintf('40 finished press-fit holes, 1.475 mm nominal, 2.20 mm copper lands and 0.3625 mm nominal radial annulus. Minimum wall-to-courtyard %.3f mm (%s), wall-to-profile >=%.3f mm, wall-to-cutout %.3f mm; Wurth minimum 3.0 mm.\n',neighbor,limiting,edge,cut);assert(min([edge,neighbor,cut])>=3);
end
function q=package(s,n)
 v=regexp(s,['(?ms)^    package ' n ' = (\{.*?^    \})'],'tokens','once');assert(~isempty(v));q=char(v{1});
end
