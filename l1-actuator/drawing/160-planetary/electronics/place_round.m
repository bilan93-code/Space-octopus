% Place each original pad-mapped footprint on a circular substrate.
source=fileread('../../../controller/controller.circuit.layout');
rows=regexp(source,'(?m)^    footprint ([A-Za-z0-9_]+) = \{ package = "?([^",]+)"?, at = \[([-0-9.]+), ([-0-9.]+)\]([^\n]*)','tokens');
n=numel(rows); assert(n==156); nl=sprintf('\n');
ref=cell(n,1);pkg=cell(n,1);tail=cell(n,1);
go=zeros(n,2);xy=zeros(n,2);ext=zeros(n,4);side=zeros(n,1);ang=zeros(n,1);prio=zeros(n,1);
qxy=[-24 20;-12 20;12 20;24 20;-6 -1;6 -1]; bridge=[-18 20;18 20;0 -1];
mount=[63*cosd((0:60:300)') 63*sind((0:60:300)')];
boss=[qxy(:,1) qxy(:,2)+7.5];
for i=1:n
    r=rows{i};ref{i}=char(r{1});pkg{i}=char(r{2});tail{i}=char(r{5});x=str2double(r{3});y=str2double(r{4});h=ref{i};p=pkg{i};
    if strcmp(h,'BR_R26')
        tail{i}=' value = "13.3 kΩ", pads = { "1" = BR_REF, "2" = BR_TRIP }, properties = { "param:resistance" = "13.3 kΩ" } }';
        tail{i}=[',',tail{i}];
    end
    a=regexp(tail{i},'rotation = ([-0-9.]+)','tokens','once');if ~isempty(a);ang(i)=str2double(a{1});end
    side(i)=contains(tail{i},'side = bottom');
    [b,rank]=courtyard(p,ang(i));
    ext(i,:)=b;prio(i)=rank;
    if startsWith(h,'BR_');go(i,:)=[(x-66)*0.82,(y-38)*0.59-34];
    else;go(i,:)=[(x-74)*0.69,(y-118)*0.62+10];end
    t=regexp(h,'^Q([1-6])$','tokens','once');
    if ~isempty(t);k=str2double(t{1});go(i,:)=qxy(k,:);prio(i)=0;end
    t=regexp(h,'^RGS([1-6])$','tokens','once');
    if ~isempty(t);k=str2double(t{1});go(i,:)=qxy(k,:)+[0 3.1];prio(i)=0;end
    t=regexp(h,'^RG([1-6])$','tokens','once');
    if ~isempty(t);k=str2double(t{1});go(i,:)=qxy(k,:)+[-2.54 -4.5];prio(i)=0;end
    t=regexp(h,'^RS([1-3])$','tokens','once');
    if ~isempty(t);k=str2double(t{1});go(i,:)=qxy(2*k,:)+[2.54 -9];if k==1;go(i,2)=go(i,2)+3;end;prio(i)=0;end
    if any(strcmp(h,{'C13','C14','C15'}));k=str2double(h(2:end))-12;go(i,:)=qxy(2*k-1,:)+[0 -10];prio(i)=0;end
    if strcmp(h,'U1');go(i,:)=[0 13];prio(i)=0;end
    if strcmp(h,'C1');go(i,:)=[6 11];end
    if strcmp(h,'C2');go(i,:)=[6 15];end
    if strcmp(h,'C3');go(i,:)=[3 7];end
    if strcmp(h,'C4');go(i,:)=[0 7];end
    if strcmp(h,'C5');go(i,:)=[-6 13];end
    if strcmp(h,'C6');go(i,:)=[8 10];end
    if startsWith(h,'J')
        targets=[-49 14;-51 -7;-29 43;0 51;29 43;45 -9;27 -3;44 -18;43 -22;40 -13];
        k=str2double(h(2:end));go(i,:)=targets(k,:); 
    end
    if startsWith(h,'CB');targ=[-43 33;1 34;45 24];go(i,:)=targ(str2double(h(3:end)),:);end
end
% One-millimetre XY occupancy grid. Margin is conservative at rectangle edges.
S=145;off=73; ft=zeros(S);bk=zeros(S);
for j=1:6
    ft=occupy(ft,mount(j,1),mount(j,2),[-4.7 -4.7 4.7 4.7],off); 
    ft=occupy(ft,boss(j,1),boss(j,2),[-3.4 -3.4 3.4 3.4],off);
end
bk=ft;
for j=1:3
    ft=occupy(ft,bridge(j,1),bridge(j,2),[-11.3 3.52 11.3 10],off);
end
[cx,cy]=meshgrid(-65:65,-65:65);cx=cx(:);cy=cy(:);
[~,order]=sort(prio);
for k=1:n
    i=order(k); b=ext(i,:);x=go(i,1);y=go(i,2); masks=ft;if side(i);masks=bk;end
    if prio(i)>0
        acc=zeros(S+1);acc(2:end,2:end)=cumsum(cumsum(masks,1),2);
        loX=max(1,min(S,ceil(cx+b(1)-0.25)+off));hiX=max(1,min(S,floor(cx+b(3)+0.25)+off));
        loY=max(1,min(S,ceil(cy+b(2)-0.25)+off));hiY=max(1,min(S,floor(cy+b(4)+0.25)+off));
        counts=acc(sub2ind(size(acc),hiY+1,hiX+1))-acc(sub2ind(size(acc),loY,hiX+1))-acc(sub2ind(size(acc),hiY+1,loX))+acc(sub2ind(size(acc),loY,loX));
        rx=max(abs(cx+b(1)),abs(cx+b(3)));ry=max(abs(cy+b(2)),abs(cy+b(4)));
        ok=(counts==0)&(rx.^2+ry.^2 <=67.8^2);
        score=(cx-x).^2+(cy-y).^2+1e8*(~ok);[v,j]=min(score);assert(v<1e8);
        x=cx(j);y=cy(j);
    end
    xy(i,:)=[x,y];masks=occupy(masks,x,y,b,off);
    if side(i);bk=masks;else;ft=masks;end
end
% Fitted between Q2 courtyard and the phase-W thermal support cutout.
xy(strcmp(ref,'RS1'),2)=13.3;
% Keep the western U1 fan-out row clear of C3.
xy(strcmp(ref,'C3'),1)=-6;
% Back-face VM bypass next to the driver, outside its insulated contact shoe.
i=find(strcmp(ref,'C6'),1);xy(i,:)=[7.5 11.5];ang(i)=180;side(i)=true;
tail{i}=regexprep(tail{i},'rotation = [-0-9.]+','rotation = 180, side = bottom');
% Isolate each shunt's current-sense pickup from its high-current connection.
sense_ref={'RK1P','RK1N','RK2P','RK2N','RK3P','RK3N'};
sense_pose=[-12.46 15.405 270;-13.21 11.945 180;22.79 12.855 180;23.54 9.645 90;12.29 -8.395 0;11.54 -11.605 90];
for j=1:6
  i=find(strcmp(ref,sense_ref{j}),1);
  xy(i,:)=sense_pose(j,1:2);ang(i)=sense_pose(j,3);
  tail{i}=regexprep(tail{i},'rotation = [-0-9.]+',sprintf('rotation = %g',ang(i)));
end
f=fopen('placement.tsv','w');fprintf(f,'ref\tpackage\tx_mm\ty_mm\trotation_deg\tside\n');
for i=1:n
    face='top';if side(i);face='bottom';end
    fprintf(f,'%s\t%s\t%.3f\t%.3f\t%g\t%s\n',ref{i},pkg{i},xy(i,1),xy(i,2),ang(i),face);
end
fclose(f);
% Preserve the full logical pad assignments, libraries and six-layer stack.
header=regexp(source,'(?s)^.*?\n    outline = ','match','once');header=char(header);
net=regexp(source,'(?m)^    net ([A-Za-z0-9_]+)','tokens');
lim=char(regexp(source,'(?m)^    limits = [^\n]+','match','once'));
f=fopen('placement-only.layout','w');fprintf(f,'%s%s\n%s\n',header,polygon(0,0,69,240),lim);
for j=1:numel(net);v=net{j};fprintf(f,'    net %s\n',char(v{1}));end
for i=1:n
    orig=rows{i}; raw=char(orig{2});q='';if contains(raw,'PinHeader')||startsWith(raw,'TSSOP');q='"';end
    fprintf(f,'    footprint %s = { package = %s%s%s, at = [%.5f, %.5f]%s\n',ref{i},q,raw,q,xy(i,1),xy(i,2),tail{i});
end
packs=regexp(source,'(?ms)^(    package .*?^    \})','tokens');assert(numel(packs)==30);
for j=1:numel(packs);v=packs{j};fprintf(f,'%s\n',char(v{1}));end
for j=1:12
    if j<=6;c=mount(j,:);r=1.6;keep=4.35;else;c=boss(j-6,:);r=2.7;keep=3.45;end
    fprintf(f,'    cutout = %s\n',polygon(c(1),c(2),r,64));
    fprintf(f,'    keepout mechanics_%d = { layers = [F.Cu, In1.Cu, In2.Cu, In3.Cu, In4.Cu, B.Cu], tracks = true, vias = true, pours = true, outline = %s }\n',j,polygon(c(1),c(2),keep,64));
end
fprintf(f,'}\n');fclose(f);
fprintf('156 components placed on diameter 138, plate diameter 142.\n');
function m=occupy(m,x,y,b,o)
    lx=max(1,ceil(x+b(1)-0.45)+o);hx=min(size(m,2),floor(x+b(3)+0.45)+o);
    ly=max(1,ceil(y+b(2)-0.45)+o);hy=min(size(m,1),floor(y+b(4)+0.45)+o);
    if lx<=hx && ly<=hy;m(ly:hy,lx:hx)=1;end
end
function s=polygon(x,y,r,n)
    pts=cell(1,n);for i=1:n;a=2*pi*(i-1)/n;pts{i}=sprintf('[%.5f, %.5f]',x+r*cos(a),y+r*sin(a));end
    s=['[',char(strjoin(pts,', ')),']'];
end
function [b,rank]=courtyard(p,rot)
    rank=80;cx=0;cy=0;
    if contains(p,'0805');w=3.6;h=2.1;
    elseif contains(p,'0603');w=2.9;h=1.8;
    elseif contains(p,'1210');w=5.1;h=3.6;
    elseif contains(p,'2512');w=7.9;h=4.2;
    elseif contains(p,'TO220');w=11.3;h=6.8;rank=12;if strcmp(p,'TO220');w=13.0;h=8.4;end
    elseif strcmp(p,'REDCUBE7460307');w=18;h=18;rank=1;
    elseif contains(p,'RADIAL16');w=17.2;h=17.2;rank=2;
    elseif startsWith(p,'PinHeader');r=regexp(p,'PinHeader_([0-9]+)x([0-9]+)','tokens','once');w=str2double(r{1})*2.54+.7;h=str2double(r{2})*2.54+.7;rank=5;
    elseif strcmp(p,'KK2');w=8.76;h=8.2;cx=1.98;rank=9;
    elseif startsWith(p,'H');u=str2double(p(2:end));w=(u-1)*2.54+3.1;h=3.1;cx=(u-1)*1.27;rank=14;
    elseif strcmp(p,'DO201');w=18.2;h=6.2;rank=12;
    elseif contains(p,'DIP');w=10;h=20.2;if strcmp(p,'DIP8');h=11.2;end;rank=8;
    elseif startsWith(p,'TSSOP');w=7.4;h=5.9;rank=20;
    elseif contains(p,'SMB');w=7.64;h=4.5;rank=20;
    elseif startsWith(p,'WQFN');w=7;h=7;rank=3;
    elseif strcmp(p,'SO8');w=7.6;h=5.7;rank=20;
    elseif strcmp(p,'VOM4');w=8.3;h=5.4;rank=22;
    else;w=4;h=3.4;rank=35;
    end
    xx=cx*cosd(rot)-cy*sind(rot);yy=cx*sind(rot)+cy*cosd(rot);
    hx=.5*(abs(w*cosd(rot))+abs(h*sind(rot)));hy=.5*(abs(w*sind(rot))+abs(h*cosd(rot)));
    b=[xx-hx yy-hy xx+hx yy+hy];
end
