% Compare interval and exact-sample all-angle thresholds by a batched passive
% fixed-point solve. Every converged column is checked against its own matrix.
load('sheet.mat');evt=readmatrix('event-energies.csv');H=d.H;Hb=H(1:d.nb,:)*d.Kport;
p=19+(1:30);ids=[1:3 6 7:12 13:15 16 p(24:26)];
lim=[100*ones(3,1);82;125*ones(6,1);105*ones(3,1);125;85*ones(3,1);95*ones(d.nb,1)]-2;
a=0:2:358;n=numel(a);cases=[12000 .75;12000 .65;20000 .75;20000 .65];v=zeros(4,8);sens=zeros(4*n,19);u=ones(n,1);out=zeros(4*n*6,12);bx=d.x;by=d.y;
for c=1:4
 fs=cases(c,1);eta=cases(c,2);pk=sqrt(2)*220/(160*eta*.2268);
 [~,~,~,se]=edge_inputs(eta,fs,0,evt);
 [~,~,~,G,q,b,cap,Rc]=round_point(d,9,1,0,45,1,se,double(eta>.7),fs);
 Z=G\eye(49);O=[Z(ids,:);Hb*Z(p,:)];
 for bound=0
 ph=pk*cosd([0;-120;120]+a);delta=2*pk*sind(.5)*bound;mag=min(pk,abs(ph)+delta);
 vv=ph*(.083*1.1*(1+.00393*75)/2);
 dc=.5-(vv-(max(vv,[],1)+min(vv,[],1))/2)/42+2*(.083*1.1*(1+.00393*75)/2)*delta/42;
 ms=mag.^2+(54/(3*156e-6*fs)/2)^2;
 Q=repmat(q,1,n);Bs=repmat(b,1,n);Q(1:3,:)=ms*.083*1.1/2;Q(13:15,:)=ms.*dc*.010;
 Bs(1:3,:)=Q(1:3,:)*.00393;Bs(13:15,:)=Q(13:15,:)*.000075;
 ev=reshape(interp1(evt(:,1),evt(:,5),max(evt(1,1),mag(:)),'linear'),3,n);
 shp=zeros(6,n);
 for j=1:3
    k=[2*j-1 2*j];hc=[ph(j,:)>=-delta;ph(j,:)<=delta];qc=flipud(hc);
    if bound==0;hc=[ph(j,:)>=0;ph(j,:)<0];qc=1-hc;end
    cond=.0045*.557*ms(j,:);diode=2*400e-9*1.3*mag(j,:)*fs;
    Q(6+k,:)=repmat(cond,2,1)+qc.*diode;Bs(6+k,:)=repmat(cond*.008,2,1);
    shp(k,:)=max(hc.*max(18,ev(j,:)),qc.*(12+.10*ev(j,:)));
 end
 rhs=zeros(49,7*n);rhs(:,1:n)=Q+20*Bs;
 for j=1:6;rhs(6+j,j*n+(1:n))=1;end
 BB=repmat(Bs,1,7);Y=Z*rhs;
 for it=1:80
    Y=Z*(rhs+BB.*Y);res=G*Y-BB.*Y-rhs;err=max(abs(res(:)));if err<1e-10;break;end
 end
 assert(err<1e-8);
 tm=[Y(ids,:);Hb*Y(p,:)];T0=45+tm(:,1:n);T0(15:17,:)=T0(15:17,:)+repmat(Rc*cap,1,n);
 W=zeros(size(T0));
 for j=1:6;W=W+(1.25*fs*1e-6)*tm(:,j*n+(1:n)).*shp(j,:);end
 [vals,ki]=min((repmat(lim,1,n)-T0)./W,[],1);
 [aa,ia]=min(vals);k=ki(ia);v(c,:)=[fs eta a(ia) k pk aa min(vals(1:2:end)) err];
 ix=sub2ind(size(T0),ki,1:n);x=NaN*ones(n,1);y=x;board=find(ki>17);
 ii=ki(board)-17;x(board)=bx(ii);y(board)=by(ii);
 gain=zeros(n,6);
 for j=1:6
  ss=tm(:,j*n+(1:n));gain(:,j)=ss(ix)';
  leg=ceil(j/2);signed=ph(leg,:)';if mod(j,2)==1;role=signed>=0;else;role=signed<0;end
  pair=(vals.*shp(j,:))';bix=(c-1)*6*n+(j-1)*n+(1:n);
  out(bix,:)=[fs*u eta*u a' j*u signed role shp(j,:)' vals' pair pair/2 pair/2 1.25*fs*1e-6*pair];
 end
 residual=max(abs(res(:,1:n)),[],1);
 sens((c-1)*n+(1:n),:)=[fs*u eta*u a' ki' x y reshape(lim(ki)+2,[],1) T0(ix)' gain vals' min(repmat(lim,1,n)-T0,[],1)' residual' min(W,[],1)' max(W,[],1)'];
 fprintf('All six sensitivities %.0f Hz eta %.2f minimum %.8f at %.0f degrees, maximum matrix residual %.3g W.\n',fs,eta,aa,a(ia),err);
 end
end
writematrix(v,'sweep-summary.csv');writematrix(sens,'active-constraints.csv');writematrix(out,'angle-device.csv');
