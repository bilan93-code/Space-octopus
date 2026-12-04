% Run via verify.sh, which inserts the public transaction without modification.
n=struct('mode',0,'seq',0,'center',0,'left',[0 0 0],'right',[0 0 0],'integral',[0 0],'ref',0,'rate',0,'caseId',-1,'fault',1);
inhibits=0;safe=0;angleCases=0;maxPeak=0;minBefore=Inf;count=0;
for rate=[12000 20000]
for engineeringCase=[0 1 2]
%% PROFILE
for test=1:77
 if test>1 && test<=5;prev=n;
 else;prev=struct('mode',3,'seq',10,'center',50000,'left',round(p.arr*[.48 .52 .50]),'right',round(p.arr*[.50 .48 .52]),'integral',[0 0],'ref',0,'rate',rate,'caseId',engineeringCase,'fault',0);end
 mode0=prev.mode;left0=prev.left;right0=prev.right;ir0=prev.integral;ref0=prev.ref;rate0=prev.rate;case0=prev.caseId;
 action=3;healthy=1;trip=0;qual=1;support=1;stat=1;zeroP=1;inh=0;ack=1;seq0=prev.seq;epoch=prev.center;
 samp=mod(epoch+p.sampleOffset,2^32);angleTick=mod(epoch-100*p.us,2^32);vtick=epoch;vok=1;vv=3.3;mask=7;encOK=1;
 applied=right0;raw0=round(p.zero);bus0=48;enc0=0;sign0=1;omega0=0;dem=0;torqueID=p.caseId;proof=1;chProof=7;trProof=1;thProof=1;trackProof=1;
 now0=mod(samp+2*p.us,2^32);expect=2;expectedCode=0;
 if test==1;mode0=0;action=1;inh=1;expect=0;
 elseif test==2;action=2;inh=1;epoch=2^32-100;seq0=2^32-2;now0=mod(epoch+100,2^32);expect=1;
 elseif test==3;assert(prev.center==p.period-100 && prev.seq==2^32-1 && prev.mode==2);
 elseif test==4;assert(prev.seq==0 && prev.mode==3);
 elseif test==5;seq0=mod(seq0-1,2^32);expect=0;expectedCode=5;
 elseif test>=6&&test<=38
  expect=0;j=test-5;
  if j==1;mask=3;elseif j==2;encOK=0;elseif j==3;samp=samp+p.jitter+1;
  elseif j==4;now0=samp+p.readDeadline+1;elseif j==5;now0=samp;elseif j==6;angleTick=mod(samp-p.angleAge-1,2^32);
  elseif j==7;seq0=seq0-1;elseif j==8;seq0=seq0+1;elseif j==9;epoch=epoch+1;
  elseif j==10;applied(1)=applied(1)+1;elseif j==11;ack=0;elseif j==12;raw0(1)=4095;
  elseif j==13;raw0(1)=NaN;elseif j==14;raw0=round(p.zero+[20 -10 -10].*p.codesPerA);
  elseif j==15;raw0=round(p.zero+[1.1 0 0].*p.codesPerA);elseif j==16;bus0=41.9;elseif j==17;healthy=0;
  elseif j==18;trip=1;elseif j==19;qual=0;elseif j==20;action=1;
  elseif j==21;ir0(1)=NaN;elseif j==22;left0=[p.arr p.arr p.arr];
  elseif j==23;rate0=1;elseif j==24;enc0=16384;elseif j==25;omega0=185;
  elseif j==26;vv=3.1;elseif j==27;raw0=round(p.zero+[19 -9.5 -9.5].*p.codesPerA);expectedCode=14;
  elseif j==28;ref0=22;elseif j==29;inh=1;elseif j==30;vok=0;
  elseif j==31;vtick=mod(samp-170001,2^32);elseif j==32;dem=p.maxIq+.001;expectedCode=15;else;mode0=0;end
 elseif test==39&&p.caseId~=0;proof=0;expect=0;
 elseif test==40;stat=0;omega0=180;expect=0;expectedCode=6;
 elseif test>=41 && test<=72
  j=test-41;qsign=1-2*mod(j,2);sign0=1-2*mod(floor(j/2),2);
  if mod(floor(j/4),2);omega0=qsign*160*10*2*pi/60;end
  qtrue=[11.432 12.118 13.897 12.461 14.234];if omega0~=0;qtrue=[10.322 11.053 12.922 11.399 13.262];end
  theta=(mod(37*j,360))*pi/180;ax=theta+[0 -2*pi/3 2*pi/3];ph=-qsign*qtrue(p.caseId+1)*sin(ax);
  dem=qsign*p.maxIq;stat=(omega0==0);if omega0~=0;dem=qsign*p.motionIq;end;if rate==20000 && p.caseId~=0 && omega0==0;expect=0;expectedCode=16;end
  enc0=mod(round(sign0*(theta-omega0*mod(samp-angleTick,2^32)/p.clock)*16384/(10*2*pi)),16384);
  raw0=round(p.zero+p.sensePolarity.*ph.*p.codesPerA);ref0=dem;ir0=[0 .058*qsign*qtrue(p.caseId+1)];
  va=-omega0*p.l*qsign*qtrue(p.caseId+1)*cos(ax)-(.058*qsign*qtrue(p.caseId+1)+omega0*p.flux)*sin(ax);
  cmd=va+min(1,max(-1,ph))*bus0*p.deadTicks/p.clock/p.T;
  left0=round(p.arr*(.5+(cmd-(max(cmd)+min(cmd))/2)/bus0));right0=left0;applied=right0;
 elseif test==77;case0=mod(engineeringCase+1,3);expect=0;expectedCode=5;
 elseif test>=73&&engineeringCase~=0
  expect=0;if test==73;chProof=3;elseif test==74;trProof=0;elseif test==75;thProof=0;else;trackProof=0;end
 end
 s=struct('mode',mode0,'seq',prev.seq,'center',prev.center,'left',left0,'right',right0,'integral',ir0,'ref',ref0,'rate',rate0,'caseId',case0,'fault',prev.fault);
 x=struct('action',action,'healthy',healthy,'trip',trip,'qualified',qual,'supported',support,'stationary',stat,'zeroProof',zeroP,'inhibited',inh,'timerAck',ack,'seq',seq0,'center',epoch,'adcTick',samp,'angleTick',angleTick,'vddaTick',vtick,'vddaOK',vok,'vdda',vv,'adcMask',mask,'encoderOK',encOK,'actual',applied,'raw',raw0,'bus',bus0,'enc',enc0,'offset',0,'sign',sign0,'omega',omega0,'demand',dem,'torqueProfile',torqueID,'profileProof',proof,'channelProof',chProof,'transferProof',trProof,'thermalProof',thProof,'trackingProof',trackProof,'now',now0);
%% EXECUTE
 if request~=expect || (expectedCode~=0 && n.fault~=expectedCode)
  fprintf('FAILED rate %d profile %d transaction %d action %d state %d actual %d/%d/%d expected %d/%d\n',rate,engineeringCase,test,x.action,s.mode,request,n.mode,n.fault,expect,expectedCode);disp(info);error('unexpected transaction');
 end
 if n.fault~=0;assert(all(compare==0)&&all(n.integral==0)&&n.mode==0);inhibits=inhibits+1;
 elseif request==2;assert(all(info>=0)&&info(3)<20);maxPeak=max(maxPeak,info(3));minBefore=min(minBefore,info(1));safe=safe+1;if test>=41&&test<=72;angleCases=angleCases+1;end
 end
 count=count+1;
end
end
end
assert(count==462 && angleCases==160);
fprintf('%d transactions including %d valid PWM frames, %d faults with independent gate inhibit, %d angular torque cases. Largest committed-carrier plus missing-frame/hardware-inhibit bound %.4f A, least sample setup excess %.4f us. Three current profiles at 12 and 20kHz, 32-bit wrap and recovery checked.\n',count,safe,inhibits,angleCases,maxPeak,minBefore);
