% Final -1.5 V coupon, power hold, conservative triangular ripple envelope.
addpath('../../../../analysis/thermal');
data=readmatrix('event-energies.csv');current=data(:,1)';energy=data(:,5)';
d=round_sheet(4,9);
fprintf('Actual routed pour map and thermal ECO, 220 Nm lock, 45 C remote, 25%% added to measured-in-model per-edge energy.\n');
waveform=0;if exist('specific_ripple','var');waveform=1;end
for fs=[10000 12000]
    for nominal=[0 1]
        transfer=.65;if nominal;transfer=.75;end
        I=220/(160*transfer*.2268);pk=sqrt(2)*I;
        % 5-degree sweep, checked against coarser angle results.
        angles=(0:5:355)';if waveform;angles=(0:10:350)';end;ph=pk*cosd(angles+[0 -120 120]);
        watts=1.25*fs*1e-6*reshape(interp1(current,energy,max(current(1),abs(ph(:))),'linear'),numel(angles),3);
        ripple=54/(3*156e-6*fs);
        if waveform;ripple=.24447*10000/fs;if nominal;ripple=.21250*10000/fs;end;end
        cond=.0045*.557*(ph.^2+(ripple/2)^2);
        diode=2*400e-9*1.3*abs(ph)*fs;
        r=zeros(numel(angles),18);
        for j=1:numel(angles)
            source=zeros(6,2);
            for k=1:3
                a=[2*k-1 2*k];p=ph(j,k)>=0;
                source(a,1)=cond(j,k)+watts(j,k)*[p;1-p]+diode(j,k)*[1-p;p];source(a,2)=.008*cond(j,k);
            end
            r(j,:)=round_point(d,9,1,angles(j),45,1,source,nominal,fs,ripple);
        end
        v=max(r,[],1);co=max(r(1:2:end,:),[],1);
        fprintf('%.0f kHz, static transfer %.2f, I %.3f Arms; bound ripple %.3f App / max command+half ripple %.3f A, ',fs/1000,transfer,I,ripple,pk+ripple/2);
        fprintf('motor %.3f brake %.3f FET %.3f shunt %.3f driver %.3f cap %.3f PCB %.3f plate %.3f C, heat %.3f W. ',v(1:9));
        fprintf('Margins FET/PCB/cap %.3f/%.3f/%.3f K; angular grid %.0f vs %.0f deg maximum difference %.4f K; residual %.3g W.\n',125-v(3),95-v(7),85-v(6),angles(2)*2,angles(2),max(v(1:8)-co(1:8)),v(17));
    end
end
