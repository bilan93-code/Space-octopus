function [allow,cap,blendProof,crest,minimumTorque,lookaheadCap]=transfer_gate(p,route,rpm,loadNm,fixtureNm,reserveNm,takeUpProved,curveProved,thermalProved,moveSign,rpmSlew,retainedRef)
% Checked one-direction fixture route. Each row covers an entire speed interval:
% [rpmLo rpmHi minTransfer maxShaftDragNm capAtLo capAtHi maxPhysicalPhaseApk loadSign motionSign].
% Curves include worst opening/closing, both thermal endpoints and fixture metrology.
allow=false;cap=0;blendProof=0;crest=0;minimumTorque=0;lookaheadCap=0;
if p.rate~=12000 || ~any(p.caseId==[3 4]) || size(route,2)~=9 || size(route,1)<1 || any(~isfinite(route(:))) || ...
 any(~isfinite([rpm loadNm fixtureNm reserveNm takeUpProved curveProved thermalProved moveSign rpmSlew retainedRef])) || ...
 any([takeUpProved curveProved thermalProved]~=0 & [takeUpProved curveProved thermalProved]~=1) || ...
 ~thermalProved || ~any(moveSign==[-1 1]) || rpmSlew<0 || reserveNm<0 || rpm*moveSign < -1e-8 || ...
 abs(rpm)>route(end,2)+1e-8 || route(1,1)~=0 || abs(route(end,2)-1)>1e-8 || ...
 (fixtureNm~=0 && ~takeUpProved) || (~curveProved && ~takeUpProved)
 return
end
% Credited support is measured signed torque, not restraint availability.
needed=abs(loadNm-fixtureNm)+reserveNm; minimumTorque=Inf;nextCap=Inf;
 lookahead=rpmSlew*(.010+p.T); % motion possible before next supervisor update and one carrier commit
for b=1:size(route,1)
 z=route(b,:);a=z(1);d=z(2);lo=z(5);hi=z(6);
 if d<=a || z(3)<=0 || z(3)>1 || z(4)<0 || z(7)<=0 || z(7)>15 || z(8)~=sign(loadNm) || z(9)~=moveSign || ...
 min(lo,hi)<=0 || max(lo,hi)>p.maxIq+1e-8 || (b>1 && (abs(a-route(b-1,2))>1e-8 || abs(lo-route(b-1,6))>1e-8))
  return
 end
 elevated=max(lo,hi)>p.motionIq+1e-8;
 if elevated && (~curveProved || d>.25+1e-8); return; end
 if z(7)<(sqrt((max(lo,hi)+.095)^2+1.15^2)+(4/3)*.192527)/.995+.675;return;end
 if abs(hi-lo)*rpmSlew/(d-a) > p.slew;return;end
 c=min(lo,hi); errorA=(4/3)*.192527; gain=.005; peak=(sqrt((c+.095)^2+1.15^2)+errorA)/(1-gain);
 floorQ=(c-.095)*cosd(5)-1.15*sind(5)-errorA-gain*peak;
 shaft=.2268*floorQ/sqrt(2)-z(4); floorTorque=160*z(3)*shaft;
 % A fallback without a characterized transfer curve may only credit actual specimen fixture support.
 % In that case no unknown gearbox torque can carry any part of the supported load prospectively.
 if ~curveProved
  if abs(loadNm-fixtureNm)>.001 || reserveNm>0;return;end
  floorTorque=0;
 end
 minimumTorque=min(minimumTorque,floorTorque);
 if floorTorque<needed;return;end
 left=max(a,abs(rpm)-lookahead);right=min(d,abs(rpm)+lookahead);
 if left<=right
  f1=(left-a)/(d-a);f2=(right-a)/(d-a);nextCap=min([nextCap,lo+(hi-lo)*f1,lo+(hi-lo)*f2]);
 end
 if abs(rpm)>=a-1e-8 && abs(rpm)<=d+1e-8
  frac=max(0,min(1,(abs(rpm)-a)/(d-a)));cap=lo+(hi-lo)*frac;crest=z(7);
  blendProof=double(cap>p.motionIq+1e-8);
 end
end
if cap<=0 || abs(retainedRef)>cap+1e-8;cap=0;blendProof=0;crest=0;return;end
lookaheadCap=min(cap,nextCap);
if ~curveProved
 if abs(retainedRef)>1e-8;cap=0;blendProof=0;crest=0;return;end
 cap=0;blendProof=0;lookaheadCap=0; % The external fixture carries and moves the load; motor command stays zero.
end
allow=true;
end
