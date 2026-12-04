addpath('../../../../analysis/thermal');
for id=[8 9]
    d=round_sheet(4,id);
    fprintf('Case %d, actual pour outline model, 4mm PCB median/mean/min/max effective copper: %.1f / %.1f / %.1f / %.1f um.\n',id,1000*median(d.cufilm),1000*mean(d.cufilm),1000*min(d.cufilm),1000*max(d.cufilm));
    for mode=[0 1 2]
        angles=0;if mode==1;angles=0:10:350;end
        r=zeros(numel(angles),18);
        for j=1:numel(angles);r(j,:)=round_point(d,id,mode,angles(j),45,1);end
        v=max(r,[],1);
        fprintf('Case %d, mode %d: ',id,mode);fprintf('%.3f ',v(1:13));
        fprintf('; max energy residual %.3g W\n',v(17));
    end
end
