% Eight-node hot start. Apply 220 N m at 1 output rpm after spring parking.
addpath('../../../../analysis/thermal');
f=fopen('transient.csv','w');
fprintf(f,'option,dt_s,capacity_scale,t_s,motor_C,housing_C,gear_C,brake_C,disc_surrogate_C,flange_C\n');
for id=[8 9]
    rcoil=7;eta=.94^3;current=.63;cycle=.655;board=13.769;ref=91.798;
    if id==9;rcoil=2.3;eta=.89^3;current=.699;cycle=.726;board=22.594;ref=73.636;end
    c=[45 .1 2.13 12 .5 2 2 1 rcoil eta 1 cycle Inf current 160];
    [~,~,~,o,b]=solve_point(2,0,c);
    e=eye(8);
    starts=[1 2 3 1 2 3 4 5 5 6 7];dest=[4 4 4 2 3 1 8 4 8 4 8];
    R=[2.13 2.13 2.13*1.08 12 12 12 .5 1.5 .8 rcoil .18];
    B=e(:,starts)-e(:,dest);G=B*diag(1./R)*B';G(8,8)=G(8,8)+10;
    q25=[o(1:6);board;o(18)-1];beta=[b(1:6);0;0];
    A=G-diag(beta);src=q25+beta*20;ss=A\src;
    parked=G\[zeros(6,1);3;1/.90-1];assert(abs(ss(6)+45-ref)<.003);
    fprintf('Option %d steady brake %.4f vs spatial %.3f C, hottest winding %.3f C, rejected %.3f W.\n',id,ss(6)+45,ref,max(ss(1:3))+45,10*ss(8));
    for pair=[1 .5;1 1;2 1;1 1.5]'
        dt=pair(1);sc=pair(2);
        C=sc*[50 50 50 300 550 180 260 400]';
        mat=diag(C/dt)+A;F=mat\diag(C/dt);v=mat\src;
        x=parked;t82=Inf;t85=Inf;maxerr=0;n=round(4*3600/dt);
        fprintf(f,'%d,%g,%g,0,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f\n',id,dt,sc,max(x(1:3))+45,x(4:8)+45);
        sample=zeros(1,4);
        for j=1:n
            prev=x;x=F*x+v;t=j*dt;
            rate=C.*(x-prev)/dt;heat=q25+beta.*(x+20);
            maxerr=max(maxerr,abs(sum(rate)+10*x(8)-sum(heat)));
            if isinf(t82) && x(6)+45>=82;t82=(t-dt)+dt*(82-45-prev(6))/(x(6)-prev(6));end
            if isinf(t85) && x(6)+45>=85;t85=(t-dt)+dt*(85-45-prev(6))/(x(6)-prev(6));end
            if mod(t,60)==0
                fprintf(f,'%d,%g,%g,%d,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f\n',id,dt,sc,t,max(x(1:3))+45,x(4:8)+45);
                s=find(t==[300 900 1800 3600]);if ~isempty(s);sample(s)=x(6)+45;end
            end
        end
        assert(maxerr<1e-8 && abs(x(6)-ss(6))<.1);
        fprintf('Option %d dt %.0f s, C x%.1f: coil 5/15/30/60 min %.2f/%.2f/%.2f/%.2f C; reaches 82/85 C at %.3f/%.3f min; 4 h %.3f C; max energy residual %.3g W.\n',id,dt,sc,sample,t82/60,t85/60,45+x(6),maxerr);
    end
end
fclose(f);
