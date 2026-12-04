rate=12000;for engineeringCase=[3 4]
%% PROFILE
for test=1:12
 prev=struct('mode',3,'seq',10,'center',50000,'left',round(p.arr*[.48 .52 .50]),'right',round(p.arr*[.50 .48 .52]),'integral',[0 0],'ref',0,'rate',rate,'caseId',engineeringCase,'fault',0);
 mode0=prev.mode;left0=prev.left;right0=prev.right;ir0=prev.integral;ref0=prev.ref;rate0=prev.rate;case0=prev.caseId;
 action=3;healthy=1;trip=0;qual=1;support=1;stat=1;zeroP=1;inh=0;ack=1;seq0=prev.seq;epoch=prev.center;
 samp=mod(epoch+p.sampleOffset,2^32);angleTick=mod(epoch-100*p.us,2^32);vtick=epoch;vok=1;vv=3.3;mask=7;encOK=1;
 applied=right0;raw0=round(p.zero);bus0=48;enc0=0;sign0=1;omega0=0;dem=0;torqueID=p.caseId;proof=1;chProof=7;trProof=1;thProof=1;trackProof=1;
 now0=mod(samp+2*p.us,2^32);expect=2;expectedCode=0;
 stat=0;omega0=10;blend=1;cap=p.maxIq;crest=15;dem=p.maxIq;expectedCode=0;expect=2;
 if test==2;blend=0;expect=0;expectedCode=15;
 elseif test==3;cap=p.maxIq+.001;expect=0;expectedCode=17;
 elseif test==4;cap=p.motionIq-.001;expect=0;expectedCode=17;
 elseif test==5;crest=15.01;expect=0;expectedCode=17;
 elseif test==6;crest=13;expect=0;expectedCode=17;
 elseif test==7;omega0=42;expect=0;expectedCode=17;
 elseif test==8;blend=2;expect=0;expectedCode=17;
 elseif test==9;blend=0;dem=p.motionIq;ref0=p.maxIq;expect=0;expectedCode=15;
 elseif test==10;cap=NaN;expect=0;expectedCode=17;
 elseif test==11;cap=p.motionIq;dem=cap;expect=2;
 elseif test==12;stat=1;omega0=0;expect=0;expectedCode=17;
 end
 s=struct('mode',mode0,'seq',prev.seq,'center',prev.center,'left',left0,'right',right0,'integral',ir0,'ref',ref0,'rate',rate0,'caseId',case0,'fault',prev.fault);
 x=struct('action',action,'healthy',healthy,'trip',trip,'qualified',qual,'supported',support,'stationary',stat,'zeroProof',zeroP,'inhibited',inh,'timerAck',ack,'seq',seq0,'center',epoch,'adcTick',samp,'angleTick',angleTick,'vddaTick',vtick,'vddaOK',vok,'vdda',vv,'adcMask',mask,'encoderOK',encOK,'actual',applied,'raw',raw0,'bus',bus0,'enc',enc0,'offset',0,'sign',sign0,'omega',omega0,'demand',dem,'torqueProfile',torqueID,'profileProof',proof,'channelProof',chProof,'transferProof',trProof,'blendProof',blend,'blendCap',cap,'blendCrest',crest,'thermalProof',thProof,'trackingProof',trackProof,'now',now0);
%% EXECUTE
 if request~=expect || n.fault~=expectedCode
  fprintf('Transfer failed profile %d test %d returned %d/%d, expected %d/%d.\n',engineeringCase,test,request,n.fault,expect,expectedCode);error('transfer validation');
 end
end
end
fprintf('24 transfer-cap assertions passed at unified 12 kHz for both nominal and adverse broad-sensor assemblies, including removal at a high retained reference.\n');
