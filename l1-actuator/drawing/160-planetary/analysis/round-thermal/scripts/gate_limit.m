addpath('../../../../analysis/thermal');
d=round_sheet(4,9);limits=[100 82 125 105 125 85 95];
labels={'motor','brake','FET','shunt','driver','capacitor','PCB'};
for mode=[1 2]
    th=0;if mode==1;th=0:10:350;end
    ratio=Inf;owner=0;angle=0;
    for a=th
        low=round_point(d,9,mode,a,45,1,1e-9); high=round_point(d,9,mode,a,45,1,1);
        % Component T affine in event energy at fixed angle (Rds linear);
        % hot-member max is convex. Chord interpolation is conservative.
        frac=(limits-low(1:7))./(high(1:7)-low(1:7));
        [v,k]=min(frac);if v<ratio;ratio=v;owner=k;angle=a;end
    end
    assert(ratio>0 && ratio<1);
    check=round_point(d,9,mode,angle,45,1,ratio);
    assert(all(check(1:7)<=limits+.01));
    fprintf('Mode %d, all-leg peak-event admissible reference <=%.3f uJ before 25%% added uncertainty, %.3f W/event stream at 20 kHz before 25%%. Limiting %s, adverse electrical angle %.1f deg, reinserted %.3f C.\n',mode,ratio*390.59494,ratio*390.59494*.02,labels{owner},angle,check(owner));
end
