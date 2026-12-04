% Expose every linear-segment boundary, including the low-current hard floor.
v=readmatrix('common-envelope.csv');e=readmatrix('event-energies.csv');s=readmatrix('summary.csv');
kink=e(1,1)+(18-e(1,5))*(e(2,1)-e(1,1))/(e(2,5)-e(1,5));rows=zeros(0,7);
for i=1:size(v,1)
    assert(v(i,1)==s(i,1) && v(i,2)==s(i,2) && v(i,6)<=s(i,7)+1e-8);
    pk=v(i,5);mid=e(e(:,1)>kink & e(:,1)<pk,1);
    knots=[0;e(1,1);kink;mid;pk];
    for j=1:numel(knots)
        cur=knots(j);event=interp1(e(:,1),e(:,5),max(e(1,1),cur),'linear');
        hard=v(i,7)*max(18,event);quiet=v(i,7)*(12+.1*event);
        rows(end+1,:)=[v(i,1) v(i,2) cur hard quiet hard/2 quiet/2];
    end
end
writematrix(rows,'release-curves.csv');
% Existing DPT example: two 1 us edges and six us of dwell; retain the
% entire absolute waveform uncertainty even when subtracting DC conduction.
example=zeros(size(rows,1),10);
for j=1:size(rows,1)
    f=rows(j,1);eta=rows(j,2);cur=rows(j,3);pk=sqrt(2)*220/(160*eta*.2268);
    currents=[cur pk];
    off=(.10*1.02*(currents*8e-6)+.05*1.01*(54*2e-6+.080*6e-6)+.10*.05*8e-6)*1e6;
    u=off+2*54*currents*1e-3+1.5;
    hard=(rows(j,4)-u)/1.0302;quiet=(rows(j,5)-u)/1.0302;
    example(j,:)=[f eta cur u hard(1) quiet(1) hard(2) quiet(2) rows(j,5)];
end
writematrix(example,'instrument-example.csv');
for j=1:4
    peak=v(j,5);ref=interp1(e(:,1),e(:,5),peak,'linear');cap=v(j,7)*ref;
    fprintf('%.0f Hz eta %.2f crest %.4f A: reference hard pair %.4f uJ, raw hard cap %.4f uJ, delta %.4f uJ, %.4f percent of reference.\n',v(j,1),v(j,2),peak,ref,cap,cap-ref,100*(v(j,7)-1));
end
