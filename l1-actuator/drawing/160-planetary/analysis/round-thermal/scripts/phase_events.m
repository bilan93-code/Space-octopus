% Coupled phase-resolved power from the 28 switching study JSON waveforms.
addpath('../../../../analysis/thermal');
data=readmatrix('event-energies.csv');current=data(:,1)';drivers={'static54','slow','mild08','coupon15'};
d=round_sheet(4,9);
groups=1:size(data,2)-1;
if exist('only_coupon','var');groups=4;end
normal_transfer=0;
if exist('rated_coupon','var');groups=4;normal_transfer=1;end
if normal_transfer
    fprintf('Actual pour map and thermal ECO, rated transfer, adverse trace/brake, remote 45C, 25%% added to every turn-on+off event.\n');
else
    fprintf('Actual pour map, thermal ECO, adverse transfer/trace/brake, remote 45C, 25%% added to every turn-on+off event.\n');
end
for id=groups
    energy=data(:,1+id)';
    assert(all(diff(energy)>0)); % microjoules of switching energy per leg
    for mode=[1 2]
        I=220/(160*.65*.2268);
        if mode==2;I=220/(160*.89^3*.2268)+.010/.2268;end
        if normal_transfer;I=220/(160*.75*.2268);if mode==2;I=220/(160*.94^3*.2268)+.010/.2268;end;end
        phases=sqrt(2)*I*cosd((0:359)'+[0 -120 120]);
        watts=.02*1.25*reshape(interp1(current,energy,max(current(1),abs(phases(:))),'linear'),360,3);
        vec=zeros(360,6);vec(:,1:2:5)=watts.*(phases>=0);vec(:,2:2:6)=watts.*(phases<0);
        angles=0:10:350;if mode==2;angles=0;end
        rows=zeros(numel(angles),18);
        for j=1:numel(angles)
            per=vec(angles(j)+1,:)';if mode==2;per=mean(vec,1)';end
            % Add DC channel loss once and budget quiet diode deadtime. Native
            % events have already had the six-microsecond on interval removed.
            pk=sqrt(2)*I;ph=pk*cosd(angles(j)+[0;-120;120]);
            ms=ph.^2+(54/(3*156e-6*20000)/2)^2;
            quiet=double(ph<0);aa=abs(ph);
            if mode==2;ms=I^2*ones(3,1)+(54/(3*156e-6*20000)/2)^2;quiet=.5*ones(3,1);aa=(2/pi)*pk*ones(3,1);end
            source=zeros(6,2);
            for k=1:3
                a=[2*k-1 2*k];cond=.0045*ms(k)*.557;
                diode=2*400e-9*1.3*aa(k)*20000;
                source(a,1)=per(a)+cond+diode*[quiet(k);1-quiet(k)];
                source(a,2)=.008*cond;
            end
            rows(j,:)=round_point(d,9,mode,angles(j),45,1,source,normal_transfer);
        end
        v=max(rows,[],1);
        fprintf('%s mode %d, I %.3f Arms, peak switching max single %.3f W / full-bridge max %.3f W / mean %.3f W, ',drivers{id},mode,I,max(max(vec)),max(sum(vec,2)),mean(sum(vec,2)));
        fprintf('motor/brake/FET/shunt/driver/cap/PCB/plate %.3f ',v(1));fprintf('%.3f ',v(2:8));
        fprintf('rejected %.3f W, board %.3f W, residual %.3g W.\n',v(9),v(10),v(17));
    end
end
if normal_transfer
    r=zeros(36,18);
    for j=1:36
        % Final real coupon's adverse long-loop/elevated-Miller test, 11.289
        % W at 11.432A and 20kHz. Deliberately give this to all three hard
        % legs with 25% reserve. The 6 us on interval is counted once.
        r(j,:)=round_point(d,9,1,10*(j-1),45,1,11.28867/(390.59494*.02),1);
    end
    u=max(r,[],1);fprintf('Worst coupon terminal-event screen, rated transfer at lock: FET %.3f PCB %.3f cap %.3f plate %.3f, heat %.3f W.\n',u(3),u(7),u(6),u(8),u(9));
end
