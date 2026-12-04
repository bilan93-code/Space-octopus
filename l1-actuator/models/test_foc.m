% Software reference vectors; no hardware is driven.
st = [0 0 1 0];
[gate,d,s,o] = foc_step(st,false,true,true,0,0,1,[0 0 0],48,0,0);
assert(~gate && s(3)==0);
[gate,d,s,o] = foc_step(s,true,true,false,0,0,1,[0 0 0],48,0,40);
assert(gate && abs(s(4)-0.01)<1e-8 && d(2)>d(1) && d(1)>d(3));
for raw = 0:512:15872
    for direction = [-1 1]
        offs = 0.3;
        theta = mod(10*direction*raw*2*pi/16384-offs,2*pi);
        % Physical test vector with id=0, iq=8 A.
        v = -8*sin([theta,theta-2*pi/3,theta+2*pi/3]);
        [gate,d,t,o] = foc_step([0 0 0 8],true,true,false,raw,offs,direction,v,48,0,8);
        assert(gate && abs(o(1))<1e-8 && abs(o(2)-8)<1e-8 && max(abs(d-0.5))<1e-8);
    end
end
[gate,d,s,o] = foc_step(s,true,true,false,1000,0,1,[21 -11 -10],48,0,3);
assert(~gate && s(3)==1 && max(d)==0);
[gate,d,s,o] = foc_step(s,true,true,false,1000,0,1,[0 0 0],48,0,3);
assert(~gate && s(3)==1);
[gate,d,s,o] = foc_step(s,false,true,true,1000,0,1,[0 0 0],48,0,0);
assert(~gate && s(3)==0);
[gate,d,s,o] = foc_step(s,true,true,false,0,0,1,[0 0 0],55,0,0);
assert(~gate && s(3)==1);
[gate,d,s,o] = foc_step([0 0 0 0],true,false,false,0,0,1,[0 0 0],48,0,0);
assert(~gate && s(3)==1);
[gate,d,s,o] = foc_step([100 -100 0 0],true,true,false,0,0,1,[0 0 0],42,0,10);
assert(gate && min(d)>=0.229999 && max(d)<=0.770001 && max(d)-min(d)<0.540001);
fprintf('PASS: start, slew, 64 shaft-angle/direction vectors, duty headroom, overcurrent, bus, sensor and explicit rearm tests.\n');
% A saved state from the earlier gearbox must not enable an oversized command.
[gate,d,s,o] = foc_step([0 0 0 15.24],true,true,false,0,0,1,[0 0 0],48,0,16);
assert(~gate && s(3)==1 && max(d)==0);
current_cap = sqrt(2)*220/(160*0.75*0.2268);
for sign_cmd = [-1 1]
    [gate,d,s,o] = foc_step([0 0 0 sign_cmd*(current_cap-0.002)],true,true,false,0,0,1,[0 0 0],48,0,30*sign_cmd);
    assert(gate && abs(s(4)-sign_cmd*current_cap)<1e-10);
end
fprintf('PASS: 160:1 signed %.4f A peak command cap and invalid previous state.\n',current_cap);
