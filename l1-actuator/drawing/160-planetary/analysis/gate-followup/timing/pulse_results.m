root='/tmp/l1-round-complement'; f=fopen('minimum-pulses.csv','w');
fprintf(f,'carrier_kHz,spread,ideal_leg_us,effective_command_us,end_die_VGS_V,end_terminal_VDS_V,max_die_VGS_V\n');
for fs=[12000 20000]
 for spread=[.54 .90]
  w=round((1-spread)*1e9/(2*fs));nm=sprintf('pulse_%.0f_%.0f',fs,100*spread);
  result=jsondecode(fileread([root '/' nm '/result.json']));assert(result.passed);
  m=result.measurements;if iscell(m);m=[m{:}];end;names={m.name};v=[m.value];
  gs=v(strcmp(names,'vgs_at_end'));ds=v(strcmp(names,'vds_at_end'));peak=v(strcmp(names,'vgs_window_max'));
  fprintf(f,'%d,%.2f,%.3f,%.3f,%.5f,%.5f,%.5f\n',fs/1000,spread,w/1e3,(w-406)/1e3,gs,ds,peak);
  if spread==.54;assert(gs>10);end;if fs==20000&&spread==.90;assert(peak<4.5);end
 end
end
fclose(f);
