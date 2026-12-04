% Source-resolved 160:1 actuator. k=1..4 orders rated lock, adverse lock,
% rated motion, adverse motion. k=5 is brake applied, PWM inhibited.
z=load('setup.mat');scenario=z.scenario;Q0=z.Q0;B0=z.B0;C0=z.C0;meta=z.meta;
events=readmatrix('event-input.csv');pkts=[19+(1:6) 19+(11:15)];p=19+(1:30);
% Keep finite-current/initial-charge floors; add 5% independently to quiet-DUT
% heat to bound mounting, shared-source and rail-compensation sensitivities.
events(:,2)=max(events(:,2),7.94);events(:,3)=1.05*max(events(:,3),4.29);
if ~exist('use_bins','var');use_bins=0;end
for j=2:size(events,1);events(j,2:3)=max(events(j,2:3),events(j-1,2:3));end
assert(all(diff(events(:,1))>0) && all(events(:,2)>=0) && all(events(:,3)>=0));
ncase=size(scenario,1);nr=180*ncase;QQ=zeros(49,nr);BB=zeros(49,ncase);EE=zeros(6,nr);SS=zeros(3,nr);CC=zeros(3,ncase);MM=zeros(ncase,8);a=0:2:358;n=numel(a);
for sim=1:size(scenario,1)
  k=scenario(sim,1);fs=scenario(sim,2);guard=scenario(sim,3);thermal=scenario(sim,4);
  pk=meta(sim,1);scale_current=meta(sim,2);moving=meta(sim,3);park=meta(sim,4);eta=meta(sim,5);pp=meta(sim,6);tile=meta(sim,7);ext=meta(sim,8);sav=meta(sim,9);
  q=Q0(:,sim);b=B0(:,sim);cap=C0(:,sim);
  Q=repmat(q,1,n);heat=zeros(6,n);highsh=zeros(3,n);hs=p([1 3 5]);phase=pk*cosd([0;-120;120]+a);
  delta=2*pk*sind(.5);mag=min(pk,abs(phase)+delta);edge=mag+pp/2;
  coverage=double(max(edge(:))<=max(events(:,1))+1e-8);
  if ~park
    % Out-of-range fields use the last observed energy scaled linearly with
    % excess current and can only be reported as extrapolation sensitivity.
    xi=min(max(events(1,1),edge(:)),events(end,1));
    eh=reshape(interp1(events(:,1),events(:,2),xi,'linear'),3,n);
    eq=reshape(interp1(events(:,1),events(:,3),xi,'linear'),3,n);
    if use_bins
       for j=2:size(events,1)
          in=(edge>events(j-1,1) & edge<=events(j,1));eh(in)=events(j,2);eq(in)=events(j,3);
       end
    end
    stretch=max(1,edge/events(end,1));eh=eh.*stretch;eq=eq.*stretch;
    ms=mag.^2+(pp/2)^2;
    v=phase*(.083*1.1*(1+.00393*75)/2);
    dlo=.5-(v-(max(v,[],1)+min(v,[],1))/2)/42+2*(.083*1.1*(1+.00393*75)/2)*delta/42;
    if moving;ms=(pk^2/2+(pp/2)^2)*ones(3,n);dlo=.65*ones(3,n);end
    Q(1:3,:)=ms*.083*1.1/2;b(1:3)=max(Q(1:3,:),[],2)*.00393;
    highDuty=.67;if moving;highDuty=.72;end;if thermal==4;highDuty=1;end;if thermal==3 || thermal==9;highDuty=highDuty-.04;end;if thermal==10;highDuty=highDuty+.025;end
    highsh=.005*1.01*ms*highDuty;Q(hs,:)=Q(hs,:)+highsh;
    Q(13:15,:)=ms.*dlo*.010;b(13:15)=max(Q(13:15,:),[],2)*.000075;
    factor=(pk^2/2+(pp/2)^2)/(scale_current^2/2);
    Q(hs,:)=Q(hs,:)-highsh;Q(pkts,:)=Q(pkts,:)*factor;b(pkts)=b(pkts)*factor;Q(hs,:)=Q(hs,:)+highsh;
    cap=cap*(pk/scale_current)^2;
    if thermal>=5;cap=cap./([.5;.25;.25].^2)*.40^2*.06/.12;Q(hs,:)=Q(hs,:)-highsh;Q(p(27:29),:)=Q(p(27:29),:)+highsh;end
    Q(p(24:26),:)=repmat(cap,1,n);
    duty=.557;if moving;duty=.65;end
    for l=1:3
       ids=[2*l-1 2*l];h=[phase(l,:)>=-delta;phase(l,:)<=delta];quiet=flipud(h);
       e=max(h.*eh(l,:),quiet.*eq(l,:)); % both roles enveloped through reversal
       cond=.0045*duty*ms(l,:);deadtime=3.5e-6;if thermal==3 || thermal==9;deadtime=2.4e-6;end;if thermal==10;deadtime=4.0e-6;end
       dead=2*deadtime*1.3*(mag(l,:)+pp/2)*fs;
       if moving
          e=repmat(mean(e,2),1,n);dd=repmat(mean(quiet.*dead,2),1,n);
       else;dd=quiet.*dead;end
       heat(ids,:)=1.25*fs*1e-6*e;
       Q(6+ids,:)=repmat(cond,2,1)+dd;b(6+ids)=max(cond)*.010;
    end
  end
  jj=(sim-1)*n+(1:n);QQ(:,jj)=Q;BB(:,sim)=b;EE(:,jj)=heat;SS(:,jj)=highsh;CC(:,sim)=cap;
  MM(sim,:)=[eta pk pp max(edge(:)) coverage tile ext sav];
end
save('loads.mat','scenario','QQ','BB','EE','SS','CC','MM');
