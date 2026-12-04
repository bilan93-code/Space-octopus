% Shortest ideal center-aligned leg widths, after a 400 ns rising-edge blank
% and 6 ns pulse-width distortion. Exercise the slow/hard positive-current edge.
root='/tmp/l1-round-complement'; base=[root '/couponL_s3_g400/'];
cir=fileread([base 'cell.circuit']); lib=fileread([base 'cell.lib']);
lib=strrep(lib,'ES VSH RET SEXT RET 1','EDS VSH RET SW SEXT 1');
assert(contains(lib,'EDS VSH RET SW SEXT 1'));
p=strfind(cir,'        measure');pre=cir(1:p(1)-1);
f=fopen([root '/pulse-list.txt'],'w');
for fs=[12000 20000]
 for spread=[.54 .90]
  w=round((1-spread)*1e9/(2*fs)); eff=w-406; on=7400; off=on+eff;
  % Command PULSE width excludes its 8 ns rising edge.
  deck=strrep(pre,'width = 7592 ns, period = 100 us',sprintf('width = %d ns, period = 100 us',eff-8));
  deck=strrep(deck,'period = 15200 ns',sprintf('period = %d ns',off+400-200));
  deck=strrep(deck,'stop = 21 us','stop = 33 us');
  assert(contains(deck,sprintf('width = %d ns',eff-8)));
  deck=[deck sprintf(['        measure vgs_at_end = { of = edge, value = net.VGSLO, at = %d ns }\n',...
  '        measure vds_at_end = { of = edge, value = net.VSH, at = %d ns }\n',...
  '        measure vgs_window_max = { of = edge, max = net.VGSLO, from = %d ns, to = %d ns }\n    }\n}\n'],off-2,off-2,on,off)];
  nm=sprintf('pulse_%.0f_%.0f',fs,100*spread); dest=[root '/' nm];
  if exist(dest,'dir')~=7;mkdir(dest);end
  g=fopen([dest '/cell.circuit'],'w');fwrite(g,deck);fclose(g);g=fopen([dest '/cell.lib'],'w');fwrite(g,lib);fclose(g);
  fprintf(f,'%s\n',nm);
 end
end
fclose(f);
