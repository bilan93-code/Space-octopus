function s=guard_boot()
% mode 0 latched, 1 inhibited/ready, 2 all-low priming, 3 regulating.
s.mode=0;s.seq=0;s.center=0;s.left=[0 0 0];s.right=[0 0 0];
s.integral=[0 0];s.ref=0;s.rate=0;s.caseId=-1;s.fault=1;
end
