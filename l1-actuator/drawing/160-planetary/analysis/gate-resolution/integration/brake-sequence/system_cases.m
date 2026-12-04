addpath('../../../../../../models');addpath('../../controls');addpath(pwd);
% Ten-ms fixture supervisor. Spring travel, currents and torque measurements are synthetic.
% The 12kHz current transactions run separately in guard_link.m using the same guards.
F=fopen('handoffs.csv','w');fprintf(F,'scenario,profile,step,brake_state,motor_torque_mode,coil_mode,motion_permitted,fixture_support_Nm,required_support_Nm,measured_motor_Nm,measured_brake_reaction_Nm\n');
Q=fopen('transfer-envelope.csv','w');fprintf(Q,'profile,cap_A,eta_floor_needed_220Nm_drag0p010,available_at_static_eta_with_motion_cap_Nm,available_at_1rpm_eta_Nm,locked_with_zero_drag_Nm\n');
for id=[3 4]
 p=guard_profile(12000,id);eta=[.75 .65];etm=[.94^3 .89^3];ind=id-2;cs=[p.motionIq p.maxIq];floors=zeros(1,2);
 for kk=1:2
  c=cs(kk);B=(4/3)*.192527;Ihi=(sqrt((c+.095)^2+1.15^2)+B)/.995;
  floors(kk)=.2268*((c-.095)*cosd(5)-1.15*sind(5)-B-.005*Ihi)/sqrt(2);
 end
 tAdvance=160*eta(ind)*(floors(1)-.010);tRated=160*etm(ind)*(floors(1)-.010);
 fprintf(Q,'%g,%g,%.8f,%.5f,%.5f,%.5f\n',id,p.motionIq,220/(160*(floors(1)-.010)),tAdvance,tRated,160*eta(ind)*floors(2));
 fprintf('Profile %d: %.2f/%.2fApk locked/moving; at moving cap + 0.010Nm drag signed transfer needs >=%.6f for 220Nm; with static eta %.3f yields only %.3fNm; at 1rpm gives %.3fNm.\n',id,p.maxIq,p.motionIq,220/(160*(floors(1)-.010)),eta(ind),tAdvance,tRated);
end
fclose(Q);
for sc=1:14
 id=3+mod(sc+1,2);p=guard_profile(12000,id);sig=1;if mod(sc,2)==0;sig=-1;end
 loadNm=sig*180;if any(sc==[3 4 5 6 14]);loadNm=sig*220;end
 stationaryOnly=any(sc==[3 4]); measured=false;fullFixture=false;
 % Scenarios 6,7,8,9,10,11,12,13 are characterized synthetic test fixtures.
 measured=~any(sc==[5 14]); fullFixture=(sc==14); fixtureNm=0;if fullFixture;fixtureNm=loadNm;end
 etaH=.75;etaM=.94^3;if id==4;etaH=.65;etaM=.89^3;end
 route=[0 .25 etaH .010 p.motionIq p.motionIq 14.9 sig sig;.25 1 etaM .010 p.motionIq p.motionIq 14.9 sig sig];
 if sc==6
  % Hypothetical measured lower envelope for a capable specimen; no existing hardware data.
  etaF=[.675 .715 .725];if id==3;etaF=[.77 .845 .855];end
  route=[0 .12 etaF(1) 0 p.maxIq p.maxIq 14.95 sig sig;.12 .25 etaF(2) .010 p.maxIq p.motionIq 14.95 sig sig;.25 1 etaF(3) .010 p.motionIq p.motionIq 14.95 sig sig];
 end
 reserve=2.0;if fullFixture;reserve=0;end % mover allocation includes inertia, metrology and drag not in gearbox
 [startOK,~,~,~,~]=transfer_gate(p,route,0,loadNm,fixtureNm,reserve,fullFixture,measured,1,sig,.75,0);
 state=[0 0 0 2];old=-1;reachedDrive=false;seenParkAgain=false;faultReason=0;driveTicks=0;traceCount=0;lastMotor=0;
 tick=0;while tick<440
  tick=tick+1;
  m=state(1);age=state(2);req=(tick>=4);reset=(tick==3);supported=1;fresh=1;guardHealthy=1;railHealthy=1;signedValid=1;slip=0;
  eng=1;rel=0;stationary=1;current=0; rpm=0;motor=0;brake=loadNm-fixtureNm;senseTag=tick;guardDemand=0;
  if m==2;motor=sign(loadNm-fixtureNm)*min(abs(loadNm-fixtureNm),20*max(0,age));brake=loadNm-fixtureNm-motor;end
  if m==3
   motor=loadNm-fixtureNm;brake=0;eng=(age<2);rel=(age>=5);if age>=5;current=1.60;end
  elseif m==8
   eng=0;rel=1;motor=loadNm-fixtureNm;brake=0;if age<4;current=1.0;else;current=.60;end
  elseif m==4
   eng=0;rel=1;motor=loadNm-fixtureNm;brake=0;current=.60;driveTicks=driveTicks+1;reachedDrive=true;
   if ~stationaryOnly;rpm=sig*min(1,.0075*driveTicks);stationary=0;end
   if driveTicks>=140;req=0;end
  elseif m==5
   eng=0;rel=1;motor=loadNm-fixtureNm;brake=0;current=.60;req=0;
   stationary=(age>=134 || stationaryOnly);if ~stationary;rpm=sig*max(0,1-.0075*age);end
  elseif m==6
   req=0;motor=loadNm-fixtureNm;brake=0;eng=(age>=6);rel=(age<2);if age<4;current=.15;end
  elseif m==7
   req=0;motor=sign(loadNm-fixtureNm)*max(0,abs(lastMotor)-20);brake=loadNm-fixtureNm-motor;
  end
  if sc==7 && m==2;motor=-motor;brake=loadNm-fixtureNm-motor;end
  if sc==8 && m==3;rel=0;eng=1;current=1.6;end
  if sc==9 && m==3 && age==3;eng=1;rel=1;end
  if sc==10 && m==4 && driveTicks==3;guardHealthy=0;end
  if sc==11 && m==7;brake=0;end
  if sc==12 && m==3 && age==2;senseTag=tick-2;end
  if sc==13 && m==4 && driveTicks==2;railHealthy=0;end
  if stationaryOnly
   routeOK=false;req2=req;
  else
   % The table, load, assumed temperature qualification, motion sense and slew are constant in this replay.
   % Its completeness was checked at startOK; the dedicated guard-link probe checks live PWM authority.
   routeOK=startOK && rpm*sig>=0 && abs(rpm)<=route(end,2);
   req2=req&&startOK&&routeOK;
  end
  % Independent torque/position fixture assertions; allowances are illustrative.
  preload=abs(motor-(loadNm-fixtureNm))+.4+.4+.2<=3 && abs(brake)+.4<=3;
  transfer=abs(motor)+.4<=2 && abs(brake+fixtureNm-loadNm)+.4+.4+.2<=3;
  coil=[abs(current)+.01<=.05,abs(current-1.6)+.02<=.08,abs(current-.6)+.01<=.03];
  if m==7 && ~transfer && abs(motor)<abs(lastMotor) && abs(motor+brake+fixtureNm-loadNm)+1>3
   slip=1; % Credited unloading step lost reaction balance. Abort on first failed step.
  end
  inputOK=guardHealthy&&railHealthy;fresh=fresh&&(senseTag==tick);
  if m>=2 && ~stationaryOnly && ~routeOK; inputOK=0;end
  request_run=req2;manual_reset=reset;interlock=[0 inputOK supported fresh signedValid];proof=[eng rel stationary slip preload transfer];
%% REPLAY_BRAKE_STEP
  ns=next;tm=torque_mode;release=release_allow;moving=motion_allowed;cm=coil_mode;
  move=moving&&routeOK&&~stationaryOnly;
  assert(~move||(rel && ~eng && cm==2 && inputOK && fresh));
  assert(cm~=1 || (preload&&stationary && supported));
  if ns(1)==7 || (ns(1)==1&&m==7);assert(eng && ~rel && stationary && coil(1));end
  if ns(1)==1&&m==7;seenParkAgain=true;end
  if ns(1)~=old || (m==4&&driveTicks==3)
   fprintf(F,'%d,%d,%d,%d,%d,%d,%d,%.2f,%.2f,%.2f,%.2f\n',sc,id,tick,ns(1),tm,cm,move,fixtureNm,loadNm,motor,brake);old=ns(1);traceCount=traceCount+1;
  end
  if ns(1)==0 && tick>3;faultReason=ns(4);assert(tm==0&&cm==0&&~move);break;end
  state=ns;lastMotor=motor;
  if seenParkAgain || (sc==5 && tick==8);break;end
 end
 if any(sc==[1 2 3 4 6 14]);assert(reachedDrive&&seenParkAgain&&faultReason==0);
 elseif sc==5;assert(~reachedDrive&&state(1)==1&&~startOK);
 else
  expected=[6 6 3 2 2 2 2];if faultReason~=expected(sc-6);fprintf('Scenario %d unexpected fault %d, expected %d at tick %d\n',sc,faultReason,expected(sc-6),tick);end;assert(faultReason==expected(sc-6));
  faulted=ns;park=[1 0 1 0 0 1];good=[0 1 1 1 1];zero=[1 0 0];
  [x,~,~,~,~]=brake_sequence(faulted,0,1,good,park,zero);assert(x(1)==0);
  [x,~,~,~,~]=brake_sequence(x,0,0,good,park,zero);assert(x(1)==0);
  [x,~,~,~,~]=brake_sequence(x,0,1,good,park,zero);assert(x(1)==1);
 end
 fprintf('Scenario %d, profile %d, direction %+d: parked-after-transfer %d, run-state reached %d, latched reason %d.\n',sc,id,sig,seenParkAgain,reachedDrive,faultReason);
end
fclose(F);
