% Deterministic reference tests. One scan is 10 ms; all inputs are synthetic.
ok=[0 1 1 1 1]; parked=[1 0 1 0 0 1]; preload=[1 0 1 0 1 0];
travel=[0 0 1 0 1 0]; released=[0 1 1 0 1 0];
zero=[1 0 0]; pull=[0 1 0]; hold_band=[0 0 1]; ramping=[0 0 0];
s=[0 0 0 4]; % initially fault-latched
[s,t,coil,motion,cm]=brake_sequence(s,1,1,ok,parked,zero); assert(s(1)==0 && ~coil && ~motion && t==0 && cm==0)
[s,t,coil,motion]=brake_sequence(s,0,1,ok,parked,zero); assert(s(1)==0 && ~coil)
[s,t,coil,motion]=brake_sequence(s,0,0,ok,parked,zero); assert(s(1)==0 && ~coil)
[s,t,coil,motion]=brake_sequence(s,0,1,ok,parked,zero); assert(s(1)==1 && t==0 && ~coil && ~motion)
[s,t,coil,motion]=brake_sequence(s,1,0,ok,parked,zero); assert(s(1)==2 && t==1 && ~coil && ~motion)
for k=1:9
    [s,t,coil,motion]=brake_sequence(s,1,0,ok,preload,zero); assert(s(1)==2 && ~coil)
end
[s,t,coil,motion]=brake_sequence(s,1,0,ok,[1 0 1 0 0 0],zero); assert(s(3)==0)
for k=1:10
    [s,t,coil,motion,cm]=brake_sequence(s,1,0,ok,preload,zero);
end
assert(s(1)==3 && coil && cm==1 && t==1 && ~motion)
% Mechanical and current pickup at 220–230 ms. An isolated sample at 200 ms
% is discarded after the missing-current sample at 210 ms.
for k=1:19
    [s,t,coil,motion,cm]=brake_sequence(s,1,0,ok,travel,ramping);
    assert(s(1)==3 && coil && cm==1 && ~motion)
end
[s,t,coil,motion]=brake_sequence(s,1,0,ok,released,pull); assert(s(3)==1 && ~motion)
[s,t,coil,motion]=brake_sequence(s,1,0,ok,released,ramping); assert(s(3)==0 && ~motion)
[s,t,coil,motion]=brake_sequence(s,1,0,ok,released,pull); assert(s(1)==3 && s(3)==1 && ~motion)
[s,t,coil,motion,cm]=brake_sequence(s,1,0,ok,released,pull);
assert(s(1)==8 && coil && cm==2 && t==1 && ~motion)
[s,t,coil,motion]=brake_sequence(s,1,0,ok,released,ramping); assert(s(1)==8 && ~motion)
for k=1:9
    [s,t,coil,motion,cm]=brake_sequence(s,1,0,ok,released,hold_band);
    assert(s(1)==8 && t==1 && ~motion && cm==2)
end
[s,t,coil,motion,cm]=brake_sequence(s,1,0,ok,released,hold_band);
assert(s(1)==4 && coil && motion && t==2 && cm==2)
[s,t,coil,motion]=brake_sequence(s,0,0,ok,[0 1 0 0 0 0],hold_band); assert(s(1)==5 && coil && ~motion && t==3)
for k=1:10
    [s,t,coil,motion]=brake_sequence(s,0,0,ok,released,hold_band);
end
assert(s(1)==6 && ~coil && t==1 && ~motion)
[s,t,coil,motion]=brake_sequence(s,0,0,ok,travel,ramping); assert(s(1)==6 && t==1)
for k=1:10
    [s,t,coil,motion]=brake_sequence(s,0,0,ok,preload,ramping); assert(s(1)==6 && t==1)
end
for k=1:10
    [s,t,coil,motion]=brake_sequence(s,0,0,ok,preload,zero);
end
assert(s(1)==7 && ~coil && t==4)
for k=1:10
    [s,t,coil,motion]=brake_sequence(s,0,0,ok,parked,zero);
end
assert(s(1)==1 && t==0 && ~coil && ~motion)
% Contradictory mechanical proof; missing release; stale feedback; unknown signed load;
% E-stop; slip; lost restraint; lost coil current; mutually contradictory current signals.
states=[4 0 0 0; 4 0 0 0; 3 2 0 0; 2 1 0 0; 4 0 0 0; 7 1 0 0; 1 0 0 0; 4 0 0 0; 8 0 0 0];
ins=[ok;ok;0 1 1 0 1;0 1 1 1 0;1 1 1 1 1;ok;0 1 0 1 1;ok;ok];
pr=[1 1 0 0 0 0;0 0 0 0 0 0;released;parked;released;1 0 1 1 0 0;parked;released;released];
currents=[hold_band;hold_band;pull;zero;hold_band;zero;zero;ramping;1 0 1];
reasons=[3 5 2 4 2 2 2 5 3];
for k=1:length(reasons)
    [s,t,coil,motion,cm]=brake_sequence(states(k,:),0,0,ins(k,:),pr(k,:),currents(k,:));
    assert(s(1)==0 && s(4)==reasons(k) && ~coil && ~motion && t==0 && cm==0)
    [s,t,coil,motion]=brake_sequence(s,0,0,ok,parked,zero); assert(s(1)==0 && ~coil)
end
[s,t,coil,motion]=brake_sequence([3 24 0 0],1,0,ok,travel,pull); assert(s(1)==0 && s(4)==6 && ~coil)
% A second otherwise-valid proof at 250 ms cannot extend the pulse.
[s,t,coil,motion,cm]=brake_sequence([3 24 1 0],1,0,ok,released,pull);
assert(s(1)==0 && s(4)==6 && t==0 && ~coil && ~motion && cm==0)
% Reject a selector still delivering pull-band current 250 ms after downshift.
[s,t,coil,motion,cm]=brake_sequence([8 23 0 0],1,0,ok,released,pull);
assert(s(1)==8 && t==1 && coil && ~motion && cm==2)
[s,t,coil,motion,cm]=brake_sequence([8 24 0 0],1,0,ok,released,pull);
assert(s(1)==0 && s(4)==5 && t==0 && ~coil && ~motion && cm==0)
% Keep motor preload and motion inhibit throughout the longer decay.
[s,t,coil,motion,cm]=brake_sequence([8 99 0 0],1,0,ok,released,ramping);
assert(s(1)==8 && t==1 && coil && ~motion && cm==2)
[s,t,coil,motion,cm]=brake_sequence([8 168 9 0],1,0,ok,released,hold_band);
assert(s(1)==4 && t==2 && coil && motion && cm==2)
[s,t,coil,motion,cm]=brake_sequence([8 169 9 0],1,0,ok,released,hold_band);
assert(s(1)==0 && s(4)==6 && t==0 && ~coil && ~motion && cm==0)
[s,t,coil,motion]=brake_sequence([7 299 0 0],0,0,ok,preload,zero); assert(s(1)==0 && s(4)==6)
[s,t,coil,motion]=brake_sequence([3 5 0 0],1,0,ok,[0 1 1 0 NaN 0],pull); assert(s(1)==0 && s(4)==1 && ~coil)
fprintf('PASS: late pull-in confirmed at 230 ms after a lost proof sample, 100 ms hold confirmation before motion, and pull de-energized on 250 ms timeout.\n');
fprintf('PASS: stationary reduced-current proof can continue past 1 s, with hard 1.70 s deadline and independent software check for persistent pull-band current at 250 ms after downshift.\n');
fprintf('PASS: supervised park/release and motor-to-brake load transfer, current-regulated pull-in/hold and measured coil off, dwell, contradictory feedback, unknown torque, emergency stop, slip, restraint loss, current faults, malformed input, and released-before-rearm latch.\n');
