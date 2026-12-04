raw=readmatrix('copper-grid-4mm.csv','NumHeaderLines',1);[X,Y]=meshgrid(-72:4:72);
assert(size(raw,1)==numel(X) && all(raw(:,1)==X(:)) && all(raw(:,2)==Y(:)));
assert(all(raw(:,3)<=16.00001) && all(raw(:,3)>=0));
cu=[.070 .035 .035 .035 .035 .070]'; % six ordered layers, thickness mm
area=raw(:,4:9);assert(all(area(:)>=-1e-8));assert(all(all(area<=16.0001)));
% Actual artwork includes the drilled/etched areas; divide by full finite
% volume (16mm2) and apply one directional-connectivity allowance. Through
% isolation/clearances/holes have already been counted by artwork extraction.
film=reshape(.60*area*cu/16,size(X));d=round_sheet(4,9,film);save('artwork.mat','d');
fprintf('Full artwork: effective thickness mean %.3f, median %.3f, min %.3f, max %.3f um over centers <=69mm. Residual %.3g W.\n',1000*mean(d.cufilm),1000*median(d.cufilm),1000*min(d.cufilm),1000*max(d.cufilm),d.port_error);
