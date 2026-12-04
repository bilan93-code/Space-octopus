% Native assembly of the verified placed board and frozen copper, without an external routing adapter.
a=strtrim(fileread('placed.layout'));c=fileread('routing-copper.inc');assert(a(end)=='}'&&contains(c,'track GATE')&&contains(c,'via '));
f=fopen('gate_tile.circuit.layout','w');fprintf(f,'%s\n%s}\n',strtrim(a(1:end-1)),c);fclose(f);
