% Run from analysis/thermal: runmat --offline thermal.m
% c parameters documented in solve_point.m. Two boundary interpretations:
% regulated local mating face at 45 C, then a 45 C remote sink with a finite
% installation interface. 1e-4 K/W approximates an isothermal local face.
clear
c=[45 0.0001 2.13 12 0.50 2 2 1 7 0.75 1];
theta=0; angles=(0:5:355); n=length(angles); nr=18;
fprintf('Study 2 -- equilibrium and transients, temperatures degC, power W\n');
fprintf('Case      Mode worst-angle   Winding    Brake    FET   Shunt   Board  Driver   Local plate   Heat W\n');
for variant=1:2
    if variant==2; c(2)=0.20; end
    for mode=0:2
        if mode==1
            L=length(angles);
        else
            L=1;
        end
        states=zeros(nr,L); heats=zeros(1,L);
        limitsink=zeros(1,L);
        for j=1:L
            [T,M,rhs,q25,b,C,G]=solve_point(mode,angles(j),c);
            states(:,j)=T; heats(j)=sum(q25+b.*(T-25));
            assert(abs((T(18)-c(1))/c(2)-heats(j))<1e-5);
            % A positive definite heat-loss Jacobian is required for thermal
            % stability. All temperatures should rise with warmer boundaries.
            assert(min(eig(M))>0);
            boundary=zeros(nr,1); boundary(18)=1/c(2); sens=M\boundary;
            checkn=[1 2 3 6 7:12 13:15 16 17]';
            limit=[100 100 100 85 125*ones(1,6) 105*ones(1,3) 95 125]';
            limitsink(j)=min(c(1)+(limit-T(checkn))./sens(checkn));
        end
        [peakw,j]=max(max(states(1:3,:),[],1));
        fprintf('%5d %8d %8.0f %10.2f %8.2f %7.2f %7.2f %7.2f %7.2f %10.2f %9.2f\n',variant,mode,angles(j),peakw,max(states(6,:)),max(max(states(7:12,:))),max(max(states(13:15,:))),max(states(16,:)),max(states(17,:)),max(states(18,:)),max(heats));
        fprintf('  Limiting boundary %.2f C (motor 100, brake 85, FET/driver 125, shunt 105, board 95).\n',min(limitsink));
        if variant==1 && mode==1
            for q=1:6
                fprintf('  Q%d max %.2f C; ',q,max(states(6+q,:)));
            end
            fprintf('\n');
            tbase=states(:,j); theta=angles(j);
            [T,M,rhs,q25,b,C,G]=solve_point(1,theta,c);
            localheat=q25+b.*(T-25);
            fprintf('  At worst winding angle %.0f: U,V,W winding %.2f %.2f %.2f C / %.3f %.3f %.3f W.\n',theta,T(1),T(2),T(3),localheat(1),localheat(2),localheat(3));
            fprintf('  Same angle Q1..Q6 W: %.3f %.3f %.3f %.3f %.3f %.3f; board sources %.3f W (Qbank+shunts+PCB+driver)\n',localheat(7),localheat(8),localheat(9),localheat(10),localheat(11),localheat(12),sum(localheat(7:17)));
        end
    end
end
fprintf('Sensitivity cases, all at remote 45C except local45. Max over locked angle and steady 1rpm.\n');
fprintf('case lock_wdg motion_wdg lock_brake motion_brake worstFET worstBoard C\n');
configs=repmat(c,10,1);
configs(2,2)=0.0001;
configs(3,2)=0.40;
configs(4,3)=3.1;
configs(5,4)=100;
configs(6,5)=0.90;
configs(7,6)=10;
configs(8,7)=5;
configs(9,8)=2;
configs(10,11)=0.10;
for m=1:size(configs,1)
    cfg=configs(m,:);
    [Tm,M,rhs,q25,b,C,G]=solve_point(2,0,cfg);
    mx=[-999 -999 -999 -999];
    for j=1:n
        [T,M,rhs,q25,b,C,G]=solve_point(1,angles(j),cfg);
        mx=max(mx,[max(T(1:3)) T(6) max(T(7:12)) T(16)]);
    end
    fprintf('%3d %8.2f %8.2f %8.2f %8.2f %8.2f %8.2f\n',m,mx(1),max(Tm(1:3)),mx(2),Tm(6),max(mx(3),max(Tm(7:12))),max(mx(4),Tm(16)));
end
% Derive break-even remote-to-local series resistance for simultaneously
% meeting limits over all locked angles and cruise, directly from equivalent
% imposed-plate temperatures. Each case uses dT/dTplate and dQ/dTplate.
local=c; local(2)=0.0001; rmax=Inf; motorR=Inf; brakeR=Inf;
samples=[angles -1];
for j=1:length(samples)
    mode=1; th=samples(j);
    if th<0; mode=2; th=0; end
    [T,M,rhs,q25,b,C,G]=solve_point(mode,th,local);
    e=zeros(nr,1); e(18)=1/local(2); dT=M\e;
    Q=sum(q25+b.*(T-25)); dQ=sum(b.*dT);
    thresholds=[100 100 100 85 125*ones(1,6) 105*ones(1,3) 95 125]';
    ii=[1 2 3 6 7:12 13:15 16 17]';
    delta=(thresholds-T(ii))./dT(ii);
    allowed=(T(18)-45+delta*dT(18))./(Q+delta*dQ);
    rmax=min(rmax,min(allowed)); motorR=min(motorR,min(allowed(1:3)));
    brakeR=min(brakeR,allowed(4));
end
fprintf('REMOTE @45 C: max plate-to-sink R all screens %.4f K/W (motor %.4f, brake early thermostat %.4f). Paths/loads held fixed.\n',rmax,motorR,brakeR);
% Transient from a fully equilibrated parked state, then 30 min active hold
% (no physical slip), 30 min full-load cruise and one hour spring parking.
% Piecewise constant linear thermal dynamics, implicit Euler, 1s timestep.
fprintf('Transient, remote 45 C + 0.2 K/W: t_min mode WdgMax Brake FETmax Plate\n');
[T,M,rhs,q25,b,C,G]=solve_point(0,0,c);
dt=1; elapsed=0;
for mode=[1 2 0]
    [Tss,M,rhs,q25,b,C,G]=solve_point(mode,theta,c);
    H=diag(C/dt);
    A=(H+M)\H;
    if mode==0
        steps=[60 240 600 900 1800];
    else
        steps=[60 240 600 900];
    end
    for minutes_chunk=steps
        T=Tss+(A^minutes_chunk)*(T-Tss);
        elapsed=elapsed+minutes_chunk*dt;
        fprintf('%6.1f %4d %9.2f %8.2f %8.2f %8.2f\n',elapsed/60,mode,max(T(1:3)),T(6),max(T(7:12)),T(18));
    end
end
fprintf('Model residuals and stability checks passed.\n');
