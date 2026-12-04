% Earth-Moon L1 arm joint. Run from the project root using runmat --offline - < models/drive.m
% Peak-amplitude, motor-side dq; use Arms only for the manufacturer's Kt.
clear
torque = 220; reduction = 160; transmission = 0.75;
Irms = torque / (reduction * transmission * 0.252 * 0.90);
iq_req = sqrt(2)*Irms;
irated = 12; imax = 20;
vmin = 42; vmax = 54; vnom = 48;
spread_limit = 0.54; % provisional centered ADC aperture allocation
rpm = 1; pp = 10; wm = rpm*reduction*2*pi/60; we = pp*wm;
r25 = 0.083/2; lnom = 0.00039/2; lmin = lnom*0.8;
rmax = r25*1.10*(1+0.00393*(100-25));
rmin = r25*0.90*(1+0.00393*(-20-25));
% Cold Ke_LL,rms converted to phase, peak flux linkage.
psi = (17.1*sqrt(2/3))/(1000*2*pi/60*pp);
vsteady = sqrt((we*lnom*1.2*iq_req)^2+(rmax*iq_req+we*1.10*psi)^2);
Rds = 0.0045*1.8; % 25C maximum times hot design allowance; verify by test
Rsh = 0.010; Vaux = 12; Qg = 300e-9; Qgd = 45e-9; % IRLB4030; Qg is a full-swing test allocation
trtf = Qgd*(1/0.150+1/0.300); % first-order Miller estimate, typ Qgd
Ecap = 0.5*760e-12*vmax^2; Qrr = 210e-9; % allocation against 130 nC typical at 125C
Vdiode = 1.3; tdead = 400e-9; % combined deadtime budget, scope required
Rconn = 0.005; % placeholder equivalent resistance per phase: PCB + contacts
paux = 2; % assumed total DC input overhead, including aux supply + MCU
fs = [16000 20000 24000 32000]; N = length(fs);
% Triangle bound for center-symmetric SVPWM: VAN = (2*VA - VB - VC)/3.
% Bound each integrated leg ripple p-p by Vbus/(4*L*fs), apply triangle bound.
ripple = vmax ./ (3*lmin*fs);
pk_at_rating = sqrt(2)*irated + 0.5*ripple;
% Balanced phase currents: sum(abs(i)) <= 2 Ipk, any fixed electrical angle.
% Upper bound conduction on three low-side shunts throughout this low-speed
% envelope. Actual low-side duty approaches half at stall.
pvolt = vsteady / vmin; % floating neutral phase peak / Vdc
dmax = 0.5+sqrt(3)*pvolt/2; % maximum centered SVPWM duty steady state
sqsum = 3*Irms^2+3*(ripple/2).^2; % worst centered ripple variance allowance
pcond = Rds*sqsum;
pshunt = dmax*Rsh*sqsum;
pcopper = Rconn*sqsum;
poverlap = 0.5*vmax*2*iq_req*trtf*fs;
pdiode = 2*tdead*Vdiode*2*iq_req*fs;
parasitic = (6*Ecap+3*Qrr*vmax)*fs;
% TI DRV835x dual-supply dissipation equations 45 and 46. Quiescent in paux.
pgate = 3*Qg*fs*(2*Vaux+vmax);
pboard = pcond+pshunt+pcopper+poverlap+pdiode+parasitic+pgate+paux;
printfmt = '%5.1f   %7.3f    %7.3f    %7.3f    %7.3f\n';
fprintf('Drive target %.3f Arms / %.3f A dq peak. Speed %.2f electrical Hz.\n',Irms,iq_req,we/(2*pi))
fprintf('Worst modeled steady phase voltage %.3f Vpeak; available modulation %.3f Vpeak at 42V.\n',vsteady,spread_limit*vmin/sqrt(3))
fprintf('PWM kHz   dIpp A   rated pk A   PCB loss W   gate mA/side\n')
for k=1:N
    fprintf(printfmt,fs(k)/1000,ripple(k),pk_at_rating(k),pboard(k),1000*3*Qg*fs(k))
end
idx=2; % 20 kHz is the lowest screened point passing the 20 A ripple criterion
assert(pk_at_rating(idx)<imax && pk_at_rating(1)>imax)
assert(3*Qg*fs(idx)<0.020 && vsteady<spread_limit*vmin/sqrt(3))
fprintf('20kHz loss components W: FET %.2f, shunt %.2f, trace/contact %.2f, Miller %.2f, deadtime %.2f, Coss/Qrr %.2f, gate %.2f, auxiliary %.2f\n',pcond(idx),pshunt(idx),pcopper(idx),poverlap(idx),pdiode(idx),parasitic(idx),pgate(idx),paux)
% At stall, with i kept fixed at one angle, 3*Irms^2 is still sum(i^2).
% A protected locked-output fixture must confirm static torque per ampere.
pcu = 3*rmax*Irms^2;
pout = torque*rpm*2*pi/60;
% Worst centered full-modulation ripple allowance for winding copper only.
pwmcu = 3*rmax*(ripple(idx)/2)^2;
pinhold = pcu+pwmcu+pboard(idx);
pinmove = pinhold+pout/transmission;
pmean = 0.60*pinhold+0.20*pinmove+0.20*paux;
fprintf('Model budget: hold %.2f W (winding DC %.2f and generic ripple allowance %.2f); moving %.2f W in/%.2f W out, efficiency %.1f%%; weighted mean %.2f W.\n',pinhold,pcu,pwmcu,pinmove,pout,100*pout/pinmove,pmean)
fprintf('First-order fixed-angle single FET conduction %.2f W; single shunt %.2f W at 12 Arms, max modeled steady LS duty %.3f. Add switching/ripple and check package/board temperatures.\n',dmax*Rds*(sqrt(2)*irated)^2,dmax*Rsh*(sqrt(2)*irated)^2,dmax)
% Efficiency candidate: faster data-sheet gate setting. Equal gate charge,
% deadtime, and recovery assumed, so only Miller overlap changes here.
faster=Qgd*(1/0.300+1/0.600);
saving=poverlap(idx)*(1-faster/trtf);
fprintf('Start 150/300mA: %.0f ns estimated Miller sum. Trial 300/600mA: %.0f ns; potential %.2f W active / %.2f W duty average saving if scope and thermal tests pass.\n',1e9*trtf,1e9*faster,saving,0.80*saving)
% Exact integration at the six ideal switching edges (3 on rising half,
% then time-reversed). The phase-node voltage integral subtracts the
% neutral common-mode term. This gives representative, low-modulation
% ripple for the TARGET operating envelope; not used to size protection.
stepangle=pi/180; theta=0:stepangle:(2*pi-stepangle);
axes=[theta; theta-2*pi/3; theta+2*pi/3];
% R is held hot, L small for ripple and large for reactive voltage.
for spd=[0 1]
    vd=-spd*we*lnom*1.2*iq_req;
    vq=rmax*iq_req+spd*we*1.10*psi;
    volts=vd*cos(axes)-vq*sin(axes);
    ripplepk=0;
    for vbus=[vmin vmax]
        duty=0.5+(volts-(max(volts)+min(volts))/2)/vbus;
        edges=(1-duty)/2;
        for leg=1:3
            tt=edges(leg,:);
            accum=max(0,tt-edges)-duty.*tt;
            integral=accum-sum(accum)/3;
            ripplepk=max(ripplepk,max(max(abs(integral)))*vbus/(lmin*fs(idx)));
        end
    end
    fprintf('Ideal steady SVPWM, %d rpm, 360 angle samples: max phase ripple %.3f A p-p, corresponding upper copper addition %.3f W.\n',spd,2*ripplepk,3*rmax*ripplepk^2)
    assert(2*ripplepk<ripple(idx))
end
% Sampled dq controller screen. One full carrier delay, ZOH voltage,
% direct-Euler averaged plant, circular saturation, back-calculation.
% Independent corners: R, L, bus, speed sign, flux. -1/0/+1 rpm.
fsw = fs(idx); Ts = 1/fsw; wc = 2*pi*500;
kp = wc*lnom; ki = wc*r25*(1+0.00393*(65-25));
nr = 48; r=zeros(1,nr); l=r; w=r; ps=r; bus=r; h=0;
for rv=[rmin rmax]
  for lv=[lmin 1.2*lnom]
    for bv=[vmin vmax]
      for wv=[-we 0 we]
        for pv=[psi*(15.2/17.1)*0.90 psi*1.10]
          h=h+1; r(h)=rv; l(h)=lv; bus(h)=bv; w(h)=wv; ps(h)=pv;
        end
      end
    end
  end
end
assert(h==nr)
id=zeros(1,nr); iq=id; udi=id; uqi=id; ud=id; uq=id;
maxerr=0; ipk=0; maxd=0; vclip=0;
ref=0;
for n=1:8000
    % Use the 200 A/s commissioning slew in the reference implementation.
    % Maintain the first plateau before requesting a reversal at 180 ms.
    target = iq_req;
    if n<=40; target=0; end
    if n>3600; target=-iq_req; end
    ref = ref+min(max(target-ref,-200*Ts),200*Ts);
    ed=-id; eq=ref-iq;
    vd=kp*ed+udi-w.*lnom.*iq;
    vq=kp*eq+uqi+w.*(lnom.*id+psi);
    mag=sqrt(vd.^2+vq.^2);
    sc=min(ones(1,nr),spread_limit*bus./(sqrt(3)*max(mag,1e-8)));
    vclip=max(vclip,max(1-sc));
    % Use previous sampled command throughout this carrier.
    did=(ud-r.*id+w.*l.*iq)./l;
    diq=(uq-r.*iq-w.*(l.*id+ps))./l;
    id=id+Ts*did; iq=iq+Ts*diq;
    ud=vd.*sc; uq=vq.*sc;
    udi=udi+Ts*(ki*ed+wc*(ud-vd));
    uqi=uqi+Ts*(ki*eq+wc*(uq-vq));
    ipk=max(ipk,max(sqrt(iq.^2+id.^2)));
    maxd=max(maxd,max(abs(id)));
    if (n>=2800 && n<=3600) || n>=7400
        maxerr=max(maxerr,max(abs(iq-ref)));
    end
end
fprintf('Current loop Kp %.4f V/A, Ki %.2f V/(A s). %d corners, delayed averaged plant, 200 A/s command slew.\n',kp,ki,nr)
fprintf('Worst final-window iq error %.4f A, transient vector peak %.3f A, max |id| %.3f A, strongest saturation %.1f%%.\n',maxerr,ipk,maxd,100*vclip)
assert(maxerr<0.30 && ipk+0.5*ripple(idx)<imax)
fprintf('Drive model checks passed.\n')
