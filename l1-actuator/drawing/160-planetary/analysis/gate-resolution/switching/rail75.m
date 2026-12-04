% Independent +12.15/-1.65 V rail corner for the 54 V loaded half bridge.
% Use the adverse source-current prior, high-shared-source gate rebound case,
% and hot/fast drive with maximum C7 loop ESL. Preserve both device polarities.
dirout='r75-rail_corner';if ~exist(dirout,'dir'),mkdir(dirout);end
n=0;
for side=0:1
 for scenario=[12 45 67]
  for j=0:10
   for sink=0:1
    k=2*(scenario+88*side+j)-1+sink;id=sprintf('s%03d',k);
    parent=['r75-operating/' id];
    lib=fileread([parent '/cell.lib']);src=fileread([parent '/cell.circuit']);
    lib=regexprep(lib,'(?m)^(VNEG [^\n ]+ [^\n ]+) -[0-9.]+$','$1 -1.65');
    lib=regexprep(lib,'(?m)^(VNL [^\n ]+ [^\n ]+) -[0-9.]+$','$1 -1.65');
    src=regexprep(src,'from = -[0-9.]+ V, to = [0-9.]+ V','from = -1.65 V, to = 12.15 V');
    if scenario==12
      lib=strrep(lib,'CHL 2n','CHL 8n');lib=strrep(lib,'CLL 2n','CLL 8n');
    end
    n=n+1;out=sprintf('%s/s%03d',dirout,n);if ~exist(out,'dir'),mkdir(out);end
    f=fopen([out '/cell.lib'],'w');fprintf(f,'%s',lib);fclose(f);
    f=fopen([out '/cell.circuit'],'w');fprintf(f,'%s',src);fclose(f);
    f=fopen([out '/parent.txt'],'w');fprintf(f,'%s\n',parent);fclose(f);
   end
  end
 end
end
assert(n==132);
