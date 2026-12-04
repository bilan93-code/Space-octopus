% Conservative cold sensitivity for the respaced carrier with the baseline
% tab interfaces. Hold all hot-source heat fixed, then increase cap losses.
g=load('kernel.mat');l=load('loads.mat');s=l.scenario;qq=l.QQ;bb=l.BB;ee=l.EE;ss=l.SS;cc=l.CC;
R=g.G;hb=g.Hb;gi=g.gi;ba=g.ba;rr=g.rc;p=19+(1:30);n=180;r=zeros(0,8);
for sim=1:size(s,1)
 if s(sim,4)==5
    jj=(sim-1)*n+(1:n);Q=qq(:,jj);b=bb(:,sim);E=ee(:,jj);sh=ss(:,jj);cap=cc(:,sim);
    Q(p(27:29),:)=Q(p(27:29),:)-sh;Q(p,:)=Q(p,:)+gi*sh;Q(7:12,:)=Q(7:12,:)+E;
    M=R-diag(b);Z=M\eye(49);U=Z*(Q+20*repmat(b,1,n));T=45+U;board=45+hb*U(p,:)+ba*sh;
    dcap=(.18/.06-1)*cap;dT=Z(:,p(24:26))*dcap;
    tc=T(p(24:26),:)-65+repmat(dT(p(24:26))+rr*(cap+dcap),1,n);
    bc=board-65+repmat(hb*dT(p),1,n);wc=T(1:3,:)-65+repmat(dT(1:3),1,n);
    r(end+1,:)=[s(sim,:) max(tc(:)) max(bc(:)) max(wc(:)) max(dT)];
 end
end
writematrix(r,'cold.csv');
