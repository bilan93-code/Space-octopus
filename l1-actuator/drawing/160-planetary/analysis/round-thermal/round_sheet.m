function d=round_sheet(h,case_id,artwork_mm)
% Port response of coupled PCB and aluminium plate finite-volume discs.
% q at a port is spread by its normalized footprint; port T is the
% corresponding energy-conjugate spatial average. Zero-rise sink reference.
layout=fileread('../../electronics/controller.circuit.layout');
refs={'Q1','Q2','Q3','Q4','Q5','Q6','RS1','RS2','RS3','U1', ...
      'J1','J2','J3','J4','J5','BR_Q1','BR_Q2','BR_RS1','BR_U1','BR_U8', ...
      'U2','U3','J7','CB1','CB2','CB3'};
xy=zeros(numel(refs),2);
for k=1:numel(refs)
    r=regexp(layout,['footprint ' refs{k} ' = \{[^\n]*?at = \[([^\]]+)\]'],'tokens','once');
    assert(~isempty(r));xy(k,:)=sscanf(r{1},'%f, %f')';
end
% Case 1 targets. Case 2 is bare FR4 under shoes, case 3 is the joint
% contact/copper/electrical adverse case. Case 4 loses its backside shoes.
effective_copper=[0.050 0.050 0.025 0.050 0.050 0.050 0.050 0.050 0.050]; % mm continuous-equivalent
shoeG=[.10 .10 .10 .17 .075]; mountG=.12;
if case_id==2;shoeG=.25/0.0018*[35 35 35 64 28]*1e-6;end
if case_id==3;shoeG=0.65*shoeG;mountG=.08;end
if case_id==4;shoeG=zeros(1,5);end
if case_id==7 || case_id==8;shoeG=route_shoes();end
x=-72:h:72; [X,Y]=meshgrid(x,x); radial=sqrt(X.^2+Y.^2);
ib=find(radial<=69); ip=find(radial<=71); nb=numel(ib); nt=nb+numel(ip)+1;
db=zeros(size(X));dp=db;db(ib)=1:nb;dp(ip)=nb+1:nt-1;
film=effective_copper(case_id)*ones(size(X));
if nargin>=3
    assert(all(size(artwork_mm)==size(X)));film=artwork_mm;
elseif case_id>=8
    film=pour_sheet(X,Y,h);
end
mount=[63*cosd((0:60:300)') 63*sind((0:60:300)')];post=xy(1:6,:)+[zeros(6,1) 7.5*ones(6,1)];
% Subcell angular/area sampling reduces grid alignment artifacts for sites.
% Open holes and surrounding no-copper annuli reduce the local in-plane sheet.
keep=zeros(size(X));void=keep;
for k=1:12
    rr=3.45;rd=2.7;
    if k<=6; p=mount(k,:);rr=4.35;rd=1.6;else;p=post(k-6,:);end
    keep=max(keep,coverage(X,Y,h,p,rr,rr,1));void=max(void,coverage(X,Y,h,p,rd,rd,1));
end
metal=film.*(1-.98*keep);if nargin>=3;metal=film;end % artwork contains all copper clearances
gm=0.25*.0018*(1-.98*void)+390*.001*metal;
% Sheet face conductances between adjacent finite volume centers. For a
% square grid the face width/center distance is one. No exterior heat flux.
[i1,j1,g1]=faces(db,gm);[i2,j2,g2]=faces(dp,160*.005*ones(size(X)));
ii=[i1;i2];jj=[j1;j2];g=[g1;g2];
contacts=zeros(size(X));
for k=1:6
    w=coverage(X,Y,h,mount(k,:),4.5,4.5,1)-coverage(X,Y,h,mount(k,:),1.6,1.6,1);
    w=max(0,w).*(db>0);contacts=contacts+mountG*w/sum(w(:));
end
shoe_index=[7 8 9 10 18]; sw=[5 5 5 8 7]; sh=[7 7 7 8 4];
for k=1:5
    w=coverage(X,Y,h,xy(shoe_index(k),:),sw(k)/2,sh(k)/2,0).*(db>0);
    contacts=contacts+shoeG(k)*w/sum(w(:));
end
if case_id==6 || case_id==9
    % Proposed six new insulated backside sites on the existing board:
    % U2, U3, BR_U8 (7x7), CB1..3 (8x8, PCB side). No can-clamp credit.
    ix=[21 22 20 24 25 26]; width=[7 7 7 8 8 8];
    for k=1:6
        w=coverage(X,Y,h,xy(ix(k),:),width(k)/2,width(k)/2,0).*(db>0);
        contacts=contacts+.10*w/sum(w(:));
    end
end
tt=find(contacts>0);ii=[ii;db(tt)];jj=[jj;dp(tt)];g=[g;contacts(tt)];
% Native 69 mm ID-radius flange touches the 71 mm OD-radius plate at its
% 2 mm wide rim. The separate common flange node connects to spacecraft.
outer=coverage(X,Y,h,[0 0],71,71,1)-coverage(X,Y,h,[0 0],69,69,1);
outer=max(0,outer).*(dp>0);outer=outer/sum(outer(:));
rimR=.18;if case_id==3;rimR=.35;end
at=find(outer>0);ii=[ii;dp(at)];jj=[jj;nt*ones(numel(at),1)];g=[g;outer(at)/rimR];
rs=[.10 .10 .20 .10 .10 .10 .10 .10 .10];gout=zeros(nt,1);gout(nt)=1/rs(case_id);
K=sparse([ii;jj;ii;jj;(1:nt)'],[ii;jj;jj;ii;(1:nt)'],[g;g;-g;-g;gout],nt,nt);
% 26 sheet ports, three pair-of-post metal access points, housing flange.
W=zeros(nt,30);
sig=[2.5*ones(1,6) 2*ones(1,3) 2.2 4.5*ones(1,5) 2.8 2.8 2 2.5 2.5 2.5 2.5 4 5 5 5];
for k=1:26
    w=exp(-0.5*((X(ib)-xy(k,1)).^2+(Y(ib)-xy(k,2)).^2)/sig(k)^2);
    w=w.*(1-void(ib)); W(1:nb,k)=w/sum(w);
end
for k=1:3
    w=zeros(size(X));
    for j=[2*k-1 2*k]
        v=coverage(X,Y,h,post(j,:),2.3,2.3,1);w=w+v/sum(v(:))/2;
    end
    W(nb+1:nt-1,26+k)=w(ip);
end
% Motor/gear shell and conversion feed the common structure; only the PCB
% and its rails discharge into the removable electronics plate proper.
W(nt,30)=1;
H=K\W; Z=W'*H;
e1=max(max(abs(K*H-W)));e2=max(abs(gout'*H-ones(1,30)));
assert(e1<1e-7 && e2<1e-6 && max(max(abs(Z-Z')))<1e-6);
d.Kport=Z\eye(30);d.Z=Z;d.H=H;d.nb=nb;d.nt=nt;d.h=h;d.x=X(ib);d.y=Y(ib);
d.gout=gout;d.px=X(ip);d.py=Y(ip);d.port_error=e1;d.conservation=e2;
d.cufilm=film(ib);
end

function [ii,jj,g]=faces(ids,k)
a=ids(:,1:end-1);b=ids(:,2:end);u=k(:,1:end-1);v=k(:,2:end);
m=(a>0)&(b>0);i1=a(m);j1=b(m);g1=2*u(m).*v(m)./(u(m)+v(m));
a=ids(1:end-1,:);b=ids(2:end,:);u=k(1:end-1,:);v=k(2:end,:);
m=(a>0)&(b>0);ii=[i1;a(m)];jj=[j1;b(m)];g=[g1;2*u(m).*v(m)./(u(m)+v(m))];
end
function w=coverage(X,Y,h,p,a,b,disc)
w=zeros(size(X));s=((-2:2)/5)*h;
for dx=s;for dy=s
    xx=(X+dx-p(1))/a;yy=(Y+dy-p(2))/b;
    if disc;w=w+(xx.^2+yy.^2<=1);else;w=w+(abs(xx)<=1 & abs(yy)<=1);end
end;end
w=w/25;
end
