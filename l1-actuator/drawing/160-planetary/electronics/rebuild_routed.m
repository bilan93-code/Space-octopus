% Rebuild the round layout from its verified placement and native copper.
placed = strtrim(fileread('placement-only.layout'));
copper = fileread('routing-copper.inc');
assert(placed(end)=='}' && contains(copper,'pour ') && contains(copper,'track ') && contains(copper,'via '));
f = fopen('controller.circuit.layout','w');
assert(f >= 0);
fprintf(f,'%s\n%s}\n',strtrim(placed(1:end-1)),copper);
fclose(f);
