% Solve the previous stage's bounded heat inputs against the coupled spatial model.
g=load('kernel.mat');G=g.G;Hb=g.Hb;Hp=g.Hp;gx=g.gx;gy=g.gy;rc=g.rc;
loads=load('loads.mat');scenario=loads.scenario;QQ=loads.QQ;BB=loads.BB;EE=loads.EE;SS=loads.SS;CC=loads.CC;MM=loads.MM;p=19+(1:30);hs=p([1 3 5]);a=0:2:358;n=numel(a);
placed=isfield(g,'placed') && g.placed;if placed;gi=g.gi;ba=g.ba;pa=g.pa;shs=g.shs;end
lim0=[100 82 125 105 125 85 95 125];summary=zeros(size(scenario,1),34);
for sim=1:size(scenario,1)
  k=scenario(sim,1);fs=scenario(sim,2);guard=scenario(sim,3);thermal=scenario(sim,4);
  jj=(sim-1)*n+(1:n);Q=QQ(:,jj);b=BB(:,sim);heat=EE(:,jj);highsh=SS(:,jj);cap=CC(:,sim);
  eta=MM(sim,1);pk=MM(sim,2);pp=MM(sim,3);edge=MM(sim,4);coverage=MM(sim,5);tile=MM(sim,6);ext=MM(sim,7);sav=MM(sim,8);park=k==5;
  R=G;
  if thermal==1 || thermal==7 || thermal>=8
    % Sensitivity: degraded isolator/contact and shared rail mounts.
    targetTab=7.5;targetPost=4.2;if thermal>=8;targetTab=2.5;targetPost=1.5;end
    for l=1:3
      for j=1:2
        u=zeros(49,1);u(6+2*l-2+j)=1;u(16+l)=-1;
        R=R+(1/targetTab-1/4.5)*(u*u');
      end
      u=zeros(49,1);u(16+l)=1;u(p(26+l))=-1;
      R=R+(1/targetPost-1/2.2)*(u*u');
    end
  end
  if ~placed && (thermal==5 || thermal>=7)
    for j=1:6
      link=zeros(49,1);link(p(j))=1;link(p(26+ceil(j/2)))=-1;R=R+(1/6.5)*(link*link');
    end
  end
  shSite=hs;shR=15;if thermal>=5;shSite=p(27:29);shR=8;end
  if placed;Q(p(27:29),:)=Q(p(27:29),:)-highsh;Q(p,:)=Q(p,:)+gi*highsh;end
  M=R-diag(b);[~,ci]=chol((M+M')/2);assert(ci==0);
  Z=M\eye(49);U=M\(Q+20*repmat(b,1,n));Dh=zeros(49,n);Dh(7:12,:)=heat;D=M\Dh;T=45+U+D;
  BF=45+Hb*(U(p,:)+D(p,:));Pl=45+Hp*(U(p,:)+D(p,:));
  shT=T(shSite,:)+shR*highsh;
  if placed;BF=BF+ba*highsh;Pl=Pl+pa*highsh;shT=shs*Pl+shR*highsh;end
  tj=max(T(p(27:29),:),[],1)+tile*(40+75);
  raw=[max(T(1:3,:),[],1);T(6,:);max(T(7:12,:),[],1);max([T(13:15,:);shT],[],1);T(16,:);max(T(p(24:26),:)+repmat(rc*cap,1,n),[],1);max(BF,[],1);tj];
  peaks=max(raw,[],2);[sp,dom]=min(lim0'-2-peaks);
  allcoef=[Z([1:3 6 7:12 13:15 16 p(24:26)],:);Hb*Z(p,:);Z(p(27:29),:);Z(shSite,:)];
  axeslim=[100*ones(3,1);82;125*ones(6,1);105*ones(3,1);125;85*ones(3,1);95*ones(size(Hb,1),1);125*ones(3,1);105*ones(3,1)]-2;
  base=45+allcoef*(Q+20*repmat(b,1,n));base(15:17,:)=base(15:17,:)+repmat(rc*cap,1,n);base(end-5:end-3,:)=base(end-5:end-3,:)+tile*(40+75);base(end-2:end,:)=base(end-2:end,:)+shR*highsh;
  if placed
    base(18:17+size(Hb,1),:)=base(18:17+size(Hb,1),:)+ba*highsh;
    base(end-2:end,:)=45+shs*(Hp*U(p,:)+pa*highsh)+shR*highsh;
    allcoef(end-2:end,:)=shs*Hp*Z(p,:);
  end
  resp=allcoef(:,7:12)*heat;allow=NaN;if ~park;allow=min(min((repmat(axeslim,1,n)-base)./resp));end
  sinkSlope=1+allcoef*b;minSink=45+min(min((repmat(axeslim,1,n)-base-resp)./repmat(sinkSlope,1,n)));
  P=Q+repmat(b,1,n).*(T-25);P(7:12,:)=P(7:12,:)+heat;
  total=sum(P,1);if placed;total=total-sum(gi*highsh,1)+sum(highsh,1);end;sumP=max(total);closure=max(abs((T(p(30),:)-45)/.10-total));assert(closure<1e-6);r=R*(U+D)-(P);err=max(abs(r(:)));assert(err<1e-6 && err/max(1,sumP)<1e-8);
  [~,ia]=max(max(BF,[],1));[~,ib]=max(BF(:,ia));
  summary(sim,:)=[k fs guard thermal eta pk pp max(edge(:)) coverage tile ext sav max(sum(heat,1)) allow peaks' max(Pl(:)) sumP sumP+ext sp dom a(ia) gx(ib) gy(ib) minSink err closure max(highsh(:))];
  fprintf('case %d/%g/%d/%d: Ipk %.3f, event max %.3f A, data %d, switching %.3f W, common allowed multiplier %.4f, motor/brake/FET/PCB/tile %.2f/%.2f/%.2f/%.2f/%.2f C, design spare %.2f K, plate %.2f C, rejected %.2f W.\n',k,fs,guard,thermal,pk,max(edge(:)),coverage,max(sum(heat,1)),allow,peaks(1),peaks(2),peaks(3),peaks(7),peaks(8),sp,max(Pl(:)),sumP);
end
writematrix(summary,'study.csv');
