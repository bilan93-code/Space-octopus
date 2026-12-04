% Frozen stock power parts, documented initial 150mA source/300mA sink, 4.7 ohms.
% Each row is a prospective single, low-side hard commutation, no motion model.
bus=[42 44 44 44 44 48 44 44 44 44 44 44 44]; phase=[1 .10 .5 1 2 1 1 1 .1 1 1 1 1]; paths=[0 0 0 0 0 0 1 0 0 0 1 0 1]; steps=[1 1 1 1 1 1 1 .5 1 1 1 .5 1]; source_mA=[150 150 150 150 150 150 150 150 50 50 50 50 50];
f=fopen('cases.tsv','w');fprintf(f,'case\tbus_V\tphase_A\tlong_paths\tmax_step_ns\tsource_mA\tCgd_nF\n');
for j=1:length(bus)
 name=sprintf('c%02d',j);fn=['cases/' name];if exist(fn,'dir')~=7;mkdir(fn);end
 base='../device/cases/installed';if paths(j)==1;base='../device/cases/installed_long';end
 lib=fileread([base '/cell.lib']); cir=fileread([base '/cell.circuit']);
 assert(contains(lib,'-0.3,0.15') && contains(lib,'RGATE GF GLPIN 4.7'));
 if source_mA(j)==50; lib=strrep(lib,'-0.3,0.15','-0.3,0.05');end
 cgd=.9;if j==13;cgd=1.5;lib=strrep(lib,' 0.9n',' 1.5n');end
 lib=regexprep(lib,'(?m)^ILOAD BUS SW DC [^\n]*',sprintf('ILOAD BUS SW DC %.5f',phase(j)));
 lib=regexprep(lib,'(?m)^BPM POWER RET V=.+','EDRAIN POWER RET SW SEXT 1','lineanchors','dotexceptnewline');
 lib=strrep(lib,sprintf('VMEAS DHINT DX 0\nMHI DX'),'MHI DHINT');lib=strrep(lib,'HIMON CSA RET VMEAS 1','RMON CSA RET 1');
 assert(contains(lib,'EDRAIN POWER RET SW SEXT 1') && contains(lib,'.ends switchcell'));
 cir=strrep(cir,'dc = 54 V',sprintf('dc = %g V',bus(j)));cir=regexprep(cir,'step = [0-9.]+ ns',sprintf('step = %.2f ns',steps(j)));
 k=strfind(cir,'        probe = [');cir=cir(1:k(1)-1);
 cir=[cir sprintf('        probe = [net.VDSLO, net.VGSLO, net.POWER, net.CSA]\n')];
 meas={'pin_max','max','VDSLO';'pin_min','min','VDSLO';'die_max','max','VGSLO';'die_min','min','VGSLO';'active_pin_max','max','VGSHI';'active_pin_min','min','VGSHI';'active_VDS_max','max','POWER'};
 for m=1:size(meas,1);cir=[cir sprintf('        measure %s = { of = edge, %s = net.%s }\n',meas{m,1},meas{m,2},meas{m,3})];end
 cir=[cir sprintf('        measure on_gate = { of = edge, average = net.VGSHI, from = 4.8 us, to = 5.2 us }\n    }\n}\n')];
 of=fopen([fn '/cell.circuit'],'w');fprintf(of,'%s',cir);fclose(of);of=fopen([fn '/cell.lib'],'w');fprintf(of,'%s',lib);fclose(of);
 fprintf(f,'%s\t%.1f\t%.2f\t%d\t%.2f\t%.0f\t%.2f\n',name,bus(j),phase(j),paths(j),steps(j),source_mA(j),cgd);
end
fclose(f);
