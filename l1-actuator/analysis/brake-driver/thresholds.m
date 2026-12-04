% Settled current regulation and independent shutoff estimates for the physical brake BOM.
% Each population corner is an allocation for a subsequent bench test, not a component guarantee.
clear
% +/-1% resistors, ±2% effective shunt incl thermal, INA240 gain ±0.25% and
% ±0.1 mV input error envelope. Ref and comparator allocations in README.md.
n=0:1023;  % eight independent network/logic variables plus gain and shunt corners
s=zeros(10,length(n));
for bit=1:10
    s(bit,:)=2*mod(floor(n/2^(bit-1)),2)-1;
end
r=[19100;29400;10000;634000];
g=zeros(4,length(n));
for j=1:4
    g(j,:)=1./(r(j)*(1+.01*s(j,:)));
end
gsum=sum(g);
ref=1.242+.044*s(5,:); vio=3.30*(1+.05*s(6,:));
% Separate output drop allocations for BR_PULL from MCU and BR_CHOP from comparator.
for mode=0:1
    sel=mode*vio+(1-2*mode)*.025*(1+s(7,:));
    gain=20*(1+.0025*s(9,:)); shunt=.030*(1+.020*s(10,:));
    for feedback=0:1
        fb=feedback*vio+(1-2*feedback)*.025*(1+s(8,:));
        th=(ref.*g(1,:)+sel.*g(2,:)+fb.*g(4,:))./gsum;
        imin=((th-.006)./gain-.00010)./shunt;
        imax=((th+.006)./gain+.00010)./shunt;
        edges(1,feedback+1)=min(imin); edges(2,feedback+1)=max(imax);
        if feedback==0
            low_min=imin; low_max=imax;
        else
            scopean=[min((low_min+imin)/2),max((low_max+imax)/2)];
        end
    end
    fprintf('Mode %d trough %.4f..%.4f A, peak %.4f..%.4f A, edge midpoint %.4f..%.4f A.\n',mode,edges(1,1),edges(2,1),edges(1,2),edges(2,2),scopean(1),scopean(2));
    if mode==1; possible_peak=edges(2,2); end
end
% Analytical monotonic trip extremes. Vtrip is proportional to R27/(R26+R27).
% Evaluate installed 10k plus practical alternative R26 values, 100k R27 unchanged.
% Two distinct envelopes: unscreened allocations above; measured tightly binned prototype.
% latter: Vref 1.242 +/-1%, shunt +/-1%, gain +/-0.25%, Vin_offset +/-0.10mV,
% trip offset +/-8mV incl temp, resistors +/-1%; commissioning measurements mandatory.
for envelope=1:2
    if envelope==1
        refl=1.198; refh=1.286; comp=.020; rsh_tol=.020;
    else
        refl=1.242*.99; refh=1.242*1.01; comp=.008; rsh_tol=.010;
    end
    fprintf('Policy %d: R26[kohm]  early[A]  late[A]  late+25us[A]  margin vs population pull peak[A]   same-board separation[A]\n',envelope);
    % True winding: 0.3 H differential inductance is an assumed minimum;
    % zero winding drop and 25.2 V upper-bound the added current during the lag.
    lag=25e-6; Lmin=.30; overshoot=25.2*lag/Lmin;
    for top=[10 11 12.1 12.4 12.7 13 14 15]
        bmin=100*.99/(100*.99+top*1.01);
        bmax=100*1.01/(100*1.01+top*.99);
        lo=((refl*bmin-comp)/(20*1.0025)-.0001)/(.030*(1+rsh_tol));
        hi=((refh*bmax+comp)/(20*.9975)+.0001)/(.030*(1-rsh_tol));
        % Shared TLV3011 reference, shunt, current amplifier, and comparator inputs.
        % A common shunt/INA offset cancels when comparing the thresholds on one board.
        vshared=(refh+refl)/2 + (refh-refl)/2*s(5,:);
        vpeak=(vshared.*g(1,:)+(vio-.025*(1+s(7,:))).*g(2,:)+(vio-.025*(1+s(8,:))).*g(4,:))./gsum;
        same=min((vshared*bmin-comp-vpeak-.006)./(gain.*(.030*(1+rsh_tol))));
        fprintf('          %5.1f     %.4f    %.4f      %.4f     %+.4f                 %.4f\n',top,lo,hi,hi+overshoot,lo-possible_peak,same);
        if envelope==1 && top==10; assert(hi>2); end
    end
end
