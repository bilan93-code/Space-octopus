% Low-speed arm-joint DC-link capacitor demand, 3 x 470 uF.
% See drive-controls.md and drive.m for motor and inverter assumptions.
irated=12; iq_req=sqrt(2)*220/(120*0.75*0.252*0.90);
we=2*pi*20; lnom=0.39e-3/2; rmax=0.083/2*1.10*(1+0.00393*(100-25));
psi=17.1*sqrt(2/3)/(1000*2*pi/60*10);
vmin=42; vmax=54; fsw=20000;
theta=(0:359)*pi/180; axes=[theta; theta-2*pi/3; theta+2*pi/3];
% DC-link capacitor RMS from centered-gate intersections: E[Si*Sj]=min(di,dj).
% All carrier AC drawn by capacitor bank, balanced sinusoidal currents. Cold
% source modeled as DC only. DC/ESR voltage step plus ESL spike are separate.
cbank_min=3*470e-6*0.8;
for command=[iq_req sqrt(2)*irated]
    caprms=0; vpp=0;
    for signq=[-1 1]
        q=command*signq; phase=-q*sin(axes);
        for signw=[-1 0 1]
            vd=-signw*we*lnom*1.2*q; vq=rmax*q+signw*we*1.10*psi;
            volts=vd*cos(axes)-vq*sin(axes);
            for busv=[vmin vmax]
                duty=0.5+(volts-(max(volts)+min(volts))/2)/busv;
                idc=sum(duty.*phase); edg=(1-duty)/2;
                second=zeros(1,length(theta));
                for a=1:3
                    for b=1:3
                        second=second+phase(a,:).*phase(b,:).*min(duty(a,:),duty(b,:));
                    end
                    charge=sum(phase.*max(0,edg(a,:)-edg))-idc.*edg(a,:);
                    vpp=max(vpp,2*max(abs(charge))/(fsw*cbank_min));
                end
                caprms=max(caprms,max(sqrt(max(0,second-idc.^2))));
            end
        end
    end
    fprintf('Link %.3f Arms equivalent: max modeled capacitor current %.3f Arms (%.3f A/cap equal, %.3f A/cap 50%% share), capacitive ripple %.3f V p-p, excludes ESR/ESL.\n',command/sqrt(2),caprms,caprms/3,caprms/2,vpp)
end
