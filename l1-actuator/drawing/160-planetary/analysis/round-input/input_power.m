% Rear PCB, 160:1 joint. Voltages at J1/J2. External fixtures modeled separately.
clear
gear = 160;
torque = 220;
omega = 2*pi/60;
Jtotal = 100+10+3.55e-4*gear^2;
energy = 0.5*Jtotal*omega^2;
power = torque*omega;
Cnom = 3*470e-6;
Cmin = 0.8*Cnom;
Cmax = 1.2*Cnom;
% 20% initial tolerance and another 20% loss from the minimum initial value
% at the end of the catalog endurance test. This is a sensitivity case.
Caged = 0.8*Cmin;
fprintf('160:1 | 1 rpm | %.4f kg m^2 output referred | %.5f J | overhauling %.3f W.\n',Jtotal,energy,power);
for C=[Cmin Caged]
    vfinal = sqrt(54^2+2*energy/C);
    e56 = C*(56^2-54^2)/2;
    fprintf('C %.1f uF, full kinetic return from 54 V -> %.3f V. 54 to 56 V takes %.3f ms at 220 Nm continuously driving.\n',C*1e6,vfinal,1e3*e56/power);
    assert(vfinal>63 && vfinal<70);
end
% The actual R6:R7:R8 divider also discharges the bank.
Rbleed = 1/(1/30000+1/210000);
% 100-ohm 5% precharge example. Include the DC bleed and sense divider.
Rpre = 105;
Rload = 0.99*Rbleed;
Vss = 54*Rload/(Rpre+Rload);
tau = Cmax/(1/Rpre+1/Rload);
tpre = -tau*log(1-53/Vss);
tbleed = 1.01*Rbleed*Cmax*log(54/5);
fprintf('Precharge 100 ohm +/-5%% at 54 V: %.3f A, %.2f W initial max, %.3f J capacitor energy, %.3f s to 1 V mismatch.\n',54/95,54^2/95,Cmax*54^2/2,tpre);
% PM catalog limit per can at rated voltage after one minute, 20 C only.
% Used here as a constant-load sensitivity; startup and cold leakage need test.
vss_leak=(54/Rpre-3*0.001410)/(1/Rpre+1/Rload);
tpre_leak=-tau*log(1-53/vss_leak);
fprintf('Additional 1.410 mA constant per can: %.3f s to 1 V mismatch; measure startup leakage and close from measured bus differential.\n',tpre_leak);
fprintf('Installed DC paths %.0f ohm nominal; maximum modeled decay 54 to 5 V %.2f s. One open bleed resistor leaves divider-only %.1f s.\n',Rbleed,tbleed,1.01*210000*Cmax*log(54/5));
% 56 V sink threshold, +/-0.5 V bench allocation, 47 ohm +/-5%.
% Continuous regeneration plus uniform return of kinetic energy in tstop.
Pdump_min = 55.5^2/(47*1.05);
tstop = energy/(Pdump_min-power);
fprintf('External dump at 55.5 V, 49.35 ohm: %.2f W. Full uniform kinetic return plus continuous load requires stop >=%.2f ms with no capacitor credit.\n',Pdump_min,1e3*tstop);
% At the maximum trip threshold, integrate a worst-timing constant-power step
% with the bank initially at the chopper upper threshold and no sink until tdelay.
for delay_ms = [0.1 1 5]
    pulse_W = power+energy/0.010;
    peak_V = sqrt(56.5^2+2*pulse_W*delay_ms*1e-3/Caged);
    fprintf('10 ms uniform energy release, aged bank, %.1f ms dump delay: pre-switch peak %.3f V from 56.5 V.\n',delay_ms,peak_V);
end
assert(tpre<1 && tstop>0 && 5*42>power);
% DC-link carrier ripple for topology actually used, simultaneous min/max
% (center-aligned modulation), current constant over one switching period.
theta = (0:359)*pi/180;
axis_angle = [theta;theta-2*pi/3;theta+2*pi/3];
phase_R = 0.5*0.083*1.10*(1+0.00393*75);
phase_L = 0.5*0.00039*1.20;
flux = 1.10*17.1*sqrt(2/3)/(1000*(2*pi/60)*10);
kt = 0.2268;
bank_rms = zeros(1,3);
for mode=1:3
    irms=[torque/(gear*0.75*kt),torque/(gear*0.94^3*kt),12];
    rpm_max=[0 1 1];
    q=irms(mode)*sqrt(2);
    peak_ripple=0;
    for speed=[-rpm_max(mode) rpm_max(mode)]
        we=speed*gear*10*omega;
        for sense=[-1 1]
            i=sense*q;
            phase=-i*sin(axis_angle);
            volts=-we*phase_L*i*cos(axis_angle)-(phase_R*i+we*flux)*sin(axis_angle);
            for bus=[42 48 54]
                d=0.5+(volts-(max(volts)+min(volts))/2)/bus;
                assert(min(d(:))>=0.23 && max(d(:))<=0.77);
                idc=sum(d.*phase);
                e=(1-d)/2;
                second=zeros(1,numel(theta));
                for a=1:3
                    for b=1:3
                        second=second+phase(a,:).*phase(b,:).*min(d(a,:),d(b,:));
                    end
                    charge=sum(phase.*max(0,e(a,:)-e))-idc.*e(a,:);
                    peak_ripple=max(peak_ripple,2*max(abs(charge))/(20000*Cmin));
                end
                bank_rms(mode)=max(bank_rms(mode),max(sqrt(max(0,second-idc.^2))));
            end
        end
    end
    fprintf('Mode %d (hold/move/12 Arms stress), %.4f Arms phase, %.4f Arms bank, %.4f A at 40%% share, %.4f A at 50%%, %.2f mV capacitive p-p, max share at 2.2 A %.1f%%.\n',mode,irms(mode),bank_rms(mode),0.4*bank_rms(mode),0.5*bank_rms(mode),1000*peak_ripple,100*2.2/bank_rms(mode));
end
assert(bank_rms(2)>bank_rms(1) && bank_rms(3)>bank_rms(2));
% Parallel RLC supply network. Effective C, parasitics and asymmetry are
% deliberately selected sensitivities. Part-specific Z magnitudes at 100 kHz
% do not establish ESR, ESL or the impedances of the actual routed branches.
f=logspace(2,8,601);
w=2*pi*f;
for trial=1:3
    Rmat=[0.050 0.050 0.050;0.028 0.047 0.067;0.075 0.103 0.130];
    Lmat=1e-9*[50 50 50;30 55 95;30 55 95];
    Cmat=470e-6*[1 1 1;1.2 1 0.8;1.2 1 0.8];
    Ybank=zeros(3,numel(f));
    for k=1:3
        Ybank(k,:)=1./(Rmat(trial,k)+1i*(w*Lmat(trial,k)-1./(w*Cmat(trial,k))));
    end
    % Three parallel 1 uF pads with unverified total effective 1.5 uF.
    Ycer=1./(0.015+1i*(w*4e-9-1./(w*1.5e-6)));
    Ysource=1./(0.100+1i*w*2e-6);
    Z=1./(sum(Ybank)+Ycer+Ysource);
    Y20=1./(Rmat(trial,:)+1i*(2*pi*20000*Lmat(trial,:)-1./(2*pi*20000*Cmat(trial,:))));
    share=max(abs(Y20/sum(Y20)));
    high=f>=1e4 & f<=1e7;
    fh=f(high);
    [peakZ,ix]=max(abs(Z(high)));
    fprintf('Network trial %d: bulk-only 20 kHz max branch fraction %.3f; single-frequency stress projection %.3f Arms at 12 Arms command; terminal |Z| maximum %.3f ohm at %.1f kHz over 10 kHz..10 MHz.\n',trial,share,share*bank_rms(3),peakZ,fh(ix)/1e3);
end
fprintf('Measurements required: individual capacitor current spectrum, terminal impedance, stop-power waveform, dump latency and available sink, including cable/fixture and temperature.\n');
