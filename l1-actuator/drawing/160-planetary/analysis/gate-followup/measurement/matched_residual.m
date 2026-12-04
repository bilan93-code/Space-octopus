function [res, classification]=matched_residual(t,active,clamped,range,skew,amp_bound,charge_bound,peak_limit,charge_limit)
% t in seconds on an equal common grid; both currents in A, positive = reverse
% commutation polarity capable of carrying DC-link cross current. Correct fixed
% transducer and trigger delay before the call. Inputs are raw branch currents.
% range is a fixed [start,end] time window, not selected on observed residuals.
t=t(:); active=active(:); clamped=clamped(:); n=length(t);
assert(n>4 && length(active)==n && length(clamped)==n);
assert(all(isfinite(t)) && all(isfinite(active)) && all(isfinite(clamped)));
dt=(t(end)-t(1))/(n-1); assert(dt>0 && max(abs(diff(t)-dt))<dt*1e-5);
assert(range(1)<range(2) && range(1)>=t(1)+skew && range(2)<=t(end)-skew);
assert(all([skew amp_bound charge_bound]>=0) && peak_limit>0 && charge_limit>0);
idx=find(t>=range(1)-dt*1e-8 & t<=range(2)+dt*1e-8); tq=t(idx); assert(length(idx)>=3);
assert(abs(tq(1)-range(1))<dt*1e-5 && abs(tq(end)-range(2))<dt*1e-5);
% For an interpolated reference on the same sampling grid, extrema in delay lie
% at +/-skew or at a reference sample knot. Extrema are taken independently at
% each measurement time, conservatively enclosing one physical common offset.
shifts=unique([-skew,(ceil(-skew/dt):floor(skew/dt))*dt,skew]);
lowref=Inf*ones(size(tq)); highref=-Inf*ones(size(tq));
for j=1:length(shifts)
 ref=interp1(t,clamped,tq+shifts(j),'linear');
 assert(all(isfinite(ref)));lowref=min(lowref,ref);highref=max(highref,ref);
end
lo=active(idx)-highref-amp_bound; hi=active(idx)-lowref+amp_bound;
% Each sample represents the interval half way to its two neighbors. Under the
% linear-interpolant model, the active-minus-reference slew cannot exceed the
% sum of the two maximum absolute slopes. Expand and contract by the half-step
% bound to enclose positive charge and peak between observed samples, too.
% The caller must separately include calibrated analog bandwidth/aliasing error.
max_slew=max(abs(diff(active)))/dt+max(abs(diff(clamped)))/dt;
half_sample=max_slew*dt/2;
res=[max(0,max(lo)),max(0,max(hi)+half_sample),...
    max(0,trapz(tq,max(lo-half_sample,0))-charge_bound),...
    trapz(tq,max(hi+half_sample,0))+charge_bound];
% A comparison bounds additional current relative to a matched held-off control.
% It does not prove which internal device path carried an observed difference.
if res(1)>peak_limit || res(3)>charge_limit; classification='excess relative to control';
elseif res(2)<=peak_limit && res(4)<=charge_limit; classification='within stated detection limits';
else; classification='unresolved';end
end
