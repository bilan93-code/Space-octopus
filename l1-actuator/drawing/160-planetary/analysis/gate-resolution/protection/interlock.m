% RunMat 0.7.2. Enumerate six commands, five external conditions, manual edge and DFF memory.
state=0:8191;bits=zeros(13,numel(state));
for k=1:13; bits(k,:)=mod(floor(state/2^(k-1)),2);end
c=bits(1:6,:);hard=bits(7,:);phase=bits(8,:);enable=bits(9,:);rails=bits(10,:);por=bits(11,:);edge=bits(12,:);qprev=bits(13,:);
c1=c(1,:)&c(2,:);c2=c(3,:)&c(4,:);c3=c(5,:)&c(6,:);
pair=c1|c2|c3;a1=c(1,:)|c(2,:);a2=c(3,:)|c(4,:);a3=c(5,:)|c(6,:);eligible=~(a1|a2|a3);
f1=phase|pair;f2=(~enable)|(~rails);f3=f1|f2;f4=f3|(~por);clr=~(hard|f4);
q=clr&((~edge&qprev)|(edge&eligible));kill=~q;
mask=mod(state,64); independent=(mod(mask,4)==3)|(mod(floor(mask/4),4)==3)|(floor(mask/16)==3);
allowed=~hard & ~phase & enable & rails & por & ~independent;
expected=allowed & ((qprev & ~edge) | (edge & (mask==0)));
assert(all(q==expected));assert(sum(independent(1:64))==37);
assert(all(kill(find(independent))));assert(all(~q(find(~qprev & ~edge))));
% Pin-level wire break leaves all six QC taps high through 100kohm. Pulse overlap must persist to propagate.
fprintf('%d/8192 logical conditions match independent arithmetic truth oracle; %d/64 command words have a pair collision.\n',sum(q==expected),sum(independent(1:64)));
fprintf('High-side threshold to KILL target: 10+27+25+10+10+15=97ns. Pair collision to KILL target: 3x10 +3x10+10+10+15=95ns.\n');
fprintf('Open JCMD asserts all inputs high. Low default PWM with 10 kOhm driver shunt and 100 kOhm detector pullup: %.3fV at 3.3V.\n',3.3*10/110);
fprintf('Raw arm filter nominal 10kohm x 1uF on rising, 20kohm x 1uF after physical button release. 3.3V POR CT=100nF nominal delay %.1fms.\n',1000*(100/175+.0005));
% Contact-release witness, cross-coupled NANDs. Clear dominates set through the separate SET_N term.
% Repeat the original oracle with held button and previous release-witness state explicitly varied.
w_total=0;
for raw=[0 1];for prev_seen=[0 1]
 seen=clr & ((~raw) | prev_seen);d=(~(a1|a2|a3))&seen; q_new=clr & ((~edge&qprev)|(edge&d));
 safe_expected=allowed & ((qprev&~edge) | (edge&(mask==0)&((~raw)|prev_seen)));
 assert(all(q_new==safe_expected));assert(all(~q_new(find(~qprev & raw & ~prev_seen))));
 w_total=w_total+numel(q_new);
end;end
assert(w_total==32768);fprintf('%d extended release-witness cases passed. A held button across a fault cannot rearm while its debounce voltage is changing.\n',w_total);
