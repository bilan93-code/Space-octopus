function [Teq,M,rhs,q25,b,C,G] = solve_point(mode,theta,c)
% Node order U,V,W winding hot sectors; stator/housing; gear; brake winding;
% Q1–Q6 junctions; three shunts; board; driver; local common baseplate.
n=18; plate=18; e=eye(n);
% c: remote sink T, plate-to-sink R, phase-to-housing R, sector coupling,
% housing-to-plate R, isolated-tab-to-plate R, PCB-to-plate R, switching
% multiplier, brake-coil-to-housing R, target transmission, PWM ripple
% fraction. Optional c(12) adds steady-equivalent repeated pickup copper W,
% c(13) supplies a parallel brake-to-plate R; c(14) sets hold-current upper A.
% c(15) optionally sets the reduction ratio for trade studies.
ratio=120;
if length(c)>=15
    ratio=c(15);
end
% Each edge joins named nodes; all conductances are positive in W/K.
f=[1 2 3  1 2 3  4 5 5 6  7:12  7:12  13:15  16 17];
t=[4 4 4  2 3 1  18 4 18 4  18*ones(1,6)  16*ones(1,6)  16 16 16  18 16];
r=[c(3)*[1.00 1.00 1.08] c(4)*ones(1,3) c(5) 1.5 0.8 c(9) ...
   c(6)*ones(1,6) 35*ones(1,6) 15*ones(1,3) c(7) 12];
if length(c)>=13 && isfinite(c(13))
    f=[f 6]; t=[t 18]; r=[r c(13)];
end
B=e(:,f)-e(:,t); G=B*diag(1./r)*B';
G(plate,plate)=G(plate,plate)+1/c(2);
C=[50 50 50 300 550 180 1.5*ones(1,6) 0.55*ones(1,3) 68 0.45 820]';
q25=zeros(n,1); b=zeros(n,1);
% Every source is q(T)=q25 + b*(T-25) in W. Sensor thermostat 85 C normal
% exclusion, motor hotspot limit 100 C, FET/driver screening ceilings 125 C.
q25(18)=1/0.90; % separate budget for brake electronics and 24 V conversion
q25(16)=2;       % bridge auxiliaries including MCU, mirrored from drive.m
if mode~=0
    % Active at either speed: brake MUST be electrically released, including
    % force/torque-control at zero rpm. Assume applied takeover only in park.
    I=220/(ratio*c(10)*(0.252*0.9));
    i=zeros(3,1); % overwritten with the instantaneous currents in locked mode
    if mode==2
        % Stationary-temperature cycle-average during motion. Include released
        % drag 0.010 Nm on the motor shaft above transmitted load.
        I=I+0.010/(0.252*0.9);
        i2=I^2*ones(3,1); iabs=(2/pi)*sqrt(2)*I*ones(3,1);
        dlow=0.557*ones(3,1); % allocate conservative shunt conduction
        q25(5)=220*(2*pi/60)*(1/c(10)-1)+0.010*ratio*(2*pi/60);
        q25(4)=0.5; % unmeasured speed-dependent iron/PWM/bearing allowance
    else
        i=sqrt(2)*I*cos((theta+[0;-120;120])*pi/180);
        i2=i.^2; iabs=abs(i);
        v=i*(0.083*1.1*(1+0.00393*75)/2);
        dlow=0.5-(v-(max(v)+min(v))/2)/42;
    end
    % The 54 V, 20 kHz and minimum phase L=156 uH sine-PWM envelope is
    % intentionally conservative. This follows drive.m's half-p-p squared
    % allocation; c(11) scales p-p current, not voltage, in sensitivities.
    dipp=c(11)*54/(3*156e-6*20000);
    ms=i2+(dipp/2)^2;
    q25(1:3)=ms*(0.083*1.10/2); b(1:3)=q25(1:3)*0.00393;
    coil_I=0.63;
    if length(c)>=14; coil_I=c(14); end
    q25(6)=coil_I^2*8.471*1.05*(1+0.00393*5); b(6)=coil_I^2*8.471*1.05*0.00393;
    if length(c)>=12
        q25(6)=q25(6)+c(12);
    end
    % Charge conversion heat, conservatively with hot-upper coil power.
    q25(18)=q25(18)+(q25(6)+75*b(6))*(1/0.90-1);
    for ph=1:3
        % Rds max measured at 25 C, hot allowance 1.8x at 125 C, piecewise
        % linear screen used here only for T>=25 C. The cold sensitivity
        % also uses this interpolation and needs cold hardware measurement.
        idx=7+2*(ph-1); duty=[1-dlow(ph); dlow(ph)];
        cond=ms(ph)*0.0045*duty;
        b(idx:idx+1)=0.008*cond;
        % Bound overlap & deadtime as in drive.m; skew switching heat to a
        % single MOSFET 75:25 (polarity interchanges on reversal); moving
        % case recovers equal shares at steady temperature.
        frac=0.5;
        if mode==1
            frac=0.50+0.25*sign(i(ph));
        end
        sw=0.5*54*iabs(ph)*450e-9*20000*c(8)+2*400e-9*1.3*iabs(ph)*20000;
        paras=(2*0.5*760e-12*54^2+210e-9*54)*20000;
        q25(idx:idx+1)=cond+sw*[frac;1-frac]+paras/2;
        sh=ms(ph)*dlow(ph)*0.010;
        q25(12+ph)=sh; b(12+ph)=sh*75e-6; % conservative positive TCR
    end
    % Layout copper/contact equivalent 5mOhm per phase at 85 C. This is a
    % heat budget, not the resistance of the three-terminal shared bus path.
    pcu25=sum(ms)*0.005/(1+0.00393*(85-25));
    q25(16)=q25(16)+pcu25; b(16)=pcu25*0.00393;
    q25(17)=1.404; % 3*300nC*20kHz*(2*12+54) per dual-supply drive budget
end
M=G-diag(b); rhs=q25-25*b; rhs(plate)=rhs(plate)+c(1)/c(2);
Teq=M\rhs;
end
