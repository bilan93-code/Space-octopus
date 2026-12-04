% Qualified double-pulse acceptance is given per DUT over a hard/quiet cycle
% (turn-on plus turn-off). Separate positive terminal integrals of the two
% edges sum to the pair. Do not divide a pair equally between unequal edges.
X=dlmread('bounded-role-input.csv',',',0,0);
assert(size(X,2)==3 && all(diff(X(:,1))>0));
en=[max(X(:,2),7.94) 1.05*max(X(:,3),4.29)];
for i=2:size(en,1);en(i,:)=max(en(i,:),en(i-1,:));end
B=readmatrix('candidate-comparison.csv');
f=fopen('device-shelves.csv','w');
fprintf(f,'lower_current_A_exclusive,upper_current_A_inclusive,DPT_hard_pair_accept_uJ,DPT_quiet_pair_accept_uJ,thermal_hard_pair_uJ_including_margin,thermal_quiet_pair_uJ_including_margin\n');
for j=2:size(en,1)
  fprintf(f,'%.10g,%.10g,%.4f,%.4f,%.4f,%.4f\n',X(j-1,1),X(j,1),en(j,:),1.25*en(j,:));
end
fclose(f);
for k=1:4
 j=find(B(:,1)==k & B(:,2)==12000 & B(:,3)==2 & B(:,4)==5);
 fprintf('Mode %d: allowed simultaneous multiplier over tabulated DUT hard/quiet energies at 12 kHz (incl 25%%), %.5f.\n',k,B(j,18));
end
