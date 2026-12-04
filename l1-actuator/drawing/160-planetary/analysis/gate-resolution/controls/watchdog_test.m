% Software mirror of the independent, non-CPU watchdog at the timer boundary.
count=0;
for rate=[12000 20000]
 p=guard_profile(rate); s=struct('mode',3,'center',2^32-50);
 assert(~guard_watchdog(s,p,mod(s.center+p.sampleOffset+p.readDeadline,2^32)));
 assert(guard_watchdog(s,p,mod(s.center+p.sampleOffset+p.readDeadline+1,2^32)));
 assert(~guard_watchdog(s,p,mod(s.center-p.period,2^32)));
 assert(guard_watchdog(s,p,mod(s.center-p.period-1,2^32)));
 assert(guard_watchdog(s,p,NaN));
 s.mode=1;assert(~guard_watchdog(s,p,NaN));count=count+6;
end
fprintf('%d independent deadline, wrap, premature schedule, corrupt-clock and disabled-state checks passed.\n',count);
