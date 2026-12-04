% Verified broad-route import; native board lines and actual copper endpoints.
lines=strsplit(fileread('motor-power.copper'),sprintf('\n'));
rho=1.7241e-8*(1+.00393*(85-20)); tOut=63; tIn=31.5; % um, finished design allowances
sOut=rho*1e9/tOut;sIn=rho*1e9/tIn; % milliohms per square
pN={'PH_U','PH_V','PH_W'}; pL={'F.Cu','In3.Cu','B.Cu'}; main=zeros(3,3); cross=zeros(3,3); neck=zeros(3,3); ls=zeros(3,1); bus_bank=zeros(3,1); bus_feeds=zeros(3,1); zone=0; ft=0; total=0; nvia=0;
for k=1:numel(lines)
    t=char(strtrim(lines{k}));
    if strncmp(t,'via ',4), nvia=nvia+1;end
    if strncmp(t,'pour ',5), zone=zone+1;end
    if strncmp(t,'track ',6)
    ix=strfind(t,'width = ');w=sscanf(t(ix(1)+8:end),'%f',1);
    ix=strfind(t,'from = [');coords=sscanf(t(ix(1)+8:end),'%f, %f], to = [%f, %f]');assert(length(coords)==4);
    l=norm(coords(3:4)-coords(1:2));ft=ft+1;total=total+l;
    toks=strsplit(t,' ');n=char(toks{2});lay=char(toks{7});lay=lay(1:end-1);
    ph=find(strcmp(pN,n),1);ll=find(strcmp(pL,lay),1);
    if ~isempty(ph) && ~isempty(ll)
        if abs(w-3.2)<.01 || abs(w-2.6)<.01, main(ph,ll)=main(ph,ll)+l;
        elseif abs(w-2.4)<.01, cross(ph,ll)=cross(ph,ll)+l;
        elseif abs(w-1.6)<.01 || abs(w-1.55)<.01, neck(ph,ll)=neck(ph,ll)+l;end
    end
    lo=find(strcmp({'LS_U','LS_V','LS_W'},n),1);if ~isempty(lo),ls(lo)=ls(lo)+l*sOut/w;end
    if strcmp(n,'VBUS') && strcmp(lay,'B.Cu')
        if abs(w-4)<.01
            x=coords(1);if x< -22.751,ii=1;elseif x<14.249,ii=2;else,ii=3;end
            bus_bank(ii)=bus_bank(ii)+l;
        elseif abs(w-3.2)<.01
            % Each supplemental branch starts at a high-side PTH back escape.
            if norm(coords(1:2)-[-24;16.9])<.001,branch=1;elseif norm(coords(1:2)-[12;16.9])<.001,branch=2;elseif norm(coords(1:2)-[-6;-4.1])<.001,branch=3;end
            bus_feeds(branch)=bus_feeds(branch)+l;
        end
    end
    end
end

assert(max(abs(main(:,2)-[27.8387;34.7582;67.8595]))<.001);assert(abs(main(3,3)-70.0941)<.001);assert(norm(bus_feeds-[25.4233;28.9512;29.5156])<.001);assert(zone==7);
fprintf('Native motor power subset: %d track segments (%.2f total mm), %d vias, %d pours. Outer/inner sheets at 85C and 90%% finished nominal copper: %.5f/%.5f mOhm/sq.\n',ft,total,nvia,zone,sOut,sIn);
f=fopen('power-paths.csv','w');fprintf(f,'phase,front_trunk_mm,inner_trunk_mm,back_trunk_mm,Q_high_source_to_motor_mOhm,Q_low_drain_to_motor_mOhm,low_source_to_shunt_mOhm\n');
phaseR=zeros(3,2);
for j=1:3
    % FET lead-centres, tapped 9.46-mm bridge crossbar. Each F/In3 connects
    % separately to both through-hole package pads and through-hole terminal.
    G=zeros(5,5);
    for layer=1:2
        if layer==1,s=sOut;tap=4;else,s=sIn;tap=5;end
        assert(abs(neck(j,layer)-5.54)<1e-8);assert(abs(cross(j,layer)-9.46)<1e-8);
        G=link(G,1,tap,s*(neck(j,layer)/2/1.6+2.96/2.4));
        G=link(G,2,tap,s*(neck(j,layer)/2/1.6+6.50/2.4));
        if main(j,layer)>0,G=link(G,tap,3,s*main(j,layer)/3.2);end
    end
    if main(j,3)>0,G=link(G,2,3,sOut*(neck(j,3)/1.55+main(j,3)/2.6));end
    use=[1 2 4 5]; G=G(use,use);
    for idx=1:2,i=zeros(4,1);i(idx)=1;v=G\i;phaseR(j,idx)=v(idx);end
    fprintf(f,'%s,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f\n',pN{j},main(j,:),phaseR(j,:),ls(j));
end
fclose(f);
% Supplemental bus conductors only, in parallel with the VBUS zone. Includes
% each 1.55-mm back-pad neck. Q5 joins Q1 at its back neck endpoint.
Rb=3.1/1.55*sOut;branch=bus_feeds*sOut/3.2;bankTo=cumsum(bus_bank)*sOut/4;
rVB=[Rb+branch(1);bankTo(2)+branch(2)+Rb;Rb+branch(3)+branch(1)];
fprintf('Entry to CB1/CB2/CB3 positive back-trace section lengths = %.2f / %.2f / %.2f mm (4mm wide), cumulative resistances %.3f / %.3f / %.3f mOhm; plane in parallel.\n',bus_bank,bankTo);
fprintf('Upper FET Q1/Q3/Q5 positive supply explicit back-copper resistances = %.3f / %.3f / %.3f mOhm, excluding parallel In2 sheet and contacts.\n',rVB);
fprintf('High source->U/V/W terminal %.3f / %.3f / %.3f mOhm. Low drain->U/V/W terminal %.3f / %.3f / %.3f mOhm. Low source->shunt %.3f / %.3f / %.3f mOhm.\n',phaseR(:,1),phaseR(:,2),ls);
% Low side shunt returns use eight PTH vias. Full-board barrel gives upper DC
% resistance for F->In1 (0.16mm dielectric). No pad/neck/dispersion assumption.
pl=.020;len=1.80; A=pi*((.35/2+pl)^2-(.35/2)^2);rbar=rho*1e6*len/A;
fprintf('One 0.35mm/20um plated barrel full thickness resistance %.4f mOhm; eight ideal parallel %.4f mOhm, J at 20A %.2f A/mm2. One layer 1.55mm x 63um neck J at 11.432/20A %.1f / %.1f A/mm2.\n',rbar,rbar/8,20/8/A,11.432/(1.55*.063),20/(1.55*.063));
assert(max(phaseR(:))<9); assert(min(bankTo)>0);
fprintf('Command upper FET endpoint-to-terminal phase branch drops at 11.432A: %.1f / %.1f / %.1f mV.\n',11.432*phaseR(:,1));
% Fixed-angle phase current split, near half carrier duty during slow motion.
ip=11.432;theta=(0:359)'*pi/180;I=ip*cos(theta+[0 -2*pi/3 2*pi/3]);assert(max(abs(sum(I,2)))<1e-10);
Ravg=mean(phaseR,2);watts=(I.^2)*(Ravg/1000);wlows=.5*(I.^2)*(ls/1000);
fprintf('Phase links only, all 3 at 220Nm: DC 50%%-duty vector loss %.3f..%.3f W by rotor angle (%.3fW mean); low-source/shunt links add %.3f..%.3f W. Leads, shunt element, plane and terminal contact excluded.\n',min(watts),max(watts),mean(watts),min(wlows),max(wlows));
% Branch ripple sensitivity: illustrative C, ESR, and ESL at each can; shares
% are AC magnitudes and need not sum to unity when phases differ.
f=fopen('capacitor-sharing.csv','w');fprintf(f,'frequency_Hz,scenario,maximum_branch_fraction,ratedMotion_A,fullStress_A\n');
for freq=[20000 100000]
    for j=1:3
        if j==1, esr=[35 35 35];cap=[470 470 470];ind=[10 10 10];rss=[.5 .5 .5];nm='matched';end
        if j==2, esr=[28 38.5 38.5];cap=[564 423 423];ind=[5 15 15];rss=[.3 1.5 1.5];nm='moderate';end
        if j==3, esr=[20 47 47];cap=[564 376 376];ind=[5 35 35];rss=[.3 2.5 2.5];nm='spread';end
        z=(esr+rss)*.001+1i*(2*pi*freq*ind*1e-9-1./(2*pi*freq*cap*1e-6));y=1./z;share=max(abs(y/sum(y)));
        fprintf(f,'%d,%s,%.5f,%.5f,%.5f\n',freq,nm,share,share*3.206,share*5.525);
    end
end
fclose(f);
function a=link(a,i,j,R)
    g=1/R;a(i,i)=a(i,i)+g;a(j,j)=a(j,j)+g;a(i,j)=a(i,j)-g;a(j,i)=a(j,i)-g;
end
