function [r,field,qout]=round_point(d,case_id,mode,th,sink,operating_bank,pulse_bound,normal_transfer,fsw,ripple_pp_override)
% 19 local solid nodes and 30 resolved sheet/plate ports.
port=19+(1:30);N=49;e=eye(N);f=zeros(1,0);t=f;rr=f;
if nargin<6;operating_bank=0;end
if nargin<7;pulse_bound=0;end
if nargin<8;normal_transfer=0;end
if nargin<9;fsw=20000;end
adverse=case_id==3 || case_id==5 || case_id==6 || case_id==9;
eta_static=.75; eta_moving=.94^3; ov=1; amps=.63; addcoil=.655;
Rcoil=7; Rpost=4.2; Rtab=7.5; trace=1; Rbody=12;
if adverse
    eta_static=.65; eta_moving=.89^3; ov=2; amps=.699; addcoil=.726;
    Rpost=6; Rtab=12; trace=1.6; Rbody=18;
end
if case_id==5 || case_id==6 || case_id==9;Rcoil=2.3;Rpost=4.2;Rtab=5;end
if case_id==6 || case_id==9;Rpost=2.2;Rtab=4.5;end
if normal_transfer;eta_static=.75;eta_moving=.94^3;end
transfer=eta_static;if mode==2;transfer=eta_moving;end
% The shared actuator loss kernel includes temperature coefficients,
% worst-case current ripple, dead time, Qoss/Qrr, copper, shunt and charge pump.
c=[sink .1 2.13 12 .5 2 2 ov Rcoil transfer 20000/fsw addcoil Inf amps 160];
if nargin>=10;c(11)=ripple_pp_override/(54/(3*156e-6*20000));end
[~,~,~,old,bold]=solve_point(mode,th,c);
% Windings, housing, gear, brake; mount shell and gear through flange port.
f=[1 2 3 1 2 3 4 5 5 6];
t=[4 4 4 2 3 1 port(30) 4 port(30) 4];
rr=[2.13*[1 1 1.08] 12 12 12 .5 1.5 .8 Rcoil];
for leg=1:3
    ir=16+leg;idx=6+[2*leg-1 2*leg];
    f=[f idx idx ir 12+leg];t=[t ir ir port(idx-6) port(26+leg) port(6+leg)];
    rr=[rr Rtab Rtab 35 35 Rpost 15];
end
f=[f 16];t=[t port(10)];rr=[rr Rbody];
B=e(:,f)-e(:,t);G=B*diag(1./rr)*B';G(port,port)=G(port,port)+d.Kport;
q=zeros(N,1);b=q;q(1:15)=old(1:15);b(1:15)=bold(1:15);q(16)=old(17)*fsw/20000;
q(port(30))=old(18)-1; % upstream conversion heat is deposited on the plate
q(port(16:20))=[.23;.12;.05;.28;.32]; % all 1 W brake electronics on PCB
q(port([10 21 22 23]))=2*[.1;.35;.35;.20]; % all 2 W aux incl. remote MCU budgeted locally
% Distribute copper/contact losses between five heavy terminals and both
% halves of each bridge. Measurement of individual copper nets is required.
paths=[1:6 11:15];shares=[.08 .08 .08 .08 .08 .08 .12 .10 .10 .10 .10]';
q(port(paths))=q(port(paths))+trace*(old(16)-2)*shares;
b(port(paths))=b(port(paths))+trace*bold(16)*shares;
capheat=zeros(3,1);
if mode~=0
    I=220/(160*transfer*.2268)+(mode==2)*.010/.2268;
    bank=.43*I; esr=.06;split=[.4;.3;.3];if adverse;split=[.5;.25;.25];esr=.12;end
    if operating_bank
        bank=1.7543*I/(220/(160*.75*.2268));
        if mode==2;bank=3.2061*I/(220/(160*.94^3*.2268)+.010/.2268);end
    end
    capheat=esr*(bank*split).^2;q(port(24:26))=capheat;
    if numel(pulse_bound)==12
        % Preassembled switch heat intercepts at 25 C and temperature slopes.
        q(7:12)=pulse_bound(:,1);b(7:12)=pulse_bound(:,2);
    elseif pulse_bound>0
        % 390.59494 uJ measured in the native 11.432 A cell over one complete
        % hard on/off event incl. 6 us on-state, 20 kHz and 25% margin. Credit
        % that 6 us against duty here. All three legs simultaneously take the
        % peak event in this upper screen; 2-level switching partitions hard
        % and quiet devices by current polarity, with reversal in motion.
        pk=sqrt(2)*I; pmax=pulse_bound*.00039059494*20000*1.25*max(1,pk/11.432);
        ph=pk*cos((th+[0;-120;120])*pi/180);ms=ph.^2+(54/(3*156e-6*20000)/2)^2;
        share=double(ph>=0); if mode==2;ms=I^2*ones(3,1)+(54/(3*156e-6*20000)/2)^2;share=.5*ones(3,1);end
        for k=1:3
            a=6+[2*k-1 2*k];hard=[share(k);1-share(k)];
            cond=.0045*ms(k)*(.557-.12*hard);
            q(a)=pmax*hard+cond;b(a)=.008*cond;
        end
    end
end
% Solve using rise above the sink for accurate residuals.
M=G-diag(b);rhs=q+b*(sink-25);u=M\rhs;T=u+sink;
qp=d.Kport*u(port);field=d.H*qp+sink;
qout=q+b.*(T-25);
err=max(abs(M*u-rhs));bal=abs(sum(d.gout.*(field-sink))-sum(qout));
assert(err<1e-7 && bal<1e-6);
% Test stability in the passive-heat-capacity model from minimum stiffness.
if nargin>=9
    [~,p]=chol((M+M')/2);assert(p==0);lambda_min=NaN;
else
    lambda_min=min(eig((M+M')/2));assert(lambda_min>0);
end
board=field(1:d.nb);pl=field(d.nb+1:end-1);
[tmax,im]=max(board);xx=d.x;yy=d.y;
% Core-to-can/PCB resistance is unknown. Use a 20 K/W core-to-local-board
% screen, with 35 K/W in the adverse cases.
rcap=20;if adverse;rcap=35;end
capcore=max(T(port(24:26))+rcap*capheat);
% Maximum Qs and shunts are actual package nodes; BR_Q1 and BR_Q2 are
% represented only by sheet footprint and their lumped auxiliary allocations.
r=[max(T(1:3)) T(6) max(T(7:12)) max(T(13:15)) T(16) capcore ...
   tmax max(pl) sum(qout) sum(qout([7:16 port(1:26)])) T(4) T(5) ...
   max(T(17:19)) xx(im) yy(im) err bal lambda_min];
end
