% Read each RunMat solver report and retain all engineering findings.
measure_names={'drain_peak','lowgate_max','lowgate_min','offgate_max','on_gate','onstate','rawpeak','sampled_csa','avg_terminal_power'};
labels={'CMD','VDSLO','VGSLO','VGSHI','VSH','CSA'};
wave=NaN(981,6);
f=fopen('sweep.csv','w');
fprintf(f,'case,VDSpeak_V,activeVGSmax_V,activeVGSmin_V,offVGSmax_V,onVGS_V,onVDS_V,shuntpeak_A,sampledCSA_V,terminal_cycle_uJ,terminal_W_at20k,failed_screens\n');
files=dir('generated');
for c=1:numel(files)
    nm=files(c).name;
    if nm(1)=='.' || ~files(c).isdir
        continue
    end
    result=jsondecode(fileread(['generated/' nm '/results.json']));
    ms=result.measurements; vals=NaN(1,numel(measure_names));
    for k=1:numel(ms)
        if iscell(ms), m=ms{k}; else, m=ms(k); end
        mn=m.name;
        if strncmp(mn,'wave_',5)
            divs=strfind(mn,'_'); label=mn(6:divs(2)-1);
            index=str2double(mn(divs(2)+1:end))/10+1;
            col=find(strcmp(labels,label),1);
            wave(index,col)=m.value;
        else
            col=find(strcmp(measure_names,mn),1);
            if ~isempty(col), vals(col)=m.value; end
        end
    end
    assert(all(isfinite(vals)));
    fprintf(f,'%s,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.6f,%.5f,%.5f,%d\n',nm,vals(1:6),vals(7)/0.01,vals(8),9.8*vals(9),9.8e-6*20000*vals(9),result.errors);
end
fclose(f);
assert(all(all(isfinite(wave))));
wave(:,5)=wave(:,5)/0.01;
f=fopen('nominal-waveform.csv','w');
fprintf(f,'time_ns,driver_command_V,power_terminal_VDS_V,active_die_VGS_V,off_die_VGS_V,shunt_current_A,CSA_V\n');
for k=1:size(wave,1)
    fprintf(f,'%d,%.8f,%.8f,%.8f,%.8f,%.8f,%.8f\n',(k-1)*10,wave(k,:));
end
fclose(f);
% These finite-difference slopes use the 10 ns export grid; they are sampled bounds.
fprintf('Nominal switching-node proxy peak |delta VDS|/10 ns = %.5f V/ns.\n',max(abs(diff(wave(:,2))))/10);
fprintf('Exported %d time rows. All non-wave measurements were present in every case.\n',size(wave,1));
