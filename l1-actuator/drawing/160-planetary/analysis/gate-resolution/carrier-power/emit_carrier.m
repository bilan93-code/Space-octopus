% Materialize each independent native stage with an identical device definition.
d=char(fileread('device-table.inc')); inputs={'emit-circuit.inc','emit-board.inc'}; targets={'make-schematic.m','make-board.m'};
for i=1:2; f=fopen(targets{i},'w');fprintf(f,'%s\n%s',d,char(fileread(inputs{i})));fclose(f);end
