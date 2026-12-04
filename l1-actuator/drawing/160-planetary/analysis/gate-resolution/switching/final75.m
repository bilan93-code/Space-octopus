% Duplicate each selected electrical fixture with clamp enabled and failed open.
% C8 and the IC pin are present in both. Variant scripts supply actual mounting tolerance.
sets={'enhanced','proof','parts','scaling','zero'};names={'operating','layout_grid','component_grid','energy_grid','zero_grid'};prefixes={'z','t','p','m','n'};Ns=[176 108 48 66 12];
chunk=str2double(getenv('TILE_CHUNK'));if isnan(chunk),chunk=0;end
for kind=1:length(sets)
 output=['r75-' names{kind}];if ~exist(output,'dir'),mkdir(output);end
 for n=1:Ns(kind)
   if chunk>0 && mod(n-1,6)+1~=chunk,continue;end
   if kind==5,nm=sprintf('n%02d',n);else,nm=sprintf('%s%03d',prefixes{kind},n);end
   q=[sets{kind} '/' nm];src=fileread([q '/cell.lib']);dk=fileread([q '/cell.circuit']);
   for state=0:1
      % Pin capacitance endpoints swap with state; independent C8/IC corners in stateful study.
      if state==0,ext=950;ci=20;ce=6;else,ext=1050;ci=300;ce=.5;end
      u=2*n-1+state;id=sprintf('s%03d',u);p=[output '/' id];if ~exist(p,'dir'),mkdir(p);end
      [l,c]=selected75(src,dk,state,ce,ext,ci);
      d=fopen([p '/cell.lib'],'w');fprintf(d,'%s',l);fclose(d);d=fopen([p '/cell.circuit'],'w');fprintf(d,'%s',c);fclose(d);d=fopen([p '/ready'],'w');fprintf(d,'ready');fclose(d);
   end
 end
end
