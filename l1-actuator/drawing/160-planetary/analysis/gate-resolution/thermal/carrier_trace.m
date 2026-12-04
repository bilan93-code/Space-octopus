% Replace the earlier allocated 85C copper losses at all 11 sites with
% actual measured-in-artwork 85C phase forward + terminal resistance.
% To test source location, all forward heat goes to the harder device's
% copper footprint (route spans the physical half bridge); branch to J3..5.
g=load('kernel.mat');z=load('loads.mat');sc=z.scenario;src=readmatrix('rpaths.csv');p=19+(1:30);path=p([1:6 11:15]);R=g.G;n=180;a=0:2:358;kcu=.00393;out=zeros(0,23);
for l=1:3
 for j=1:2
  x=zeros(49,1);x(6+2*l-2+j)=1;x(16+l)=-1;R=R+(1/2.5-1/4.5)*(x*x');
 end
 x=zeros(49,1);x(16+l)=1;x(p(26+l))=-1;R=R+(1/1.5-1/2.2)*(x*x');
end
for i=1:size(sc,1)
 mode=sc(i,1);guard=sc(i,3);cfg=sc(i,4);
 if sc(i,2)==12000 && cfg==8 && guard>=2
  jj=(i-1)*n+(1:n);q=z.QQ(:,jj);h=z.SS(:,jj);b=z.BB(:,i);heat=z.EE(:,jj);pk=z.MM(i,2);pp=z.MM(i,3);old85=sum(q(path,:)+60*repmat(b(path),1,n),1);
  q(p(27:29),:)=q(p(27:29),:)-h;q(p,:)=q(p,:)+g.gi*h;q(7:12,:)=q(7:12,:)+heat;
  ph=pk*cosd([0;-120;120]+a);mag=min(pk,abs(ph)+2*pk*sind(.5));ms=mag.^2+(pp/2)^2;
  if mode>2;ms=(pk^2/2+(pp/2)^2)*ones(3,n);end
  forward=ms.*repmat(src(:,1)*1e-3,1,n);terminal=ms.*repmat(src(:,2)*1e-3,1,n);route85=sum(forward+terminal,1);
  for sink=[45 43]
   M=R-diag(b);U=M\(q+(sink-25)*repmat(b,1,n));B0=sink+g.Hb*U(p,:)+g.ba*h;T0=sink+U;
   heat=q;heat(path,:)=0;b2=b;b2(path)=0;
   for j=1:3
    ids=p([2*j-1 2*j]);share=double(z.EE(2*j-1,jj)>=z.EE(2*j,jj));
    pu=forward(j,:)/(1+60*kcu);
    heat(ids(1),:)=pu.*share;heat(ids(2),:)=pu.*(1-share);heat(p(12+j),:)=terminal(j,:)/(1+60*kcu);
   end
   % Split old source from any independent shunt Green injection at path
   % ports. Positive TC overbound at the worst angle for each local node.
   add=g.gi*h;heat(path,:)=heat(path,:)+add([1:6 11:15],:);
   b2(path)=kcu*max(heat(path,:)-add([1:6 11:15],:),[],2);
   V=(R-diag(b2))\(heat+(sink-25)*repmat(b2,1,n));B1=sink+g.Hb*V(p,:)+g.ba*h;T1=sink+V;
   plate=sink+g.Hp*V(p,:)+g.pa*h;sh=[T1(13:15,:);g.shs*plate+8*h];c=z.CC(:,i);cap=T1(p(24:26),:)+repmat(g.rc*c,1,n);tile=max(T1(p(27:29),:),[],1)+115*z.MM(i,6);
   tmp=[max(max(T1(1:3,:))) max(T1(6,:)) max(max(T1(7:12,:))) max(sh(:)) max(T1(16,:)) max(cap(:)) max(B1(:)) max(tile)];spare=min([100 82 125 105 125 85 95 125]-2-tmp);
   power=heat+repmat(b2,1,n).*(T1-25);total=sum(power,1)-sum(g.gi*h,1)+sum(h,1);balance=max(abs((T1(p(30),:)-sink)/.10-total));assert(balance<1e-6);
   out(end+1,:)=[mode guard sink min(old85-route85) max(old85) max(route85) max(B0(:)) max(B1(:)) max(max(T0(7:12,:))) max(max(T1(7:12,:))) max(T0(6,:)) max(T1(6,:)) tmp max(total) max(plate(:)) spare];
  end
 end
end
writematrix(out,'routed-heat.csv');
