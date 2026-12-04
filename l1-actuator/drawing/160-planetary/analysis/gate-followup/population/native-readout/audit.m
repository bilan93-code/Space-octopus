function audit_native(reference_folder)
% Every original scalar is reduced by the same native measure implementation.
% Read the independent CLI JSON reports directly and reconcile at native precision.
file=fileread('readout.csv');lines=strsplit(strtrim(file),sprintf('\n'));
assert(length(lines)==218);
f=fopen('cli-control-comparison.csv','w');
fprintf(f,'id,off_max_dV,off_min_dV,active_die_max_dV,active_die_min_dV,active_Vds_peak_dV,terminal_duJ,shunt_peak_dA,csa_peak_dV,settled_gate_dV,sampled_csa_dV\n');
keys={'offgate_max','offgate_min','lowgate_max','lowgate_min','drain_peak','avg_terminal_power','rawpeak','csa_peak','on_gate','sampled_csa'};
factors=[1 1 1 1 1 9.8 100 1 1 1];limits=ones(1,10)*1e-9;
all_delta=zeros(217,10);values=NaN(217,18);
for i=1:217
   cells=strsplit(char(lines{i+1}),',');name=char(cells{1});assert(strcmp(name,sprintf('c%03d',i)));
   for j=1:18;values(i,j)=str2double(cells{j+2});end
   rep=jsondecode(fileread(fullfile(reference_folder,['batch-' name '.json'])));if iscell(rep);rep=rep{1};end;m=rep.measurements;assert(numel(m)>=length(keys));
   controls=NaN(1,10);
   for k=1:numel(m)
       if iscell(m);entry=m{k};else;entry=m(k);end
       key=char(entry.name);
       for j=1:10
           if strcmp(key,keys{j})
               controls(j)=entry.value*factors(j);
           end
       end
   end
   for j=1:10
       assert(isfinite(controls(j)),sprintf('Missing %s in %s',keys{j},name));
       all_delta(i,j)=str2double(cells{j+10})-controls(j);
   end
   fprintf(f,'%s',name);fprintf(f,',%.12g',all_delta(i,:));fprintf(f,'\n');
end
fclose(f);maxdiff=max(abs(all_delta),[],1);
fprintf('217 original intact RunMat studies completed with full waveform readout.\n');
for j=1:10;fprintf('maximum %s control discrepancy %.12g (tolerance %.6g)\n',keys{j},maxdiff(j),limits(j));end
assert(all(maxdiff<limits));
clamp=isfinite(values(:,7));fprintf('Dedicated local clamps in %d cases; peak absolute current %.5f A.\n',sum(clamp),max(max(abs(values(clamp,7:8)))));
fprintf('Lead off-gate > +0.50 V in %d/217 cases; internal off-gate > +0.50 V in %d/217.\n',sum(values(:,1)>.50),sum(values(:,9)>.50));
fprintf('Lead off-gate <= +0.50 V while die exceeds it: %d. Die passes while lead exceeds it: %d.\n',sum(values(:,1)<=.50 & values(:,9)>.50),sum(values(:,1)>.50 & values(:,9)<=.50));
end
