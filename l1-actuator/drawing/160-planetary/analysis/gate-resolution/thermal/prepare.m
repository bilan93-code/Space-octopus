% Extract unchanged coupled geometry and five base operating states.
load('sheet.mat');mode=[1 1 2 2 0];normal=[1 0 1 0 0];q0=zeros(49,5);b0=q0;cp=zeros(3,5);
for k=1:5
 [~,~,~,G,q,b,cap,rc]=round_point(d,9,mode(k),0,45,1,zeros(6,2),normal(k),12000,0);
 q0(:,k)=q;b0(:,k)=b;cp(:,k)=cap;
end
H=d.H;Hb=H(1:d.nb,:)*d.Kport;Hp=H(d.nb+1:end-1,:)*d.Kport;gx=d.x;gy=d.y;
placed=isfield(d,'ginj');
if placed;gi=d.ginj;ba=d.badd;pa=d.padd;shs=d.shsample;else;gi=zeros(30,3);ba=zeros(size(Hb,1),3);pa=zeros(size(Hp,1),3);shs=zeros(3,size(Hp,1));end
save('kernel.mat','G','q0','b0','cp','rc','Hb','Hp','gx','gy','placed','gi','ba','pa','shs');
