% Run beside cases.csv and electrical.csv after regenerating native-readout/readout.csv.
f1=fileread('cases.csv');f2=fileread('electrical.csv');f3=fileread('native-readout/readout.csv');
ids1=regexp(f1,'(?m)^(c\d{3}),','tokens');
ids2=regexp(f2,'(?m)^(c\d{3}),','tokens');
ids3=regexp(f3,'(?m)^(c\d{3}),','tokens');
assert(numel(ids1)==217 && numel(ids2)==217 && numel(ids3)==217);
a=dlmread('cases.csv',',',1,1);u=dlmread('electrical.csv',',',1,1);n=dlmread('native-readout/readout.csv',',',1,1);
assert(size(a,2)==14 && size(u,2)==12 && size(n,2)==20);
assert(all(isfinite(u(:))));
fn=fopen('sweep.csv','w');
fprintf(fn,'id,corner,ron_ohm,roff_ohm,current_A,bus_V,bias_V,bus_nH,source_nH,gate_nH,cgd_nF,diode_pF,clamp_nH,dt_ns,positive_V,off_max_V,off_min_V,on_min_V,on_max_V,active_Vds_peak_V,shunt_peak_A,csa_peak_V,terminal_uJ,settled_gate_V,sampled_csa_V,pin_off_max_V,pin_off_min_V,pin_on_min_V,pin_on_max_V,quiet_Vds_peak_V,local_clamp_max_A,local_clamp_min_A\n');
err=zeros(1,10);
for i=1:217
    key=sprintf('c%03d',i);id1=ids1{i};id2=ids2{i};id3=ids3{i};
    assert(strcmp(id1{1},key) && strcmp(id2{1},key) && strcmp(id3{1},key));
    % Raw native wave table counts its time-sample column, then the package
    % and quiet drain extrema; the end of row contains the original controls.
    common=n(i,[10 11 13 12 14 16 17 15 18 19]);err=max(err,abs(u(i,1:10)-common));
    val=n(i,[2 3 4 5 6 8 9]);
    if a(i,1)<40;val(6:7)=[0 0];end
    assert(all(isfinite(val)));
    fprintf(fn,'%s',key);fprintf(fn,',%.9g',a(i,:));fprintf(fn,',%.9f',u(i,1:10));fprintf(fn,',%.9f',val);fprintf(fn,'\n');
end
fclose(fn);
fprintf('217 complete native traces joined to their 217 original CLI electrical cases. Maximum original-observable differences (V/A/uJ as applicable):\n');
disp(err);
assert(max(err)<.001,'Original CLI measurements and unchanged native trajectory differ.');
