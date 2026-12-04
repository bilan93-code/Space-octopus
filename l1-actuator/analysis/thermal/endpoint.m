% Inspect worst-case candidate contacts during each energized operation.
for current=[0.63 0.699]
    cycle_watts=0.655;
    if current>0.63; cycle_watts=0.726; end
    c=[45 .1 2.13 12 .5 6 2 2 2.30 .70 1 cycle_watts Inf current];
    for mode=[1 2]
        [T,M,rhs,q25,b,C,G]=solve_point(mode,60,c);
        fprintf('At 45 C, Rplate 0.10, Rcoil/shell 2.30: I %.3f mode %d, brake %.3f motor %.3f hottest FET %.3f shunts %.3f driver %.3f plate %.3f; heat %.3f W.\n',current,mode,T(6),max(T(1:3)),max(T(7:12)),max(T(13:15)),T(17),T(18),sum(q25+b.*(T-25)));
    end
end
