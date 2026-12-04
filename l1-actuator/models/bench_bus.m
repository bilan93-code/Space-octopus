% Ground test fixture allocations, all powers are electrical unless labeled.
% Input brake is external; no credit taken for dissipation in the gearbox.
base_speed_rpm = 1;
arm_torque = 220;
reduction = 120;
inertia_load = 100;           % kg*m^2 at the output, chosen bench upper limit
inertia_motor = 3.55e-4;      % kg*m^2, Kollmorgen 3.550 kg*cm^2
inertia_other = 10;           % output-referred reserve for other rotating parts
speed = 2*pi*base_speed_rpm/60;
E = 0.5*(inertia_load+inertia_other+inertia_motor*reduction^2)*speed^2;
overhaul_W = arm_torque*speed;
Cbulk = 3*470e-6;
Cmin = 0.80*Cbulk; Cmax = 1.20*Cbulk;
busmax = 54; busmin = 42;
v_sinkloss = sqrt(busmax^2+2*E/Cmin);
fprintf('Chosen total output-referred inertia %.3f kg*m^2; kinetic energy at 1 rpm %.4f J.\n',inertia_load+inertia_other+inertia_motor*reduction^2,E);
fprintf('Ideal no-sink DC-link rise, 54 V start, all kinetic energy returned: %.2f V; indefinite driven load %.3f W.\n',v_sinkloss,overhaul_W);
% Protected source/sink at board terminals. Brake/load energy above the
% modeled mechanical envelope must be independently limited at the fixture.
Rpre = 100; reset_limit = 1;
imax = busmax/Rpre; ppeak = busmax^2/Rpre;
Epre = 0.5*Cmax*busmax^2;
settle_s = -Rpre*Cmax*log(reset_limit/busmax);
dvdt = busmax/(Rpre*Cmin)/1e6;
fprintf('100 ohm passive precharge: I0 %.3f A, initial %.2f W, %.3f J nominal worst one pulse, %.3f s to <1 V mismatch.\n',imax,ppeak,Epre,settle_s);
fprintf('Ideal initial slew %.6f V/us; must measure at VDRAIN, TI max 2 V/us.\n',dvdt);
vclamp = 56; Rdump = 47;
p_sink = vclamp^2/Rdump;
available_J = 0.5*Cmin*(vclamp^2-busmax^2);
fprintf('Independent 56 V fixture chopper with 47 ohm load: %.2f A and %.2f W while on; 54->56 V stores only %.4f J.\n',vclamp/Rdump,p_sink,available_J);
fprintf('Nominal 5 A returning capacity at %.0f V: %.0f W.\n',busmin,5*busmin);
assert(v_sinkloss > vclamp && v_sinkloss<100);
assert(p_sink>2*overhaul_W && dvdt<2);
