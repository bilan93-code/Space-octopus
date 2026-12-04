% Read 2 ns solver event maxima and 20 ns samples of each intrinsic VGS.
% Source ordering is algebraically checked by name; the result API sorts names.
r='/tmp/l1-round-complement'; labels=strsplit(strtrim(fileread([r '/list.txt'])),sprintf('\n'));
f=fopen('commutations.csv','w');
fprintf(f,'driver,phase_A,command_gap_ns,edge,last_outgoing_1p65_ns,first_incoming_1p65_ns,gate_marker_gap_ns,incoming_4p5_delay_from_own_command_ns,channel_cross_peak_A,channel_cross_charge_nC,terminal_cross_peak_A,terminal_cross_charge_nC\n');
counts=0;worstCoupon=0;worstDrv=0;worstStrong=0;maxOn45=0;
for k=1:numel(labels)
 if iscell(labels);name=char(labels{k});else;name=char(labels(k));end;ix=strfind(name,'_');family=name(1:ix(1)-1);sign=str2double(name(ix(1)+2:ix(2)-1))-2;gap=str2double(name(ix(2)+2:end));
 data=jsondecode(fileread([r '/' name '/result.json']));assert(data.passed && data.errors==0);meas=data.measurements;
 if iscell(meas); meas=[meas{:}]; end
 nms={meas.name}; vals=[meas.value];
 for ee=1:2
  h=nms(startsWith(nms,sprintf('h%d_',ee)));l=nms(startsWith(nms,sprintf('l%d_',ee)));
  ixH=find(startsWith(nms,sprintf('h%d_',ee))); ixL=find(startsWith(nms,sprintf('l%d_',ee)));
  assert(numel(h)==221 && numel(l)==221 && strcmp(h{1},sprintf('h%d_000',ee)) && strcmp(h{end},sprintf('h%d_220',ee)));
  hv=vals(ixH);lv=vals(ixL);if ee==1;out=hv;inc=lv;edge='HS_to_LS';else;out=lv;inc=hv;edge='LS_to_HS';end
  t=(0:220)*20-4; % ns relative to outgoing output-command ramp midpoint.
  j=find(out>=1.65,1,'last');assert(j<221);last=t(j)+20*(out(j)-1.65)/(out(j)-out(j+1));
  j=find(inc>=1.65,1);assert(j>1);first=t(j-1)+20*(1.65-inc(j-1))/(inc(j)-inc(j-1));
  j=find(inc>=4.5,1);assert(j>1);on45=t(j-1)+20*(4.5-inc(j-1))/(inc(j)-inc(j-1))-gap;
  channel=vals(strcmp(nms,sprintf('peak%d_CSA',ee)));cq=4400*vals(strcmp(nms,sprintf('avg%d_CSA',ee)));
  terminal=vals(strcmp(nms,sprintf('peak%d_POWER',ee)));tq=4400*vals(strcmp(nms,sprintf('avg%d_POWER',ee)));
  fprintf(f,'%s,%.3f,%d,%s,%.1f,%.1f,%.1f,%.1f,%.6f,%.5f,%.6f,%.5f\n',family,11.432*sign,gap,edge,last,first,first-last,on45,channel,cq,terminal,tq);
  if startsWith(family,'coupon');worstCoupon=max(worstCoupon,channel);maxOn45=max(maxOn45,on45);elseif strcmp(family,'drv');worstDrv=max(worstDrv,channel);else;worstStrong=max(worstStrong,channel);end
  counts=counts+1;
 end
end
fclose(f);assert(counts==52);fprintf('%d successful commutations. Largest forward simultaneous intrinsic channel current: DRV %.5f A (weak sink), %.5f A (2A typical strong added); coupon %.5f A. Latest coupon 4.5 V crossing %.1f ns after own rising command midpoint.\n',counts,worstDrv,worstStrong,worstCoupon,maxOn45);
fprintf('For 1%% 30.1k and interpolation of 0.8..1.2 prescribed slope: %.2f..%.2fns programmed DT. TI only tests 10/20/50k. For independently enforced external 400ns, opposite propagation skew bound 19ns gives >=381ns at 12V table conditions.\n',30.1*.99*10*.8,30.1*1.01*10*1.2);
for fs=[12e3 20e3]
 for spread=[.54 .90]
  w=(1-spread)*1e9/(2*fs);
  % Conservative pulse budget for pre-deadband timer compare width, delaying
  % only the rising edge, 400ns command blank and independent output PWD.
  remaining=w-400-6-maxOn45;
  fprintf('%.0fkHz spread %.2f, shortest ideal leg pulse %.3fus; remaining above 4.5V after 400ns input blank, 6ns PWD and max modeled build %.3fus.\n',fs/1000,spread,w/1e3,remaining/1e3);
 end
end
