% Native solved and failed runs are accounted for individually. Each measured
% diagnostic output uses one V per engineering unit, except raw shunt voltage.
keys={'off_vgs_max','off_vgs_min','active_vgs_max','active_vgs_min','active_vds_max','off_vds_max','overlap_peak','overlap_avg','phase_edge','phase_on','phase_off','shunt_free','shunt_on','CSA_free','CSA_on','high_free','high_on','low_free','low_on','SHUNT_min','SHUNT_max','CSA_min','CSA_max','VDS_on','energy_proxy'};
T=cell(64,1);N=cell(64,1);V=NaN(64,numel(keys));steps=NaN(64,1);OK=zeros(64,1);n=0;
f=fopen('results.tsv','w');fprintf(f,'method_group\tcase\tstatus\toff_gate_max_V\toff_gate_min_V\tactive_gate_max_V\tactive_gate_min_V\tactive_VDS_peak_V\toff_VDS_peak_V\tforward_channel_overlap_peak_A\tforward_channel_overlap_charge_nC\tload_before_second_A\tload_second_on_A\tload_after_second_A\tshunt_freewheel_A\tshunt_on_A\tCSA_freewheel_V\tCSA_on_V\tHI_channel_freewheel_A\tHI_channel_on_A\tLO_channel_freewheel_A\tLO_channel_on_A\tshunt_min_A\tshunt_max_A\tCSA_min_V\tCSA_max_V\tactive_terminal_VDS_on_V\tactive_terminal_energy_uJ\n');
failed=fopen('solver-findings.tsv','w');fprintf(failed,'method_group\tcase\tissue\n');
for j=1:2
    sets={'runs','euler'};family=sets{j};files=dir(family);
    for k=1:length(files)
        id=files(k).name;
        if id(1)~='.' && files(k).isdir
            n=n+1;T{n}=family;N{n}=id;ending=id(end-2:end);steps(n)=str2double(ending)/100;
            res=jsondecode(fileread([family '/' id '/result.json']));
            if res.passed
                ms=res.measurements;v=NaN(1,length(keys));
                for i=1:numel(ms)
                    if iscell(ms),m=ms{i};else,m=ms(i);end
                    ix=find(strcmp(keys,m.name),1);if ~isempty(ix),v(ix)=m.value;end
                end
                assert(all(isfinite(v)));v(8)=v(8)*9700;v([12 13 20 21])=v([12 13 20 21])/.01;v(25)=v(25)*9.7;
                V(n,:)=v;OK(n)=1;fprintf(f,'%s\t%s\tSOLVED',family,id);for h=1:numel(v),fprintf(f,'\t%.8g',v(h));end;fprintf(f,'\n');
            else
                findings=res.findings;if iscell(findings),a=findings{1};else,a=findings(1);end
                fprintf(f,'%s\t%s\tFAILED\n',family,id);fprintf(failed,'%s\t%s\t%s\n',family,id,a.message);
            end
        end
    end
end
fclose(f);fclose(failed);assert(n==64);
% Long/current warm cases exercise both transistors, with distinct source returns.
for side={'low','high'}
    p=side{1};for d={'drv8353','ucc21520'}
        who=d{1};u=find(strcmp(T,'runs')&strcmp(N,[who '_' p '_current_050']));assert(OK(u));
        if strcmp(p,'high'),assert(V(u,12)<-11.42 && abs(V(u,13))<.001*V(u,9) && V(u,17)>11.4 && abs(V(u,19))<.01);else,assert(abs(V(u,12))<.005 && V(u,13)>11.42 && V(u,19)>11.4 && abs(V(u,17))<.01);end
        if strcmp(who,'drv8353'),assert(V(u,1)>1.65 && V(u,7)>.15);else,assert(V(u,1)<0 && V(u,7)<1e-5);end
    end
end
fprintf('%d of %d cases solved; %d native integration failures retained. Fixed 11.432 A path, signed shunt freewheel/active, and both channel monitors verified for both drive orientations.\n',sum(OK),n,n-sum(OK));
ck=fopen('step-comparison.tsv','w');fprintf(ck,'case_without_step\tprimary_steps_complete\tabs_delta_off_max_2_to_1_V\tabs_delta_off_max_1_to_0.5_V\tabs_delta_off_min_1_to_0.5_V\tabs_delta_active_VDS_1_to_0.5_V\tabs_delta_overlap_1_to_0.5_A\tabs_delta_overlap_charge_1_to_0.5_nC\tabs_Gear_minus_Euler_offgate_at_0.5ns_V\n');
for side={'low','high'}
 for driver={'drv8353','ucc21520'}
  for op={'current','pulse','adverse'}
    stem=[driver{1} '_' side{1} '_' op{1}];k2=find(strcmp(T,'runs') & strcmp(N,[stem '_200']));k1=find(strcmp(T,'runs') & strcmp(N,[stem '_100']));kh=find(strcmp(T,'runs') & strcmp(N,[stem '_050']));
    ke=find(strcmp(T,'euler') & strcmp(N,[stem '_050']));e=NaN;if ~isempty(ke),e=abs(V(kh,1)-V(ke,1));end
    fprintf(ck,'%s\t%d\t%.7g\t%.7g\t%.7g\t%.7g\t%.7g\t%.7g\t%.7g\n',stem,all(OK([k2 k1 kh])),abs(V(k2,1)-V(k1,1)),abs(V(k1,[1 2 5 7 8])-V(kh,[1 2 5 7 8])),e);
  end
 end
end
fclose(ck);
