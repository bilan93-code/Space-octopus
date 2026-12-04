% Unified 12 kHz averaged space-vector loop, 1-carrier delay, both dead-time
% signs, timer rounding, rotor motion, current and encoder errors, bus variation.
rate=12000;arr=7083;T=2*arr/170e6;blank=576/170e6;
K=2*pi*750;L0=.39e-3/2;P0=17.1*sqrt(2/3)/(1000*2*pi/60*10);
% Local profile 1 means nominal transfer, 2 adverse transfer. Compare
% 42/48/54 V independently of signed speed, torque and edge mismatch.
cf=zeros(9,576);n=0;
for profile=[1 2];for rpm=[-1 0 1];for temp=[-1 1];for ell=[.8 1.2];for edge=[-1 1];for sensor=[-1 1];for direction=[-1 1];for supply=[42 48 54]
 n=n+1;cf(:,n)=[profile;rpm;temp;ell;edge;sensor;direction;supply;.8+.15*(temp+1)];end;end;end;end;end;end;end;end
cf=cf(:,1:n);profile=cf(1,:);omega=cf(2,:)*160*10*2*pi/60;heat=cf(3,:);L=L0*cf(4,:);delayError=0.5e-6*cf(5,:);sg=cf(6,:);direction=cf(7,:);bus=cf(8,:);psi=cf(9,:)*P0;
R=zeros(1,n); % winding at -20 and +100 C
R(heat<0)=.083*.9/2*(1-.00393*45);R(heat>0)=.083*1.1/2*(1+.00393*75);
qHold=qHoldNominal+1.77*(profile==2);qMove=qMotionNominal+1.86*(profile==2);cap=qHold;cap(omega~=0)=qMove(omega~=0);
trueD=0*omega;trueQ=trueD;ref=trueD;uiD=trueD;uiQ=trueD;nextDuty=ones(3,n)*.5;
ax0=[0;-2*pi/3;2*pi/3];theta0=[.14 .53 1.17];theta0=theta0(1+mod(0:n-1,3));
maxVector=trueD;minPlateau=1e3+trueD;maxTrack=trueD;maxPlateau=trueD;maxSpread=trueD;maxPhase=trueD;maxTrackVec=trueD;maxTrackD=trueD;requiredQ=11.43177+(13.19050-11.43177)*(profile==2);mflag=omega~=0;qm=10.38499+(12.22432-10.38499)*(profile==2);requiredQ(mflag)=qm(mflag);
% Operating contour rate is slow across a 9us aperture. Plant uses ZOH averaged
% phase voltage and RK2 (two derivative evaluations per 83us carrier).
for j=1:round(.32/T)
 t=(j-1)*T;th=theta0+omega*t;ax=ax0+th;ph=cos(ax).*trueD-sin(ax).*trueQ;
 d=nextDuty;signActual=min(1,max(-1,ph/.50));loss=signActual.*(bus.*(blank+delayError)/T);
 actual=(d-mean(d)).*bus-loss;actual=actual-mean(actual);
 vd=2/3*sum(cos(ax).*actual);vq=-2/3*sum(sin(ax).*actual);
 kD=(vd-R.*trueD+omega.*L.*trueQ)./L;kQ=(vq-R.*trueQ-omega.*(L.*trueD+psi))./L;
 md=trueD+.5*T*kD;mq=trueQ+.5*T*kQ;
 newD=trueD+T*(vd-R.*md+omega.*L.*mq)./L;newQ=trueQ+T*(vq-R.*mq-omega.*(L.*md+psi))./L;
 % Bias mask covers positive and negative directional errors; independent
 % receiver-calibration bounds are established by the separate projection test.
 meas=ph.*(1+.005*sg)+[1;-.8;-.2]*(.15*sg);meas=round(meas/.01612)*.01612;
 mt=ax+5*pi/180*sg;id=2/3*sum(cos(mt).*meas);iq=-2/3*sum(sin(mt).*meas);
 wanted=direction.*cap;if t>.125;wanted=-wanted;end
 ref=ref+max(-200*T,min(200*T,wanted-ref));
 eD=-id;eQ=ref-iq;vD=K*L0*eD+uiD-omega*L0.*iq;vQ=K*L0*eQ+uiQ+omega.*(L0*id+P0);
 future=mt+omega*T;v=cos(future).*vD-sin(future).*vQ;
 futurePh=cos(future).*id-sin(future).*iq;bias=min(1,max(-1,futurePh/0.5)).*(bus*blank/T);pole=v+bias;span=max(pole)-min(pole);
 scale=min(1,.50727*bus./max(1e-10,span));pole=pole.*scale;
 nextDuty=round(arr*(.5+(pole-.5*(max(pole)+min(pole)))./bus))/arr;
 realized=(nextDuty-mean(nextDuty)).*bus-bias;
 usedD=2/3*sum(cos(future).*realized);usedQ=-2/3*sum(sin(future).*realized);
 Ki=K*.083/2*(1+.00393*40);uiD=uiD+T*(Ki*eD+K*(usedD-vD));uiQ=uiQ+T*(Ki*eQ+K*(usedQ-vQ));
 trueD=newD;trueQ=newQ;maxVector=max(maxVector,sqrt(trueD.^2+trueQ.^2));maxPhase=max(maxPhase,max(abs(ph)));
 maxSpread=max(maxSpread,max(nextDuty)-min(nextDuty));
 if (t>.095 && t<.122) || t>.285
  minPlateau=min(minPlateau,sign(wanted).*trueQ);maxTrack=max(maxTrack,abs(ref-iq));maxTrackD=max(maxTrackD,abs(id));maxTrackVec=max(maxTrackVec,sqrt(id.^2+(ref-iq).^2));maxPlateau=max(maxPlateau,abs(trueQ));
 end
end
for mode=1:2;for prof=1:2
 mask=(profile==prof);if mode==1;mask=mask&(omega==0);else;mask=mask&(omega~=0);end
 fprintf('profile %d mode %d cases %d: max true transient dq %.4f, max phase %.4f A, min signed true steady q %.4fA, max true steady abs q %.4fA, max measured feedback-q error vs command %.4fA, max feedback d error %.4f A, max measured feedback vector error %.4f A, max span %.4f\n',prof,mode,sum(mask),max(maxVector(mask)),max(maxPhase(mask)),min(minPlateau(mask)),max(maxPlateau(mask)),max(maxTrack(mask)),max(maxTrackD(mask)),max(maxTrackVec(mask)),max(maxSpread(mask)));
end;end
assert(all(minPlateau>=requiredQ));
if useBroadBudget;assert(all(maxTrack<=.095)&&all(maxTrackD<=1.15));end
fprintf('All %d cases met required signed plateau torque current after each commanded reversal. Numerical angular / load certification is separate.\n',n);
assert(all(isfinite(maxVector)) && max(maxVector)<20 && max(maxSpread)<.50727);
