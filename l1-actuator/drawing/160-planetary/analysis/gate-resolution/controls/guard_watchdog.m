function expired=guard_watchdog(s,p,tick)
% Independent implementation in hardware must clear the gate-enable latch
% even if the ADC interrupt or firmware never runs. tick is a uint32 timestamp.
expired=false;
if s.mode==2 || s.mode==3
 if ~isscalar(tick) || ~isfinite(tick) || tick<0 || tick>=2^32 || tick~=fix(tick)
  expired=true; return
 end
 relative=mod(tick-s.center+2^31,2^32)-2^31;
 expired=relative>p.sampleOffset+p.readDeadline || relative < -p.period;
end
end
