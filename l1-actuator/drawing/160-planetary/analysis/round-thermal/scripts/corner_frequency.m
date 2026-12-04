% Long-loop, high-Miller final coupon terminal energy per period at 20 kHz.
% Assign same adverse waveform to all three hard devices for a proof screen.
addpath('../../../../analysis/thermal');
d=round_sheet(4,9);
for fs=[10000 12000]
    for nom=[0 1]
        transfer=.65;if nom;transfer=.75;end
        pk=sqrt(2)*220/(160*transfer*.2268);ripple=54/(3*156e-6*fs);
        hard_w=11.28867*fs/20000*1.25*max(1,pk/11.432);
        rows=zeros(6,18);
        for j=1:6
            a=(j-1)*60;ph=pk*cosd(a+[0;-120;120]);source=zeros(6,2);
            for k=1:3
                ix=[2*k-1 2*k];p=ph(k)>=0;hard=[p;1-p];
                cond=.0045*(ph(k)^2+(ripple/2)^2)*(.557-6e-6*fs*hard);
                source(ix,1)=hard_w*hard+cond;source(ix,2)=.008*cond;
            end
            rows(j,:)=round_point(d,9,1,a,45,1,source,nom,fs,ripple);
        end
        r=max(rows,[],1);
        fprintf('Long-loop 6-angle lower-frequency screen %.0fkHz, transfer %.2f: FET %.3f PCB %.3f cap %.3f brake %.3f C, rejected %.3f W.\n',fs/1000,transfer,r(3),r(7),r(6),r(2),r(9));
    end
end
