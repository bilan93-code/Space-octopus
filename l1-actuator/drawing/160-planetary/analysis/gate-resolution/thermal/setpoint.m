% Exact re-solve of the enhanced rail for nominal and adverse 12 kHz load,
% preserving temperature-dependent winding, switch, coil and copper losses.
g=load('kernel.mat');bnd=load('loads.mat');sc=bnd.scenario;at=readmatrix('study.csv');
p=19+(1:30);R=g.G;n=180;Tset=[45 43];rows=zeros(0,16);
for l=1:3
 for j=1:2
  x=zeros(49,1);x(6+2*l-2+j)=1;x(16+l)=-1;R=R+(1/2.5-1/4.5)*(x*x');
 end
 x=zeros(49,1);x(16+l)=1;x(p(26+l))=-1;R=R+(1/1.5-1/2.2)*(x*x');
end
for sim=1:size(sc,1)
 if sc(sim,2)==12000 && sc(sim,4)==8 && sc(sim,3)>=2
  jj=(sim-1)*n+(1:n);h=bnd.SS(:,jj);q=bnd.QQ(:,jj);q(p(27:29),:)=q(p(27:29),:)-h;q(p,:)=q(p,:)+g.gi*h;q(7:12,:)=q(7:12,:)+bnd.EE(:,jj);
  t=bnd.MM(sim,6);b=bnd.BB(:,sim);c=bnd.CC(:,sim);
  for s=Tset
   U=(R-diag(b))\(q+(s-25)*repmat(b,1,n));T=s+U;board=s+g.Hb*U(p,:)+g.ba*h;plate=s+g.Hp*U(p,:)+g.pa*h;
   shunt=[T(13:15,:);g.shs*plate+8*h];cap=T(p(24:26),:)+repmat(g.rc*c,1,n);tile=max(T(p(27:29),:),[],1)+115*t;
   heat=q+repmat(b,1,n).*(T-25);total=sum(heat,1)-sum(g.gi*h,1)+sum(h,1);delta=abs(R*U-heat);res=max(delta(:));balance=max(abs((T(p(30),:)-s)/.10-total));assert(res<1e-6 && balance<1e-6);
   temp=[max(max(T(1:3,:))) max(T(6,:)) max(max(T(7:12,:))) max(shunt(:)) max(T(16,:)) max(cap(:)) max(board(:)) max(tile)];margin=min([100 82 125 105 125 85 95 125]-2-temp);
   if s==45;assert(max(abs(temp-at(sim,15:22)))<2e-5);end
   rows(end+1,:)=[sc(sim,1) sc(sim,3) s temp max(total) max(plate(:)) margin res balance];
  end
 end
end
writematrix(rows,'setpoint.csv');
