% Engineering target, trial coupon modulus values, SI units.
outer=.0030; postclear=.00245; hole=.0027; Etube=2.5e9; hpad=.0001;
Atube=pi*(outer^2-postclear^2); Ab=pi*(outer^2-hole^2);
for Epad=[2 5 10 15 30]*1e6
 kb=1/(.0069/(Etube*Atube)+hpad/(Epad*Ab)); kt=1/(.0081/(Etube*Atube)+hpad/(Epad*Ab));
 fprintf('Trial face E=%.0f MPa, apparent two-face incremental K %.3f MN/m per guided station; lower/upper %.3f/%.3f MN/m.\n',Epad/1e6,(kt+kb)/1e6,kb/1e6,kt/1e6);
end
fprintf('PCB annular bearing area %.2f mm2, tube transverse section %.2f mm2, %.2f mm to metal shoe, %.2f mm to copper keepout, %.2f mm /side post running clearance.\n',Ab*1e6,Atube*1e6,sqrt(2^2+2.5^2)-outer*1e3,3.45-outer*1e3,(postclear-.00230)*1e3);
for pre=[12 20 30 40 60]; fprintf('Per-face preload %.0f N: nominal pressure %.2f MPa, assumed 15 MPa face secant compression %.1f%%.\n',pre,pre/Ab/1e6,100*pre/Ab/15e6);end
