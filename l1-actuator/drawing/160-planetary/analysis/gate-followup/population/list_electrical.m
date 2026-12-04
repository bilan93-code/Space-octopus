% Run in the staging directory after the native CLI power simulations.
lines=strsplit(strtrim(fileread('cases.csv')),sprintf('\n'));
f=fopen('electrical.csv','w');
fprintf(f,'id,die_offmax_V,die_offmin_V,die_onmin_V,die_onmax_V,active_peak_V,shunt_peak_A,csa_peak_V,terminal_uJ,settled_gate_V,sampled_csa_V,steady_vds_V,switching_proxy_uJ\n');
for i=1:numel(lines)-1
    id=sprintf('c%03d',i);r=jsondecode(fileread(['batch-' id '.json']));m=r.measurements;
    keys={'offgate_max','offgate_min','lowgate_min','lowgate_max','drain_peak','rawpeak','csa_peak','avg_terminal_power','on_gate','sampled_csa','onstate'};
    v=NaN(1,11);
    for n=1:numel(m)
        if iscell(m);e=m{n};else;e=m(n);end
        col=find(strcmp(keys,e.name));if ~isempty(col);v(col)=e.value;end
    end
    assert(all(isfinite(v)));v(6)=v(6)/.01;v(8)=v(8)*9.8;
    part=regexp(char(lines{i+1}),'^[^,]+,[^,]+,[^,]+,[^,]+,([^,]+),','tokens','once');cur=str2double(part{1});
    correction=max(0,v(8)-6*cur*v(11));fprintf(f,'%s',id);fprintf(f,',%.9f',v);fprintf(f,',%.9f\n',correction);
end
fclose(f);fprintf('All %d electrical decks have eleven expected RunMat measurements and a conduction-corrected switching proxy.\n',numel(lines)-1);
