% Source calculations for the motor-side spring-applied duplex annular brake.
% RunMat 0.7.2. No empirical vacuum friction, fatigue, wear or magnetic
% properties are inferred from this calculation. See design.md for test gates.
T_out=220; ratio=120; static_transfer=0.75; factor=2;
required=factor*T_out/(ratio*static_transfer);
% Compression springs, all spring length parameters in mm.
ns=6; d=1.8; D=7.8; Na=5.75; Nt=Na+2; G=75500; % N/mm^2
k=G*d^4/(8*D^3*Na);
Lfree=19.40; Linstalled=16.50; xtol=0.12; wear=0.10;
k_tol=0.08; retention=0.90; Fparasite=8;
% The released position moves toward the spring seat (worst stack conservative).
g_closed_min=0.06; g_closed_max=0.10;
g_applied_nom=0.38; gap_tol=0.04; gap_max=g_applied_nom+gap_tol+wear;
stroke_max=gap_max-g_closed_min;
x0=Lfree-Linstalled;
Fmin_each=k*(1-k_tol)*(x0-xtol-wear)*retention;
Fhold=ns*Fmin_each-Fparasite;
Fmax_each=k*(1+k_tol)*(x0+xtol+stroke_max);
Fresist=ns*Fmax_each+Fparasite;
release_target=1.25*Fresist;
bind_margin=(Linstalled-xtol-stroke_max)-Nt*d;
C=D/d; Wahl=(4*C-1)/(4*C-4)+0.615/C;
tau_max=Wahl*8*Fmax_each*D/(pi*d^3);
ri=29; ro=48; rmean=(ri+ro)/2; rproof=37.0; mu=0.20; faces=2;
Farea_mm2=pi*(ro^2-ri^2);
Tbrake=faces*mu*Fhold*rproof/1000;
Toneout=faces*mu*((ns-1)*Fmin_each-Fparasite)*rproof/1000;
fprintf('Custom spring brake: %.3f Nm installed shaft proof threshold (2 x output torque).\n',required);
fprintf('Spring k %.2f N/mm; nominal preload %.2f N each; min remaining axial clamp %.1f N, opposing releasing force <=%.1f N; pull acceptance with margin %.1f N.\n',k,k*x0,Fhold,Fresist,release_target);
fprintf('Spring compressed-to-solid clearance %.2f mm, corrected maximum shear %.0f MPa.\n',bind_margin,tau_max);
fprintf('Track area %.1f mm2/face; operating mean radius %.2f mm; acceptance radius %.2f mm. Min/upper mean contact pressure %.3f/%.3f MPa (upper uses worst spring load).\n',Farea_mm2,rmean,rproof,Fhold/Farea_mm2,Fresist/Farea_mm2);
fprintf('Conditional friction torque %.3f Nm motor / %.1f Nm output; five-spring sensitivity %.3f Nm motor, excludes tilt effect. At 220 Nm proof with 2x factor min friction %.4f.\n',Tbrake,Tbrake*ratio*static_transfer,Toneout,required*1000/(faces*Fhold*rproof));
assert(Tbrake>=7 && Tbrake>required && bind_margin>1);
% Coil winding. Specify a round-wire max finished OD acceptance of 0.705mm.
layers=16; turns_per_layer=38; N=layers*turns_per_layer;
rwind_min=34.70; rwind_max=48.30; window_z=28.5; pitch=0.72;
radial_pack_tol=0.40; axial_pack_tol=0.60;
bare_mm=0.644; Acu=pi*bare_mm^2/4; Acu_window=(rwind_max-rwind_min)*window_z;
length_m=2*pi*(rwind_min+rwind_max)/2000*N + 1.5; % leads/crossovers
rho20=0.017241; R20=length_m*rho20/Acu; aCu=0.00393;
Tcold=-20; Thot=100; Rtol=0.05; Rline=0.30; Vswitch=0.30;
Rcold=R20*(1-Rtol)*(1+aCu*(Tcold-20));
Rhot=R20*(1+Rtol)*(1+aCu*(Thot-20));
Vmin=24*0.95; Vmax=24*1.05;
Ipk=1.60; Ihold=0.60; Itol=0.05; Ipk_max=Ipk*(1+Itol); Ipk_min=Ipk*(1-Itol);
Ihold_max=Ihold*(1+Itol); Ihold_min=Ihold*(1-Itol);
Vmargin=Vmin-Vswitch-Ipk_max*(Rhot+Rline);
assert(layers*pitch+radial_pack_tol<=rwind_max-rwind_min && turns_per_layer*pitch+axial_pack_tol<=window_z);
fprintf('Remaining winding fit beyond total pack tolerance: radial %.2f mm, axial %.2f mm.\n',rwind_max-rwind_min-layers*pitch-radial_pack_tol,window_z-turns_per_layer*pitch-axial_pack_tol);
assert(Vmin-Vswitch-Ipk_min*(Rhot+Rline)>0);
fprintf('Winding %d turns AWG22; %.3f mm^2 Cu; estimated %.2f m conductor; channel %.1f x %.1f mm; pack %.2f x %.2f mm and copper fill %.1f%%, mass %.3f kg.\n',N,Acu,length_m,rwind_max-rwind_min,window_z,layers*pitch,turns_per_layer*pitch,100*N*Acu/Acu_window,8960e-6*length_m*Acu);
fprintf('Coil R20 %.3f ohm nominal; cold min %.3f and hot max %.3f ohm (-20 to 100 C, +/-5%% R). Worst at 22.8 V and 100 C: margin %.3f V at +5%% pull command, %.3f V at -5%%. Full-on cold supply %.3f A nominally possible at rail max and min R.\n',R20,Rcold,Rhot,Vmargin,Vmin-Vswitch-Ipk_min*(Rhot+Rline),Vmax/Rcold);
% Magnetic lower-bound SCREEN. Acceptance allocations: 4% area unavailable,
% parasitic assembly gap <= 0.015 mm on EACH interface beyond measured
% mechanical separation; iron drop <= 100 A-turns in the whole flux path
% at required flux, and <=1.15x useful flux in limiting steel section.
% These are required material and assembly characteristics, not measurements.
mu0=4*pi*1e-7;
Ai=0.96*pi*(34^2-24^2)*1e-6; Ao=0.96*pi*(55^2-49^2)*1e-6;
Aequiv=1/(1/Ai+1/Ao); Across=2*pi*0.029*0.010*0.96;
steel_area=min([Across Ai Ao]); leakage=1.15; iron_mmf=100;
Bsteel_lim=1.30; phi_cap=Bsteel_lim*steel_area/leakage;
phi_req=sqrt(2*mu0*Aequiv*release_target);
fprintf('Magnetic circuit: effective pole areas %.0f/%.0f mm2, radial yoke/armature section %.0f mm2. Required useful flux %.3f mWb; required steel B incl leakage %.3f T, accept up to %.2f T for <=100 At total steel drop.\n',Ai*1e6,Ao*1e6,Across*1e6,phi_req*1000,leakage*phi_req/steel_area,Bsteel_lim);
for mode=1:2
    if mode==1
        g=gap_max; Imin=Ipk_min;
    else
        g=g_closed_max; Imin=Ihold_min;
    end
    geff=(g+0.015)*1e-3;
    NIneed=iron_mmf+geff*phi_req/(mu0*Aequiv);
    phi_use=min(phi_cap,mu0*Aequiv*(N*Imin-iron_mmf)/geff);
    force=phi_use^2/(2*mu0*Aequiv);
    fprintf('Mode %d (1 pull /2 hold): gap <=%.3fmm each, NI min %.1f At, required %.1f At for specified force, screening force %.1f N x%.2f required.\n',mode,g,N*Imin,NIneed,force,force/release_target);
    assert(force>release_target);
end
% Gap-only inductance envelope ignores nonlinear iron BH, leakage, eddies.
% For electronics sizing assume upper 1.30x geometric gap-only value.
% Two independent checks: full linear energy bound and flux-linkage test.
Lopen=N^2*mu0*Aequiv/(gap_max*1e-3);
Lclosed=N^2*mu0*Aequiv/(g_closed_min*1e-3);
Lalloc=1.30*Lclosed; Itrip=2.0;
Elinear=0.5*Lalloc*Itrip^2;
fprintf('Ideal no-iron-reluctance L: %.3f H open, %.3f H at minimum closed gap. 1.30x high estimate %.3f H; 2A linear stored-energy screen %.2f J. Measure nonlinear linkage & actual clamp energy.\n',Lopen,Lclosed,Lalloc,Elinear);
% At a fixed initial gap use an intentionally high constant L to screen
% the current rise. Real lambda(i,x) must be mapped. At release, gap closure
% adds flux linkage, so V = R*i + d(lambda)/dt, even at constant current.
Rseries=Rhot+Rline;
Vcoil_bus=Vmin-Vswitch;
Ifinal=Vcoil_bus/Rseries;
Lopen_upper=1.30*Lopen;
tpull_fixed_min=-Lopen_upper/Rseries*log(1-Ipk_min/Ifinal);
tpull_fixed_nom=-Lopen_upper/Rseries*log(1-Ipk/Ifinal);
headroom_min=Vcoil_bus-Ipk_min*Rseries;
extra_lambda=0.25; % V*s sensitivity only; stroke linkage is unmeasured
fprintf('Hot/low-bus steady ceiling %.3f A, headroom at nominal pull %.3f V. At fixed maximum gap only, using L=%.3f H, rise to %.2f/%.2f A screens at %.1f/%.1f ms.\n',Ifinal,Vcoil_bus-Ipk*Rseries,Lopen_upper,Ipk_min,Ipk,1000*tpull_fixed_min,1000*tpull_fixed_nom);
fprintf('With motion, an example additional %.2f V*s stroke linkage at %.3f V remaining would take %.1f ms more. This is a sensitivity, not a 250ms release proof.\n',extra_lambda,headroom_min,1000*extra_lambda/headroom_min);
Tplate=45; theta=7.5; tpeak=0.25; maxpullrate=2/60;
Ppk=Ipk_max^2*Rhot; Phold=Ihold_max^2*Rhot;
Pthermal=Phold+Ppk*tpeak*maxpullrate;
coldmargin=(Thot-Tplate)/Pthermal;
fprintf('Coil hot copper loss max: pull %.3fW (%.3f J per 250ms), release-hold %.3fW. Two pulls/min plus continuous hold: %.3f W. At measured winding/baseplate theta <=%.2f K/W, upper winding %.2f C. Max allowable theta %.2f K/W at 45 C baseplate and 100 C winding.\n',Ppk,tpeak*Ppk,Phold,Pthermal,theta,Tplate+theta*Pthermal,coldmargin);
assert(Tplate+theta*Pthermal<Thot);
% BOL minimum travel; require axial rotor centering +/-0.02 and each rubbing
% face <=0.035 mm total dynamic axial/runout/assembly deviation, temperature
% and vibration included. Upper limit released drag checked at 120 motor rpm.
mintravel=g_applied_nom-gap_tol-g_closed_max;
faceclear_min=0.5*mintravel-0.020-0.035; drag=0.010; motor_rpm=120;
dragloss=drag*motor_rpm*2*pi/60;
fprintf('BOL minimum lift %.3f mm; residual per-face clearance %.3f mm; drag acceptance <=%.3f Nm = %.3f W at cruise.\n',mintravel,faceclear_min,drag,dragloss);
assert(faceclear_min>0.05);
% Mean input screen; nominal released current regulation for fresh coil at 20 C.
% Assume 90% overall 24V supply efficiency, plus separate brake
% control and readout overhead budget of 1W downstream, always powered.
pactive=41.31; pmove=72.02; pidle=2; eff=0.90; house=1.0; move=0.20;
shaft_base_W=T_out*(2*pi/60)/0.75;
Tmotor=T_out/(ratio*0.75);
% Conservatively scale all non-shaft losses by current squared to account
% for increased current from the small specified motor-side released drag.
Pdrag_added=dragloss+(pmove-shaft_base_W)*((1+drag/Tmotor)^2-1);
Ptransition=Vmax*Ipk_max*tpeak*maxpullrate/eff;
fprintf('Additional moving input budget from shaft drag %.3f W. Pickup at <=2 attempts/min for 250ms: conservative extra source average <=%.3f W, <=%.0f spring cycles over 5 yr at this rate.\n',Pdrag_added,Ptransition,maxpullrate*5*365.25*24*3600);
for pcoil=[Ihold^2*R20 Phold]
    source_motion=pmove+(pcoil+house)/eff+Pdrag_added;
    source_park=pidle+house/eff;
    pmean=source_motion*move+source_park*(1-move);
    sameactive=0.60*(pactive+(pcoil+house)/eff)+move*source_motion+0.20*source_park;
    fprintf('Brake control+coil budget: %.3f W coil, %.3f W moving, %.3f W spring-parked, %.3f W mission mean. Same brake continuously released while holding/moving %.3f W mean. Includes 1 W downstream control and 90%% conversion; add transition and measured losses.\n',pcoil,source_motion,source_park,pmean,sameactive);
end
