% Join unloaded native terminal/rail observations to independent original CLI measures.
x=dlmread('cases.csv',',',1,2); w=dlmread('readout.csv',',',1,1);
labels=strsplit(strtrim(fileread('cases.csv')),sprintf('\n'));
ids=regexp(fileread('readout.csv'),'(?m)^(r[0-9][0-9]),','tokens');
b=readmatrix('../energy/release-curves.csv');assert(size(x,1)==24 && size(w,1)==24);
results=fopen('results.csv','w');fprintf(results,'id,scenario,phase_A,static_transfer,quiet_die_max_V,quiet_pin_max_V,quiet_die_min_V,quiet_pin_min_V,active_die_max_V,active_pin_max_V,active_die_min_V,active_pin_min_V,active_Vds_V,quiet_Vds_V,clamp_max_A,clamp_min_A,settled_gate_V,shunt_peak_A,CSA_peak_V,steady_vds_V,terminal_uJ,hard_switch_proxy_uJ,hard_12k_limit_uJ,hard_12k_margin_uJ,hard_20k_limit_uJ,hard_20k_margin_uJ,hard_12k_eta065_margin_uJ,hard_20k_eta065_margin_uJ,quiet_12k_limit_uJ,quiet_20k_limit_uJ,gate_screen,drain_screen,current_amplifier_screen,quiet_forward_channel_model_A\n');
key={'offgate_max','offgate_min','lowgate_max','lowgate_min','drain_peak','avg_terminal_power','rawpeak','csa_peak','on_gate','sampled_csa','onstate'};
scale=[1 1 1 1 1 9.8 100 1 1 1 1];err=zeros(1,10);gates=0;paired12=0;
for i=1:24
    id=sprintf('r%02d',i);assert(strcmp(ids{i}{1},id));lp=strsplit(char(labels{i+1}),',');assert(strcmp(lp{1},id));
    report=jsondecode(fileread(['runs/' id '/control.json']));m=report.measurements;v=NaN(1,length(key));
    for j=1:length(m),if iscell(m),one=m{j};else,one=m(j);end;z=find(strcmp(key,one.name),1);if ~isempty(z),v(z)=one.value;end;end
    assert(all(isfinite(v)) && all(isfinite(w(i,:))));v=v.*scale;
    native=w(i,[10 11 12 13 14 15 16 17 18 19]);err=max(err,abs(v(1:10)-native));
    phase=x(i,1);eta=x(i,2);esw=max(0,v(6)-6*phase*v(11));
    gate=w(i,2)<=.5 && w(i,3)>=-3 && w(i,4)>=-3 && w(i,5)<=14 && v(1)<=.5 && v(2)>=-3 && v(3)<=14 && v(4)>=-3 && v(9)>=4.5;
    drain=v(5)<=80 && w(i,6)<=80; sense=v(7)<=20 && v(8)<=2.74 && abs(v(10)-(1.65+.05*phase))<=.025;
    farray=[12000 20000]; hard=NaN(1,2);quiet=NaN(1,2);adverse=NaN(1,2);
    for h=1:2
        use=b(b(:,1)==farray(h) & abs(b(:,2)-eta)<1e-8,:);aa=b(b(:,1)==farray(h) & abs(b(:,2)-.65)<1e-8,:);
        assert(phase<max(use(:,3))+.0006);px=min(phase,max(use(:,3)));hard(h)=interp1(use(:,3),use(:,4),px,'linear');quiet(h)=interp1(use(:,3),use(:,5),px,'linear');
        adverse(h)=interp1(aa(:,3),aa(:,4),min(phase,max(aa(:,3))),'linear');
    end
    assert(report.passed==(gate && drain && sense && v(11)>=.001 && v(11)<=.12));
    vals=[phase eta v(1) w(i,2) v(2) w(i,3) v(3) w(i,5) v(4) w(i,4) v(5) w(i,6) w(i,8:9) v(9) v(7:8) v(11) v(6) esw hard(1) hard(1)-esw hard(2) hard(2)-esw adverse-esw quiet gate drain sense w(i,20)];
    fprintf(results,'%s,%s',id,lp{2});fprintf(results,',%.9g',vals);fprintf(results,'\n');gates=gates+gate;paired12=paired12+(gate && drain && sense && hard(1)>=esw);
end
fclose(results);assert(max(err)<.00001);fprintf('All 24 unique 1ns trajectories solved. All direct-observer fields finite. Maximum difference in 10 shared observables vs independent native CLI: %.4g (mixed V/A/uJ). %d/24 meet intrinsic and lead gate screens, and %d/24 also meet the corresponding 12kHz hard-device-only budget.\n',max(err),gates,paired12);
