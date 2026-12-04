% Read the emitted positive GND zone itself, preserving its antipad contours.
file='review-exports/gerber/power_carrier-In1_Cu.gbr';s=char(fileread(file));i=strfind(s,'G36*');z=strfind(s,'G37*');assert(length(i)==1&&length(z)==1&&contains(s(1:i(1)),'%TO.N,GND*%'));
coords=regexprep(s(i+4:z-1),'X(-?\d+)Y(-?\d+)D0([12])\*','$1 $2 $3');a=reshape(sscanf(coords,'%f'),3,[])';ix=find(a(2:end,3)==1)+1;
x1=a(ix-1,1)/1e6;y1=a(ix-1,2)/1e6;x2=a(ix,1)/1e6;y2=a(ix,2)/1e6;
rows=regexp(char(strtrim(fileread('power-segments.csv'))),'\r?\n','split');f=fopen('reference-coverage.csv','w');fprintf(f,'phase,net,segment_mm,In1_GND_at_centerline_mm,max_gap_this_segment_mm\n');
for j=2:numel(rows);kv=regexp(rows{j},',','split');A=[str2double(kv{5}) str2double(kv{6})];B=[str2double(kv{7}) str2double(kv{8})];ln=norm(B-A);N=ceil(ln/.10);ground=0;gap=0;maxgap=0;for k=1:N;P=A+(B-A)*(k-.5)/N;sel=find((y1>P(2))~=(y2>P(2)));xx=x1(sel)+(P(2)-y1(sel)).*(x2(sel)-x1(sel))./(y2(sel)-y1(sel));inside=mod(sum(xx>P(1)),2);if inside;ground=ground+1;gap=0;else;gap=gap+1;maxgap=max(maxgap,gap);end;end;fprintf(f,'%s,%s,%.6f,%.6f,%.6f\n',kv{1},kv{2},ln,ln*ground/N,ln*maxgap/N);end;fclose(f);
