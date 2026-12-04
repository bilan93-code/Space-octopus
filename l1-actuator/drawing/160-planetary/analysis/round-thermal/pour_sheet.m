function mm=pour_sheet(X,Y,h)
% Routing snapshot stores the eight native requested pour outlines. The
% final filled polygons after clearance removal may have different necks.
raw=fileread('broad-copper.txt');
rows=regexp(raw,'(?m)^    pour [^\n]*?layers = \[([^\]]+)\], outline = \[(.*?)\], priority','tokens');
assert(numel(rows)==8);
mm=.006*ones(size(X)); % remaining continuous-equivalent contribution of narrow traces
for j=1:length(rows)
    a=rows{j};layers=char(a{1});coords=char(a{2});
    t=regexp(coords,'\[\s*([-0-9.]+),\s*([-0-9.]+)\s*\]','tokens');
    nv=numel(t);assert(nv>=3);
    vx=zeros(nv,1);vy=vx;
    for k=1:nv;v=t{k};vx(k)=str2double(v{1});vy(k)=str2double(v{2});end
    thickness=0;
    for n={'F.Cu','B.Cu'};if contains(layers,n{1});thickness=thickness+.070;end;end
    for n={'In1.Cu','In2.Cu','In3.Cu','In4.Cu'};if contains(layers,n{1});thickness=thickness+.035;end;end
    assert(thickness>0);
    c=zeros(size(X));
    for ds=[-.25 .25]*h;for dt=[-.25 .25]*h
        x=X+ds;y=Y+dt;inside=false(size(X));last=nv;
        for i=1:nv
            if vy(i)~=vy(last)
                cross=((vy(i)>y)~=(vy(last)>y)) & (x<(vx(last)-vx(i))*(y-vy(i))/(vy(last)-vy(i))+vx(i));
                inside=xor(inside,cross);
            end
            last=i;
        end
        c=c+inside/4;
    end;end
    mm=mm+.60*thickness*c; % estimated connectivity after clearances
end
end
