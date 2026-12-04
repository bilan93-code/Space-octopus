rows=regexp(strtrim(fileread('cases.tsv')),'\n','split');f=fopen('switching.tsv','w');fprintf(f,'case\tbus_V\tphase_A\tsource_mA\tquiet_pin_max_V\tquiet_die_max_V\tquiet_pin_min_V\tquiet_die_min_V\tactive_pin_max_V\tactive_pin_min_V\tactive_settled_V\tactive_VDS_peak_V\tupper_gate_screen\n');
keys={'pin_max','die_max','pin_min','die_min','active_pin_max','active_pin_min','on_gate','active_VDS_max'};
for j=2:length(rows)
 c=regexp(rows{j},'\t','split');r=jsondecode(fileread(sprintf('cases/%s/result.json',char(c{1}))));assert(r.passed && r.errors==0);v=NaN(1,length(keys));
 for n=1:length(keys)
  for k=1:length(r.measurements)
   if strcmp(r.measurements(k).name,keys{n});v(n)=r.measurements(k).value;end
  end
 end
 assert(all(isfinite(v)));
 st='ABOVE';if max(v(1:2))<=.50;st='within';end
 fprintf(f,'%s\t%s\t%s\t%s',c{1},c{2},c{3},c{6});for n=1:length(v);fprintf(f,'\t%.7g',v(n));end;fprintf(f,'\t%s\n',st);
end
fclose(f);
