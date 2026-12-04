function [lib,deck]=pin_monitors(lib,deck,cr)
% Model-equivalent voltage-only observation replay. Reuse existing exported nodes
% to avoid feedback from unneeded nonlinear energy observation during DC Newton.
a=strfind(lib,'* Ideal differential monitors,');b=strfind(lib,'.model DMOS NMOS');
assert(numel(a)==1 && numel(b)==1);
watch=sprintf('EPH VDSLO RET GHPIN SW 1\nEPL VGSLO RET GLPIN SEXT 1\nEDH VGSHI RET DH SW 1\n');
if cr>0
    watch=[watch sprintf('ECM VSH RET GHPIN CCLAMP %.12g\n',1/cr)];
else
    watch=[watch sprintf('RZERO VSH RET 1\n')];
end
watch=[watch sprintf('RNC1 CSA RET 1\nRNC2 POWER RET 1\n')];
lib=[lib(1:a(1)-1) watch lib(b(1):end)];
idx=strfind(deck,'        probe = ');assert(numel(idx)==1);deck=deck(1:idx-1);
items={'pin_off_max','max','VDSLO';'pin_off_min','min','VDSLO';'pin_on_min','min','VGSLO';'pin_on_max','max','VGSLO';'quiet_drain_max','max','VGSHI';'clamp_max','max','VSH';'clamp_min','min','VSH'};
for n=1:size(items,1)
    item=sprintf('        measure %s = { of = edge, %s = net.%s, from = 0.18 us, to = 9.8 us }\n',items{n,1},items{n,2},items{n,3});
    deck=[deck item];
end
deck=[deck sprintf('    }\n}\n')];
end
