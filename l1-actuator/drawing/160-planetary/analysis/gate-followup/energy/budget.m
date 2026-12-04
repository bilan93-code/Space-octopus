% All electrical and thermal calculations below use the native RunMat runtime.
load('sheet.mat');evt=readmatrix('event-energies.csv');
P=19+(1:30);I49=eye(49);B=I49(:,7:12);sink=45;
fullH=d.H;board_operator=fullH(1:d.nb,:)*d.Kport;boardX=d.x;boardY=d.y;
select=[1:3 6 7:12 13:15 16 P(24:26)];
limit=[100*ones(3,1);82;125*ones(6,1);105*ones(3,1);125;85*ones(3,1);95*ones(d.nb,1)];
reserve=2;inflation=1.25;angles=0:2:358;n=numel(angles);
summary=zeros(4,20); budgets=zeros(4*n*6,12);sens=zeros(4*n,19);curves=zeros(4*6,6);
ncurve=0;cas=0;
for fs=[12000 20000]
for eta=[.75 .65]
    cas=cas+1;normal=double(eta>.7);peak=sqrt(2)*220/(160*eta*.2268);
    [ph,ms,dlo,source,shape,hard]=edge_inputs(eta,fs,0,evt);
    [~,~,~,G,qbase,bbase,capheat,rcap]=round_point(d,9,1,0,sink,1,source,normal,fs);
    scales=zeros(n,1);responses=zeros(n,7); worst_ratio=Inf;sign_min=Inf;
    for ia=1:n
        ang=angles(ia);
        [ph,ms,dlo,source,shape,hard]=edge_inputs(eta,fs,ang,evt);
        q=qbase;b=bbase;
        q(1:3)=ms*.083*1.1/2;b(1:3)=q(1:3)*.00393;
        q(13:15)=ms.*dlo*.010;b(13:15)=q(13:15)*.000075;
        q(7:12)=source(:,1);b(7:12)=source(:,2);
        M=G-diag(b);S=M\[q+b*(sink-25) B];
        T=[S(select,:);board_operator*S(P,:)];
        T(:,1)=T(:,1)+sink;T(15:17,1)=T(15:17,1)+rcap*capheat;
        slope=T(:,2:7);sign_min=min(sign_min,min(slope(:)));
        gain=slope*shape*(inflation*fs*1e-6);
        [a,k]=min((limit-reserve-T(:,1))./gain);assert(a>0 && min(gain)>0);
        scales(ia)=a;responses(ia,:)=T(k,:);
        x=NaN;y=NaN;if k>17;x=boardX(k-17);y=boardY(k-17);end
        srow=(cas-1)*n+ia;
        sens(srow,:)=[fs eta ang k x y limit(k) T(k,1) slope(k,:) a min(limit-reserve-T(:,1)) max(abs(M*S(:,1)-(q+b*(sink-25)))) min(gain) max(gain)];
        for j=1:6
            idx=(srow-1)*6+j;
            pair=a*shape(j);
            budgets(idx,:)=[fs eta ang j ph(ceil(j/2)) hard(j) shape(j) a pair pair/2 pair/2 inflation*fs*1e-6*pair];
        end
        if a<worst_ratio;worst_ratio=a;worst_k=k;worst_i=ia;end
    end
    raw=scales(worst_i);
    % Convergence comparison on nested even-degree samples; rounding/mesh
    % allowance is an explicit 2% reduction in the transferable release curves.
    coarse=min(scales(1:2:end));published=.98*raw;
    ang=angles(worst_i);[ph,ms,dlo,source,shape,hard]=edge_inputs(eta,fs,ang,evt);
    rise=inflation*fs*1e-6*shape*raw;
    exact=source;exact(:,1)=exact(:,1)+rise;
    [r,~,~]=round_point(d,9,1,ang,sink,1,exact,normal,fs);
    tgroups=[100 82 125 105 125 85 95]-reserve;
    [err,gid]=max(r(1:7)-tgroups);assert(abs(err)<1e-6 && r(17)<1e-7);
    exact(:,1)=source(:,1)+rise*1.01;
    rhi=round_point(d,9,1,ang,sink,1,exact,normal,fs);
    hi=max(rhi(1:7)-tgroups);assert(hi>0);
    exact(:,1)=source(:,1)+rise*.98;
    rlo=round_point(d,9,1,ang,sink,1,exact,normal,fs);
    lo=max(rlo(1:7)-tgroups);assert(lo<0 && sign_min>-.000001);
    summary(cas,:)=[fs eta peak ang worst_k gid raw coarse published err hi lo r(1:7) r(17)];
    knots=[.01 2.858 5.716 8.574 11.432 peak];
    for cur=knots
        en=interp1(evt(:,1),evt(:,5),cur,'linear');
        ea=published*max(18,en);eb=published*(12+.1*en);
        ncurve=ncurve+1;curves(ncurve,:)=[fs eta cur ea eb ea/2];
    end
    fprintf('fs %.0f, transfer %.2f, peak %.5f A, limiting angle %.0f degrees, node %.0f group %.0f, scale %.7f; 4deg %.7f, release %.7f, exact/101/98%% relative to target-2K %.9f/%.4f/%.4f K; balance %.3g W.\n',fs,eta,peak,ang,worst_k,gid,raw,coarse,published,err,hi,lo,r(17));
end
end
writematrix(summary,'summary.csv');writematrix(budgets,'angle-device.csv');writematrix(sens,'active-constraints.csv');writematrix(curves,'release-curves.csv');
