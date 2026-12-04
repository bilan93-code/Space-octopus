% verify.sh expands the shared guarded_transaction.m at the marked line.
addpath('../../../../../../models');addpath('../../controls');addpath(pwd);
for id=[3 4]
 p=guard_profile(12000,id);
 eta1=.77;eta2=.845;eta3=.855;if id==4;eta1=.675;eta2=.715;eta3=.725;end
 plan=[0 .12 eta1 0 p.maxIq p.maxIq 15 1 1;.12 .25 eta2 .010 p.maxIq p.motionIq 15 1 1;.25 1 eta3 .010 p.motionIq p.motionIq 15 1 1];
 [valid,validCap,validProof,validCrest,minimumTorque,lookahead]=transfer_gate(p,plan,25/(160*10*2*pi/60),220,0,2,0,1,1,1,.75,0);
 assert(valid && validProof && lookahead<=validCap);
 for led=1:9
  b=round(.5*p.arr)*ones(1,3);ep=150000;
  s=struct('mode',3,'seq',4,'center',ep,'left',b,'right',b,'integral',[0 0],'ref',0,'rate',12000,'caseId',id,'fault',0);
  x=struct('action',3,'healthy',1,'trip',0,'qualified',1,'supported',1,'stationary',0,'zeroProof',1,'inhibited',0,'timerAck',1,'seq',4,'center',ep,'adcTick',ep+p.sampleOffset,'angleTick',ep,'vddaTick',ep,'vddaOK',1,'vdda',3.3,'adcMask',7,'encoderOK',1,'actual',b,'raw',round(p.zero),'bus',48,'enc',0,'offset',0,'sign',1,'omega',25,'demand',0,'torqueProfile',id,'profileProof',1,'channelProof',7,'transferProof',1,'thermalProof',1,'trackingProof',1,'now',ep+p.sampleOffset+2*p.us,'blendProof',0,'blendCap',0,'blendCrest',0);
  expect=0;code=0;
  if led<=2
   s.mode=1;x.action=2;x.omega=0;x.stationary=1;x.inhibited=1;x.now=ep;
   if led==1;expect=1;else;x.supported=0;code=4;end
  elseif led==3
   x.demand=p.maxIq;code=15;
  elseif led>=4 && led<=7
   x.blendCap=validCap;x.blendProof=validProof;x.blendCrest=validCrest;x.demand=lookahead;
   if led==4;expect=2;elseif led==5;x.thermalProof=0;code=3;elseif led==6;x.blendCrest=10;code=17;else;x.omega=43;code=17;end
  elseif led==8;s.ref=p.maxIq;x.demand=p.motionIq;code=15;
  else;x.trip=1;code=3;
  end
%% INCLUDE_GUARD_OPERATOR
  assert(request==expect && n.fault==code);
  if code~=0
   [bs,tm,rel,move,cm]=brake_sequence([4 0 0 0],1,0,[0 double(n.fault==0) 1 1 1],[0 1 0 0 1 0],[0 0 1]);
   assert(n.mode==0 && all(compare==0) && bs(1)==0 && bs(4)==2 && ~rel && ~move && cm==0 && tm==0);
  end
  fprintf('Profile %d transaction %d action %d guard fault %d expected %d.\n',id,led,request,n.fault,code);
 end
end
