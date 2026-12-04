addpath('../../../../analysis/thermal');
d=round_sheet(4,9);
fprintf('390.595 uJ at 11.432A, 25%% added + scaled with highest phase peak if above the measured current. Three simultaneous peak hard-switch events per period, conductive channel heat remaining after 6us event occupancy. Thermal ECO and actual pour map.\n');
for mode=[1 2]
    angles=0;if mode==1;angles=0:10:350;end
    r=zeros(numel(angles),18);
    for j=1:numel(angles);r(j,:)=round_point(d,9,mode,angles(j),45,1,1);end
    v=max(r,[],1);
    fprintf('Peak-event envelope mode %d: ',mode);fprintf('%.3f ',v(1:13));fprintf('; residual %.3g W\n',v(17));
end
