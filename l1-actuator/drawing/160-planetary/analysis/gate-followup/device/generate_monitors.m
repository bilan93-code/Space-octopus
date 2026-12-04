% Preserve the power stage of each existing switching case. Only the high-side
% model VTO changes in explicitly labelled sensitivities; lower device stays nominal.
origins={'cases/static54','cases/fine54','cases/static54','cases/static54','cases/long','cases/slow','bias/rated_15','bias/fine_15','bias/long_large_cgd_15','bias/long_large_cgd_15','cases/long','cases/static54','bias/long20_15','cases/static54'};
names={'installed','installed_fine','installed_low_vto','installed_high_vto','installed_long','installed_slow','coupon','coupon_fine','coupon_long_miller','coupon_long_miller_low_vto','installed_long_low_vto','installed_xfine','coupon_long20','installed_low_vto_fine'};
vto=[1.65 1.65 1 2.5 1.65 1.65 1.65 1.65 1.65 1 1 1.65 1.65 1];
origins=[origins {'bias/long20_15','bias/long_15','bias/longweak_15','cases/static54','cases/static54','bias/long_large_cgd_15'}];
names=[names {'coupon_long20_fine','coupon_long_rated','coupon_longweak','installed_vto060','installed_vto030','coupon_long_miller_vto030'}];
vto=[vto 1.65 1.65 1.65 .6 .3 .3];
mkdir('cases');
for k=1:numel(names)
  template=['../../round-power/' origins{k} '/'];lib=fileread([template 'cell.lib']);cir=fileread([template 'cell.circuit']);
  casepath=['cases/' names{k}];mkdir(casepath);
  lib=strrep(lib,'MHI DHINT GHI SHI SHI DMOS',sprintf('VMEAS DHINT DX 0\nMHI DX GHI SHI SHI DHIWATCH'));
  lib=strrep(lib,'.ends switchcell',sprintf('.model DHIWATCH NMOS(level=1 vto=%.3f kp=465 lambda=0)\n.ends switchcell',vto(k)));
  mark=strfind(lib,'* Ideal differential monitors,');ending=strfind(lib,'.model DMOS NMOS');
  assert(numel(mark)==1 && numel(ending)==1);
  monitors=sprintf(['* Monitor order: high gate pin, high die, low gate pin, low die, MOS current, MOS power.\n' ...
      'EPIN VDSLO RET GHPIN SW 1\nEDIE VGSLO RET GHI SHI 1\n' ...
      'ELPIN VGSHI RET GLPIN SEXT 1\nELDIE VSH RET GLO SL 1\n' ...
      'HIMON CSA RET VMEAS 1\nBPM POWER RET V={max(V(CSA,RET),0)*max(V(DHINT,SHI),0)}\n']);
  lib=[lib(1:mark-1) monitors lib(ending:end)];
  % Auxiliary nonlinear power observation can impede OP convergence for these
  % extreme cases. Retain the ideal current sensor and omit only its power output.
  omitpower=startsWith(names{k},'coupon_long20') || strcmp(names{k},'coupon_long_miller_low_vto') || strcmp(names{k},'coupon_long_miller_vto030') || strcmp(names{k},'coupon_longweak') || strcmp(names{k},'coupon_long_rated');
  if omitpower;lib=strrep(lib,'BPM POWER RET V={max(V(CSA,RET),0)*max(V(DHINT,SHI),0)}','RPM POWER RET 1');end
  voltageonly=strcmp(names{k},'coupon_long20_fine') || strcmp(names{k},'coupon_long_rated');
  if voltageonly
    lib=strrep(lib,sprintf('VMEAS DHINT DX 0\nMHI DX'),'MHI DHINT');
    lib=strrep(lib,'HIMON CSA RET VMEAS 1','RIMON CSA RET 1');
  end
  % Remove the original output tests and expose only passive custom measurements.
  mark=strfind(cir,'        probe = [');assert(numel(mark)==1);
  if strcmp(names{k},'installed_xfine');cir=strrep(cir,'step = 2 ns','step = 0.5 ns');mark=strfind(cir,'        probe = [');end
  if strcmp(names{k},'installed_low_vto_fine') || strcmp(names{k},'coupon_long20_fine');cir=strrep(cir,'step = 2 ns','step = 1 ns');mark=strfind(cir,'        probe = [');end
  metrics={'pin_max','max','VDSLO';'pin_min','min','VDSLO';'die_max','max','VGSLO';'die_min','min','VGSLO';'active_pin_max','max','VGSHI';'active_pin_min','min','VGSHI';'active_die_max','max','VSH';'active_die_min','min','VSH';'MHI_peak_A','max','CSA';'MHI_power_W','max','POWER'};
  cir=cir(1:mark-1);cir=[cir sprintf('        probe = [net.VDSLO, net.VGSLO, net.CSA, net.POWER]\n')];
  for j=1:size(metrics,1);cir=[cir sprintf('        measure %s = { of = edge, %s = net.%s }\n',metrics{j,1},metrics{j,2},metrics{j,3})];end
  cir=[cir sprintf('        measure MHI_edge_peak_A = { of = edge, max = net.CSA, from = 0.18 us, to = 8 us }\n        measure pin_edge_max = { of = edge, max = net.VDSLO, from = 0.18 us, to = 8 us }\n        measure die_edge_max = { of = edge, max = net.VGSLO, from = 0.18 us, to = 8 us }\n')];
  if ~omitpower;cir=[cir sprintf('        measure MHI_mean_forward_W = { of = edge, average = net.POWER, from = 0 us, to = 9.8 us }\n')];
  else;cir=strrep(cir,sprintf('        measure MHI_power_W = { of = edge, max = net.POWER }\n'),'');end
  if voltageonly
    cir=regexprep(cir,'(?m)^        measure MHI_[^\n]*\n','');
  else
    cir=[cir sprintf('        measure MHI_during_rise_A = { of = edge, max = net.CSA, from = 0.2 us, to = 4 us }\n        measure MHI_during_fall_A = { of = edge, max = net.CSA, from = 6.2 us, to = 8.5 us }\n')];
  end
  cir=[cir sprintf('    }\n}\n')];
  f=fopen([casepath '/cell.circuit'],'w');fprintf(f,'%s',cir);fclose(f);
  f=fopen([casepath '/cell.lib'],'w');fprintf(f,'%s',lib);fclose(f);
end
