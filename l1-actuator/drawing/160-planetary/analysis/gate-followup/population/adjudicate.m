% Match the electrical CLI study and native waveform readback by case ID.
% Source CSV starts with the string case label. Skip that one column.
a=dlmread('sweep.csv',',',1,1); assert(size(a,2)==31 && size(a,1)==217);
valid=all(isfinite(a),2);
die=a(:,15)<=.5 & min(a(:,16:17),[],2)>=-3 & a(:,18)<=14;
pin=a(:,25)<=.5 & min(a(:,26:27),[],2)>=-3 & a(:,28)<=14;
drain=max(a(:,[19 29]),[],2)<=80;shunt=a(:,20)<=20;
base=a(:,23)>=4.5;
limits=valid & die & pin & drain & shunt & base;
f=fopen('criteria.csv','w');
fprintf(f,'id,corner,ron_ohm,roff_ohm,complete,die_gate_screens,pin_gate_screens,drain_screens,raw_current_screen,settled_gate_screen,all_listed_screens\n');
for k=1:size(a,1)
    fprintf(f,'c%03d,%d,%.5g,%.5g,%d,%d,%d,%d,%d,%d,%d\n',k,a(k,1),a(k,2),a(k,3),valid(k),die(k),pin(k),drain(k),shunt(k),base(k),limits(k));
end
fclose(f);
fprintf('217 modeled settings. Complete electrical CLI and native waveform results for %d; incomplete %d.\n',sum(valid),sum(~valid));
fprintf('Joint pass counts at baseline Cgd=0.9 nominal loops and Cgd=1.5 long loops (same pair of resistors and 11.432A).\n');
nd=0;joint=0;
for i=find(a(:,1)==1)'
    j=find(a(:,1)==2 & a(:,2)==a(i,2) & a(:,3)==a(i,3));
    nd=nd+(die(i)&&die(j));joint=joint+(limits(i)&&limits(j));
end
fprintf('Of 21 pairs, %d meet the die-gate criteria in both cases and %d meet all listed electrical screens in both.\n',nd,joint);
fprintf('At the longer-loop, higher-Miller nominal-rail case, each row shows Ron/Roff, die off peak, pin off peak, pin worst negative, terminal energy in uJ including the 6us on interval, and absolute peak local clamp current in A.\n');
ind=find((a(:,1)==2 | a(:,1)==41) & (a(:,3)==10 | a(:,2)==150));
for i=ind'
    fprintf('%d, %.0f/%.1f ohm, %.3f V, %.3f V, %.3f V, %.2f uJ, %.3f A, listed screens %d\n',a(i,1),a(i,2),a(i,3),a(i,15),a(i,25),min(a(i,26:27)),a(i,22),max(abs(a(i,30:31))),limits(i));
end
