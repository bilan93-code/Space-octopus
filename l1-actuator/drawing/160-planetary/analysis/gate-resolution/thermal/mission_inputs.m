% RunMat engineering assumptions for the ground candidate.
% Carrier 0 denotes halted PWM with bias electronics still alive.
fs=[0;10000;12000;20000];span=14.1;Qg=.865e-6;local_eff=.70;primary_eff=.85;
P1=3.3*2.4e-3;P2=span*1.8e-3;Ps=span*Qg*fs;
% Remote prototype bias + six independent monitor supplies. Include monitor
% output rail loading in external efficiency losses, without double counting
% local monitor heat already reserved with the protection circuitry.
idle=.100;monitorIso=.158/6;monitorSplit=.0675/6;monitorLogic=.026/6;
converter=2*idle+(P2+Ps+monitorIso+monitorSplit)*(1/local_eff-1)+(P1+monitorLogic)*(1/primary_eff-1);
local=P1+P2+Ps+converter;safety=.30+max(1.0,1.404*fs/20000);
pd=[fs Ps P1+zeros(size(fs)) P2+zeros(size(fs)) converter local 6*local safety 6*local+safety];
writematrix(pd,'driver-inputs.csv');
for k=1:length(fs)
 fprintf('Carrier %.0f: gate loop %.5f, tile + external bias sensitivity %.5f W/channel, six %.5f, CSA/protection placeholder %.5f, combined allocation incl external bias %.5f W.\n',fs(k),Ps(k),local(k),pd(k,7),safety(k),pd(k,9));
end
T=220;N=160;kt=.252*.9;fbamp=.02;offset=.050;eps_angle=5;
eta=[.75;.65;.94^3;.89^3];mode=[1;1;2;2];drag=.010*(mode==2);
I=(T./(N*eta)+drag)/kt;pk=sqrt(2)*I;
% Bound all three direct CSA phase measurements, dq projection and ±5 degrees.
g=.005;e=(4/3)*.192527;ang=5;
cmin=(pk+e/(1-g))/(cosd(ang)-g/(1-g));cmd=ceil(100*cmin)/100;
hi=(cmd+e)/(1-g);
qmin=cmd*(cosd(ang)-g/(1-g))-e/(1-g);Tlow=(kt*qmin/sqrt(2)-drag).*N.*eta;
Rll=.083*1.1*(1+.00393*75);copper=1.5*Rll*I.^2;
r=[mode eta I pk cmd hi Tlow copper];writematrix(r,'torque-inputs.csv');
for k=1:4
 fprintf('Mode %.0f transfer %.6f current %.4f Arms, peak %.4f A, provisional command %.4f Apk, resulting high %.4f Apk, low torque %.4f Nm, 100C Cu %.4f W.\n',mode(k),eta(k),I(k),pk(k),cmd(k),hi(k),Tlow(k),copper(k));
end
