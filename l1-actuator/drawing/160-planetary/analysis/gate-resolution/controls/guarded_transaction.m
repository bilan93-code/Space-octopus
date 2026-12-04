% One applied timer/ADC transaction. Inputs s, p, x. Outputs request, compare,
% n and info. Inhibit is independent of the value in the compare registers.
request=0;compare=[0 0 0];info=[NaN NaN NaN];fault=0;
nm=0;ns=0;nt=0;nl=[0 0 0];nr=nl;ni=[0 0];nref=0;nrate=0;ncase=-1;
runFrame=(x.action==3);stamps=[x.now x.center x.adcTick x.angleTick x.vddaTick x.seq];
if ~any(x.action==[0 1 2 3])||~any(s.mode==[0 1 2 3]);fault=1;
elseif x.action==0;if s.mode~=0;nm=1;else;fault=1;end
elseif any(~isfinite(stamps))||any(stamps~=fix(stamps))||any(stamps<0)||any(stamps>=2^32);fault=2;
elseif (p.caseId~=0 && (x.torqueProfile~=p.caseId || x.profileProof~=1 || x.channelProof~=7 || x.transferProof~=1 || x.thermalProof~=1 || x.trackingProof~=1)) || x.healthy~=1 || x.trip~=0 || x.qualified~=1 || ~isfinite(x.bus) || x.bus<42 || x.bus>54;fault=3;
elseif x.action==1 || x.action==2
 if x.inhibited~=1 || x.supported~=1 || x.stationary~=1 || x.zeroProof~=1 || ~isfinite(x.omega) || abs(x.omega)>1;fault=4;
 elseif x.action==1
  if s.mode>1;fault=4;else;nm=1;end
 elseif s.mode~=1 || mod(x.now-x.center,2^32)>2*p.us;fault=4;
 else;nm=2;nrate=p.rate;ncase=p.caseId;ns=mod(x.seq+1,2^32);nt=mod(x.center+p.period,2^32);request=1;
 end
elseif (s.mode~=2 && s.mode~=3)||s.rate~=p.rate||s.caseId~=p.caseId||x.seq~=s.seq||x.center~=s.center||x.timerAck~=1||x.inhibited~=0||mod(x.now-s.center,2^32)>p.sampleOffset+p.readDeadline;fault=5;
elseif numel(x.actual)~=3 || numel(s.left)~=3 || numel(s.right)~=3 || any(reshape(x.actual,1,3)~=s.right);fault=5;
elseif ~isfinite(x.omega)||abs(x.omega)>178 || (s.mode==2 && (x.supported~=1||x.stationary~=1));fault=6;
else
 shift=mod(x.adcTick-x.center+2^31,2^32)-2^31;
 age=mod(x.now-x.adcTick,2^32);angleAge=mod(x.adcTick-x.angleTick,2^32);
 before=p.arr-max(s.left)+shift-p.aperture/2-p.jitter;
 after=p.arr-max(s.right)-shift-p.aperture/2-p.jitter;
 info(1:2)=[before-p.settle-p.edgeGuard,after-p.edgeGuard]/p.us;
 allowed=p.maxIq;moving=(x.stationary~=1||abs(x.omega)>1);
 if moving;allowed=p.motionIq;end
 transferOK=true;
 if isfield(x,'blendProof') && x.blendProof~=0
  transferOK=(x.blendProof==1 && moving && p.caseId>=3 && abs(x.omega)<=160*10*2*pi/60/4 && isfield(x,'blendCap') && isfield(x,'blendCrest'));
  if transferOK
   c=x.blendCap;crest=x.blendCrest;
   transferOK=(isnumeric(c) && isnumeric(crest) && isscalar(c) && isscalar(crest) && isfinite(c) && isfinite(crest));
   if transferOK
    requiredCrest=(sqrt((c+.095)^2+1.150^2)+.256703)/.995+.675;
    transferOK=(c>=p.motionIq && c<=p.maxIq && crest>=requiredCrest && crest<=15);
   end
   if transferOK;allowed=c;end
  end
 end
 if ~transferOK;fault=17;
 elseif x.vddaOK~=1 || ~isfinite(x.vdda) || x.vdda<3.135 || x.vdda>3.465 || mod(x.adcTick-x.vddaTick,2^32)>p.clock*.001;fault=10;
 elseif x.adcMask~=7 || x.encoderOK~=1 || abs(shift-p.sampleOffset)>p.jitter||age<p.aperture/2||age>p.readDeadline||angleAge>p.angleAge;fault=7;
 elseif min(info(1:2))<0;fault=8;
 elseif abs(x.demand)>allowed+1e-8 || abs(s.ref)>allowed+1e-8;fault=15;
 elseif p.rate==20000 && p.caseId~=0 && abs(x.omega)<=1 && abs(x.demand)>1;fault=16;
 elseif ~isfinite(x.enc)||x.enc~=fix(x.enc)||x.enc<0||x.enc>=16384||~any(x.sign==[-1 1])||~isfinite(x.offset)||~isfinite(x.demand);fault=9;
 elseif numel(x.raw)~=3||numel(p.zero)~=3||numel(p.codesPerA)~=3;fault=10;
 else
  raw=reshape(x.raw,1,3);
  if any(~isfinite([raw p.zero p.codesPerA])) || any(raw~=fix(raw))||any(raw<32)||any(raw>4063)||any(abs(p.zero-2047.5)>65)||any(p.codesPerA<57)||any(p.codesPerA>68);fault=10;
  else
   phase=p.sensePolarity.*(raw-p.zero)./p.codesPerA.*(x.vdda/3.3);
   if max(abs(phase))+p.currentError>=20 || abs(sum(phase))>p.sumError || (s.mode==2 && max(abs(phase))>.5);fault=11;
   elseif numel(s.integral)~=2||~all(isfinite([s.integral s.ref]))||abs(s.ref)>p.maxIq+1e-8||any(abs(s.integral)>32);fault=12;
   end
  end
 end
end
if fault==0 && runFrame
 theta=10*x.sign*2*pi*x.enc/16384-x.offset+x.omega*angleAge/p.clock;
 alpha=(2*phase(1)-phase(2)-phase(3))/3;beta=(phase(2)-phase(3))/sqrt(3);
 idNow=cos(theta)*alpha+sin(theta)*beta;iqNow=-sin(theta)*alpha+cos(theta)*beta;
 ref=s.ref+min(p.slew*p.T,max(-p.slew*p.T,x.demand-s.ref));
 errDQ=[-idNow,ref-iqNow];vr=p.kp*errDQ+s.integral+x.omega*[-p.l*iqNow,p.l*idNow+p.flux];
 phi=theta+x.omega*(p.T-shift/p.clock); co=cos(phi);si=sin(phi);
 va=co*vr(1)-si*vr(2);vb=si*vr(1)+co*vr(2);
 abc=[va,-.5*va+sqrt(3)/2*vb,-.5*va-sqrt(3)/2*vb];
 futureAlpha=co*idNow-si*iqNow;futureBeta=si*idNow+co*iqNow;
 futureCurrent=[futureAlpha,-.5*futureAlpha+sqrt(3)/2*futureBeta,-.5*futureAlpha-sqrt(3)/2*futureBeta];
 blend=min(1,max(-1,futureCurrent/.50));bias=(max(blend,0).*p.edgeBiasUs(1,:)+min(blend,0).*p.edgeBiasUs(end,:))*1e-6/p.T*x.bus;
 pole=abc+bias;span=max(pole)-min(pole);pole=pole*min(1,p.spread*x.bus/max(span,1e-12));
 candidate=round(p.arr*(.5+(pole-(max(pole)+min(pole))/2)/x.bus));
 leftQuiet=p.arr-max(s.right)+p.sampleOffset-p.aperture/2-p.jitter-p.settle-p.edgeGuard;
 rightQuiet=p.arr-max(candidate)-p.sampleOffset-p.aperture/2-p.jitter-p.edgeGuard;
 if min([candidate,p.arr-candidate])*2<p.minPulse || min(leftQuiet,rightQuiet)<0;fault=13;
 else
  realV=(candidate/p.arr-mean(candidate/p.arr))*x.bus-bias;
  ra=(2*realV(1)-realV(2)-realV(3))/3;rb=(realV(2)-realV(3))/sqrt(3);used=[co*ra+si*rb,-si*ra+co*rb];
  % Integrate the committed carrier and the successor all-low interval to
  % its independent deadline. A missed acknowledgment then inhibits the bank,
  % with R, back-EMF, commutation timing, measurement and inhibit allowances.
  Lmin=.39e-3*.8/2;Lmax=.39e-3*1.2/2;Rmax=.083*1.10/2*(1+.00393*75);Vmax=54;
  % The captured aperture is demonstrably inside all-low: between its
  % center and the preload boundary, no ideal line-neutral bus voltage acts.
  emf=abs(x.omega)*1.10*p.flux;
  baseUn=p.currentError+(20*Rmax+emf+.50)*abs(shift)/p.clock/Lmin;
  duty=s.right/p.arr;tBias=max(max(p.edgeBiasUs))*1e-6;resid=p.edgeUncertainUs*1e-6;
  unknownEdge=(4/3)*Vmax*(tBias+2*resid)/Lmin;
  change=baseUn+((2/3)*Vmax*(max(duty)-min(duty))+20*Rmax+emf+.50)*p.T/Lmin+unknownEdge;
  % Bound sign throughout the entire committed carrier before assigning
  % dead-time pole conduction. Uncertain signs receive both realizations.
  pos=phase>change;neg=phase<(-change);unknown=~(pos|neg);
  rise=(1-duty)/2+(pos.*p.edgeBiasUs(1,:)+.5*unknown*tBias*1e6)*1e-6/p.T;
  fall=(1+duty)/2+(neg.*p.edgeBiasUs(end,:)+.5*unknown*tBias*1e6)*1e-6/p.T;
  edgeWeight=[2 1 1;1 2 1;1 1 2]/3;
  edgeUn=Vmax/Lmin*(edgeWeight*(unknown*tBias+2*resid)')';
  % For a proved fixed sign, winding resistance can only reduce the current
  % magnitude. Unknown-sign phases retain the full resistive error bound.
  dl=[0 0 0];dh=dl;peak=max(abs(phase))+baseUn;edges=[0 sort([rise fall]) 1];
  for seg=1:7
   a0=edges(seg);a1=edges(seg+1);mid=(a0+a1)/2;high=(rise<mid)&(mid<fall);
   area=(high-sum(high)/3)*(a1-a0)*x.bus*p.T;
   dl=dl+min(area/Lmin,area/Lmax);dh=dh+max(area/Lmin,area/Lmax);
   un=baseUn+a1*p.T*(unknown*(20*Rmax)+emf+.50)/Lmin+edgeUn;
   mag=max(abs(phase+dl),abs(phase+dh));
   peak=max(peak,max(mag+un));
  end
  % Earliest possible successor pole transition must follow that deadline.
  % Confirm the rounded compares directly, including a 0.50us early-edge and
  % 0.25us extra guard. During its all-low tail only R, EMF and allocated drop act.
  firstHigh=p.arr-max(candidate)-ceil(p.edgeUncertainUs*p.us)-p.edgeGuard;
  deadline=p.sampleOffset+p.readDeadline;
  if firstHigh<deadline;fault=13;end
  peak=peak+deadline/p.clock*(20*Rmax+abs(x.omega)*1.10*p.flux+.50)/Lmin;
  peak=peak+((2/3)*Vmax+20*Rmax+abs(x.omega)*1.10*p.flux)*4e-6/Lmin;info(3)=peak;
  if peak>=20;fault=14;elseif fault~=0;request=0;
  else
   nm=3;ns=mod(x.seq+1,2^32);nt=mod(x.center+p.period,2^32);nl=s.right;nr=candidate;nrate=p.rate;ncase=p.caseId;nref=ref;
   ni=s.integral+p.T*(p.ki*errDQ+2*pi*750*(used-vr));request=2;compare=candidate;
  end
 end
end
n=struct('mode',nm,'seq',ns,'center',nt,'left',nl,'right',nr,'integral',ni,'ref',nref,'rate',nrate,'caseId',ncase,'fault',fault);
