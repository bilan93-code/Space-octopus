% Blackout: clamp release, armature travel then a finite friction rise.
% Vary inductance, off-time, remanence, bypass and measured sliding torque.
% Helper integrates output drift/ramp/constant-braking exactly, checks work.
function [angle,heat,stime]=stop_motion(J,load,torque,delay,ramp)
    w0=2*pi/60; w1=w0+load*delay/J;
    q1=w0*delay+.5*load/J*delay^2;
    % First root in ramp of w=w1+load*t/J - torque*t^2/(2*J*ramp)
    tzero=ramp*load/torque+sqrt((ramp*load/torque)^2+2*J*ramp*w1/torque);
    t=min(ramp,tzero);
    q2=w1*t+.5*load*t^2/J-torque*t^3/(6*J*ramp);
    heat2=torque/ramp*(w1*t^2/2+load*t^3/(3*J)-torque*t^4/(8*J*ramp));
    w2=max(0,w1+load*t/J-torque*t^2/(2*J*ramp));
    if t<ramp
        t3=0; q3=0;
    else
        t3=J*w2/(torque-load); q3=.5*w2*t3;
    end
    heat=heat2+torque*q3; angle=q1+q2+q3; stime=delay+t+t3;
    assert(abs(heat-.5*J*w0^2-load*angle)<1e-6*(1+heat));
end
mu0=4*pi*1e-7; N=608; Ai=.96*pi*(34^2-24^2)*1e-6;
Ao=.96*pi*(55^2-49^2)*1e-6; Ae=1/(1/Ai+1/Ao);
% SMA: initial g=0.06 and Fspring_net=518.7 N combine conservative independent corners.
% Assume 10% of minimum spring force available through motion after chosen threshold,
% which requires explicit fixture evidence; weakest spring force at contact=475.4 N.
Fcontact=475.41; Fr=518.7; move_mass_hi=1.30; dist=.46e-3;
f_accel=.10*Fcontact; t_mech=sqrt(2*dist*move_mass_hi/f_accel);
fprintf('From zero velocity, <=%.2f ms armature crossing conditional on >=%.1f N net throughout %.2f mm and mass <=%.2f kg.\n',1e3*t_mech,f_accel,dist*1e3,move_mass_hi);
fprintf('Blackout at 1 rpm. Load 220 Nm. Tested dynamic torque floor 330 Nm REQUIRED; here it is an assumption.\n');
fprintf('Example armature from 0.63 A, fixed-gap L, zero diode drop, 5 ms gate delay, 20 ms linear torque ramp; J=10.\n');
for resid=[0 80 240]
    ith=.06e-3/N*sqrt(2*(Fr-f_accel-resid)/(mu0*Ae));
    for bank=[0 32.3]
        for L=[1 4 9.125]
            tdec=L/(6.78+bank)*log(.63/ith);
            delay=.005+tdec+t_mech;
            [q,h,ts]=stop_motion(10,220,330,delay,.020);
            fprintf('remanence %.0f N bank %.1f ohm L %.3f H ith %.4f A decay %.1f ms onset %.1f ms stop %.2f deg heat %.1f J time %.3f s\n',resid,bank,L,ith,tdec*1000,delay*1000,q*180/pi,h,ts);
        end
    end
end
fprintf('Permissible electrical/mechanical total delay to first sliding torque for allocated output angle (negative means even zero delay fails).\n');
for J=[10 50 115.112]
    for T=[275 330 440]
        for ramp=[.005 .020 .050]
            budgets=zeros(1,3); id=0;
            for deg=[1 2 5]
                id=id+1; lo=0; hi=1;
                [qlo,dummy1,dummy2]=stop_motion(J,220,T,0,ramp);
                if qlo>deg*pi/180
                    budgets(id)=-1;
                else
                    for i=1:25
                        t=.5*(lo+hi); [q,dummy1,dummy2]=stop_motion(J,220,T,t,ramp);
                        if q>deg*pi/180
                            hi=t;
                        else
                            lo=t;
                        end
                    end
                    budgets(id)=lo*1000;
                end
            end
            fprintf('J %7.3f T %.0f ramp %.0f ms; onset budget ms for 1,2,5 deg: %.2f %.2f %.2f\n',J,T,ramp*1000,budgets(1),budgets(2),budgets(3));
        end
    end
end
fprintf('Brake torque <=220 Nm cannot arrest a sustained 220 Nm overrun in this positive-speed model.\n');
fprintf('Inverted load caps under representative switching delays, 330 Nm full torque, 20 ms ramp.\n');
for J=[10 50 115.112]
    for delay=[.009 .020 .060 .210 .465]
        for deg=[1 2 5]
            lo=0; hi=329.999;
            [q0,tmp1,tmp2]=stop_motion(J,0,330,delay,.020);
            if q0>deg*pi/180
                cap=-1;
            else
                for n=1:24
                    load=.5*(lo+hi);
                    [q,tmp1,tmp2]=stop_motion(J,load,330,delay,.020);
                    if q>deg*pi/180
                        hi=load;
                    else
                        lo=load;
                    end
                end
                cap=lo;
            end
            fprintf('J %.3f onset %.0f ms allocation %.0f deg maximum constant overrun %.2f Nm (-1 = even 0 Nm exceeds).\n',J,delay*1000,deg,cap);
        end
    end
end
