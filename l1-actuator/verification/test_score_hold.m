% Software fixtures exercise the evidence scorer. No hardware evidence.
cases = zeros(24,14);
idx = 0;
for direction = [-1 1]
    for angle = 0:30:330
        idx = idx+1;
        cases(idx,:) = [direction,angle,223,2,95,2,45,0.3,5,0.7,0.04,17,0,48];
    end
end
assert(score_hold(cases));
v = cases; v(2,3) = 220.5; assert(~score_hold(v));
v = cases; v(14,5) = 99; assert(~score_hold(v));
v = cases; v(1,2) = 35; assert(~score_hold(v));
v = cases; v(13,13) = 1; assert(~score_hold(v));
v = cases; v(10,9) = 0.5; assert(~score_hold(v));
v = cases; v(1,14) = NaN; assert(~score_hold(v));
assert(~score_hold(cases(1:23,:)));
disp('PASS: synthetic hold-scorer checks (one nominal, seven rejection cases).');
