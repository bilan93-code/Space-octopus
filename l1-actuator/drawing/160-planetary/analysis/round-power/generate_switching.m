% Run from this directory. The reduced-order silicon model is shared across PCB revisions.
base='../../../../analysis/switching/';
template=fileread([base 'cell.circuit']); library=fileread([base 'cell.lib']);
names={'static42','static54','fine54','motion54','weak_transfer','peak20','fast','slow','short','long','cgd_small','candidate','strong_local'};
% bus, current, gate source/sink, Lcomm/Lsource/Lgate, off Rtot, Cgd[nF], added Cgs[nF], max step ns
params=[42 11.432 .15 .30 24 3 30 7.3 .9 0 2;
54 11.432 .15 .30 24 3 30 7.3 .9 0 2; 54 11.432 .15 .30 24 3 30 7.3 .9 0 1;
54 10.322 .15 .30 24 3 30 7.3 .9 0 2; 54 15.589 .15 .30 24 3 30 7.3 .9 0 2;
54 20 .15 .30 24 3 30 7.3 .9 0 2; 54 11.432 .30 .60 24 3 30 7.3 .9 0 2;
54 11.432 .05 .30 24 3 30 7.3 .9 0 2; 54 11.432 .15 .30 10 1 5 7.3 .9 0 2;
54 11.432 .15 .30 65 8 65 7.3 .9 0 2; 54 11.432 .15 .30 24 3 30 7.3 .29 0 2;
54 11.432 .05 .30 10 1 5 2.8 .9 4.7 2; 54 11.432 .15 .30 10 1 5 2.8 .9 0 2];
% Passive capacitors sit at the existing gate/source terminals. Additional cases
% put a local clamp on the commanded-off device, independent of the remote driver.
extra_names={'cap2n2','cap4n7','cap6n8','cap10n','cap10n42','cap10n_weak','cap10n_fast','cap10n_long','cap10n_short','clamp_default','clamp_slow','clamp_cap2n2','clamp_short','clamp_weak'};
extra=[54 11.432 .05 .30 24 3 30 7.3 .9 2.2 2;
54 11.432 .05 .30 24 3 30 7.3 .9 4.7 2; 54 11.432 .05 .30 24 3 30 7.3 .9 6.8 2;
54 11.432 .05 .30 24 3 30 7.3 .9 10 2; 42 11.432 .05 .30 24 3 30 7.3 .9 10 2;
54 15.589 .05 .30 24 3 30 7.3 .9 10 2; 54 11.432 .15 .30 24 3 30 7.3 .9 10 2;
54 11.432 .05 .30 65 8 65 7.3 .9 10 2; 54 11.432 .05 .30 10 1 5 7.3 .9 10 2;
54 11.432 .15 .30 24 3 30 7.3 .9 0 2; 54 11.432 .05 .30 24 3 30 7.3 .9 0 2;
54 11.432 .05 .30 24 3 30 7.3 .9 2.2 2; 54 11.432 .15 .30 10 1 5 7.3 .9 0 2;
54 15.589 .05 .30 24 3 30 7.3 .9 0 2];
names=[names extra_names]; params=[params;extra];
% A different gate-stage architecture with gate negative bias maintained during off.
negative_names={'neg1','neg15','neg18','neg18_weak','neg18_long','neg18_fast','neg15_slow','neg15_short','neg18_peak','neg18_fine'};
negative_v=[1 1.5 1.8 1.8 1.8 1.8 1.5 1.5 1.8 1.8];
negative_cases=repmat(params(2,:),numel(negative_names),1);
negative_cases(4,2)=15.589;negative_cases(5,5:7)=[65 8 65];
negative_cases(6,3:4)=[.30 .60];negative_cases(7,3)=.05;negative_cases(8,5:7)=[10 1 5];
negative_cases(9,2)=20;negative_cases(10,11)=1;
bias_v=[zeros(1,numel(names)) negative_v];
names=[names negative_names]; params=[params;negative_cases];
% Modest off-bias with independently slower turn-on. A separate gate stage is needed.
mild_names={'mild05','mild08','mild10','mild08_long','mild08_short','mild08_weak','mild08_peak','mild08_42','mild08_fast','mild08_fine','mild08_longpeak'};
mild_cases=repmat(params(2,:),numel(mild_names),1); mild_cases(:,3)=.05;
mild_cases(4,5:7)=[65 8 65];mild_cases(5,5:7)=[10 1 5];mild_cases(6,2)=15.589;
mild_cases(7,2)=20;mild_cases(8,1)=42;mild_cases(9,3)=.10;mild_cases(10,11)=1;
mild_cases(11,2)=20;mild_cases(11,5:7)=[65 8 65];
names=[names mild_names];params=[params;mild_cases];bias_v=[bias_v .5 .8 1 .8*ones(1,8)];
mkdir('cases');
for k=1:numel(names)
    p=params(k,:); casepath=['cases/' names{k}]; mkdir(casepath);
    deck=strrep(template,'dc = 54 V',sprintf('dc = %g V',p(1)));
    deck=strrep(deck,'step = 2 ns',sprintf('step = %g ns',p(11)));
    cs=1.65+.05*p(2);
    deck=strrep(deck,'2.3871 V, max = 2.4371 V',sprintf('%g V, max = %g V',cs-.025,cs+.025));
    % Keep a filtered peak for evaluating the bipolar CSA comparator separately from the raw shunt current.
    deck=strrep(deck,'        measure rawpeak =',['        measure csa_peak = { of = edge, max = net.CSA, spec = { max = 2.74 V } } ' sprintf('\n') '        measure rawpeak =']);
    lib=strrep(library,'DC 15.242',sprintf('DC %.6g',p(2)));
    lib=strrep(lib,'-0.3,0.15',sprintf('-%g,%g',p(4),p(3)));
    lib=strrep(lib,' 24n',sprintf(' %gn',p(5)));lib=strrep(lib,' 3n',sprintf(' %gn',p(6)));
    lib=strrep(lib,' 30n',sprintf(' %gn',p(7)));lib=strrep(lib,' 5.2',sprintf(' %g',p(8)-2.1));
    lib=strrep(lib,' 0.9n',sprintf(' %.6gn',p(9)));
    if p(10)>0, lib=strrep(lib,' 1f',sprintf(' %.6gn',p(10))); end
    if strncmp(names{k},'clamp',5)
        lib=strrep(lib,'RHOFF GHPIN GHLEAD',[sprintf('RCL GHPIN CL 0.25\nLCL CL SW 2n\n') 'RHOFF GHPIN GHLEAD']);
    end
    if bias_v(k)>0
        deck=strrep(deck,'from = 0 V, to = 12 V',sprintf('from = -%g V, to = 12 V',bias_v(k)));
        lib=strrep(lib,'LGH GHLEAD SW ',[sprintf('VNEG NEG SW -%g\n',bias_v(k)) 'LGH GHLEAD NEG ']);
    end
    deck=strrep(deck,'        measure lowgate_min =',[sprintf('        measure offgate_min = { of = edge, min = net.VGSHI, spec = { min = -3 V } }\n') '        measure lowgate_min =']);
    f=fopen([casepath '/cell.circuit'],'w'); fprintf(f,'%s',deck); fclose(f);
    f=fopen([casepath '/cell.lib'],'w'); fprintf(f,'%s',lib); fclose(f);
end
f=fopen('switch-inputs.csv','w');
fprintf(f,'case,Vbus_V,phase_A,source_A,sink_A,commutation_nH,common_source_nH,gate_nH,off_gate_ohm,Cgd_nF,added_gate_nF,step_ns,off_bias_V\n');
for k=1:numel(names), fprintf(f,'%s,%.8g,%.8g,%.8g,%.8g,%.8g,%.8g,%.8g,%.8g,%.8g,%.8g,%.8g,%.8g\n',names{k},params(k,:),-bias_v(k)); end
fclose(f);
