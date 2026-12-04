function audit_copper_coverage(final_csv, refinement_dir, artwork_root)
% Compare an independently integrated profile and nominal Excellon bores against
% every layer, and reconcile every local cell with the global artwork areas.
raw=readmatrix(fullfile(final_csv,'copper-grid-4mm.csv'),'NumHeaderLines',1);
old=readmatrix(fullfile(refinement_dir,'copper-grid-4mm.csv'),'NumHeaderLines',1);
[X,Y]=meshgrid(-72:4:72);
assert(size(raw,1)==1369 && size(raw,2)==9);
assert(all(raw(:,1)==X(:)) && all(raw(:,2)==Y(:)));
assert(all(old(:,1)==X(:)) && all(old(:,2)==Y(:)));
b=raw(:,3);c=raw(:,4:9);area=sum(c,1);assert(all(b>=0) && all(b<=16.000001));
for layer=1:6;assert(all(c(:,layer)>=0) && all(c(:,layer)<=b+1e-8));end
profile=fileread(fullfile(artwork_root,'gerber','controller-Edge_Cuts.gbr'));
contours=regexp(profile,'(?m)^X(-?\d+)Y(-?\d+)D(0[12])\*','tokens');
n=0;twice=zeros(13,1);px=0;py=0;
for k=1:numel(contours)
    row=contours{k};x=str2double(row{1})*1e-6;y=str2double(row{2})*1e-6;
    if strcmp(row{3},'02');n=n+1;else;twice(n)=twice(n)+px*y-py*x;end
    px=x;py=y;
end
assert(n==13);areas=sort(abs(twice)/2,'descend');profile_area=areas(1)-sum(areas(2:13));
drill=fileread(fullfile(artwork_root,'drill','controller-PTH-1-6.drl'));
lines=regexp(drill,'\r?\n','split');diam=zeros(10,1);n_bores=zeros(10,1);active=0;
for k=1:numel(lines)
    v=char(lines{k});
    if startsWith(v,'T')
        def=regexp(v,'^T(\d+)C([.\d]+)$','tokens','once');
        if isempty(def);active=str2double(v(2:end));else;diam(str2double(def{1}))=str2double(def{2});end
    elseif startsWith(v,'X');assert(active>0);n_bores(active)=n_bores(active)+1;end
end
bores=sum(pi*(diam.^2).*n_bores/4);solid=profile_area-bores;
assert(sum(n_bores)==545 && abs(sum(b)-solid)<0.12);
totals=fileread(fullfile(final_csv,'copper-layer-areas.csv'));
layer_rows=regexp(totals,'(?m)^\w+_Cu,(\d+),([.\d]+),([.\d]+),([.\d]+),([.\d]+),([.\d]+)','tokens');
assert(numel(layer_rows)==6);names={'F','In1','In2','In3','In4','B'};
fprintf('Profile signed coordinates yield %.8f mm2. Twelve interior cutouts remove %.8f mm2.\n',profile_area,sum(areas(2:13)));
fprintf('545 circular bores yield %.8f mm2; profile less bores = %.8f mm2; scanline solid area %.8f mm2; difference %+.8f mm2.\n',bores,solid,sum(b),sum(b)-solid);
d=abs(c-old(:,4:9));
for k=1:6
  v=layer_rows{k};a=str2double(v{5});assert(abs(a-area(k))<.00001);
  fprintf('%s: %.6f mm2 copper, %.5f%% of substrate, global refinement delta %+.6f mm2 and max cell delta %.6f mm2.\n',names{k},area(k),100*area(k)/sum(b),area(k)-sum(old(:,k+3)),max(d(:,k)));
end
t=[70;35;35;35;35;70];film=c*t/16;inside=X(:).^2+Y(:).^2<=69^2;
fprintf('Area-weighted geometrical foil thickness %.5f um on physical substrate; copper foil volume %.4f cm3.\n',sum(c*t)/sum(b),sum(c*t)/1e6);
fprintf('Geometry-only foil over cell centers inside the OD: mean %.5f, median %.5f, min %.5f, max %.5f um.\n',mean(film(inside)),median(film(inside)),min(film(inside)),max(film(inside)));
fprintf('Refinement max equivalent-film change in any cell: %.6f um.\n',max(abs((c-old(:,4:9))*t/16)));
end
