function make_top_stencil(export_dir,board_dir,out_dir)
% Create only controller-F_Paste-U1-windowed.gbr in an existing output directory.
% All dimensions in mm. TI RTA0040B, 4219112/A, July 2018, example stencil.
rawfile=fullfile(export_dir,'gerber','controller-F_Paste.gbr');
out=fullfile(out_dir,'controller-F_Paste-U1-windowed.gbr');
raw=fileread(rawfile);
must={'%TF.GenerationSoftware,RunMat,runmat-circuit,0.7.2*%','%TF.FileFunction,Paste,Top*%','%TF.FilePolarity,Positive*%','%FSLAX46Y46*%','%MOMM*%','%LPD*%'};
for k=1:numel(must); assert(contains(raw,must{k})); end
board=fileread(fullfile(board_dir,'controller.circuit.layout'));
row=regexp(board,'(?m)^    footprint U1 = \{[^\n]*','match','once');
assert(contains(row,'RTA') && ~contains(row,'side = bottom'));
xy=regexp(row,'at = \[([-\d.]+), ([-\d.]+)\]','tokens','once');
center=[str2double(xy{1}),str2double(xy{2})];
% The square array is invariant to quarter turns. Any other rotation requires
% explicit geometry updates. Reject a changed package or differently sized EP.
ang=regexp(row,'rotation = ([-\d.]+)','tokens','once');assert(~isempty(ang));assert(mod(str2double(ang{1}),90)==0);
loc=regexp(raw,'(?m)^%TO.P,U1,41\*%$','start');assert(numel(loc)==1);
p=raw(loc:end); start=regexp(p,'(?m)^G36\*$','start','once'); stop=regexp(p,'(?m)^G37\*\n','end','once');assert(start>0 && stop>start);
head=raw(1:loc+start-2); old=p(start:stop); tail=p(stop+1:end);
assert(contains(p(1:start-1),'%TO.C,U1*%'));
d=poly_xy(old); assert(size(d,1)==5 && all(d(1,:)==d(end,:)));
bounds=[min(d(:,1)),max(d(:,1)),min(d(:,2)),max(d(:,2))];
assert(max(abs(bounds-[center(1)-1.8 center(1)+1.8 center(2)-1.8 center(2)+1.8]))<0.000002);
assert(abs(poly_area(d)-3.60^2)<1e-6);
assert(numel(regexp(old,'G36','match'))==1 && contains(tail(1:30),'%TD.AperFunction*%'));
% Nine 1.17 mm windows on 1.37 mm pitch. Eight straight chords per corner
% represent the 0.05 radius with <0.00025 mm radial departure.
pitch=1.37; width=1.17; rad=.05; h=width/2; n=8;
% Rounded squares traverse bottom, right, top and left edges, CCW.
a0=[-90 0 90 180]; corner=[h-rad,-h+rad;h-rad,h-rad;-h+rad,h-rad;-h+rad,-h+rad];
chunk=''; model_area=width^2-(4-pi)*rad^2; sumarea=0;
for iy=-1:1
  for ix=-1:1
    cc=center+[ix,iy]*pitch; pts=zeros(4*(n+1),2);
    for corner_id=1:4
      theta=(a0(corner_id)+(0:n)'*90/n)*pi/180;
      q=(corner_id-1)*(n+1)+(1:n+1);
      pts(q,1)=cc(1)+corner(corner_id,1)+rad*cos(theta);
      pts(q,2)=cc(2)+corner(corner_id,2)+rad*sin(theta);
    end
    pts=[pts;pts(1,:)]; nm=round(pts*1e6);
    block=sprintf('G36*\nX%dY%dD02*\n',nm(1,1),nm(1,2));
    for v=2:size(nm,1); block=[block sprintf('X%dY%dD01*\n',nm(v,1),nm(v,2))];end
    block=[block sprintf('G37*\n')];chunk=[chunk block];
    q=poly_xy(block); assert(all(q(1,:)==q(end,:)));
    assert(max(abs((max(q)+min(q))/2-cc))<1e-6);
    assert(max(abs(max(q)-min(q)-width))<1e-6);
    ar=poly_area(q);assert(abs(ar-model_area)<0.00006);sumarea=sumarea+ar;
  end
end
assert(numel(regexp(chunk,'G36','match'))==9 && abs(pitch-width-.20)<1e-10);
assert(isequal([head old tail],raw));
edited=[head chunk tail];f=fopen(out,'w');assert(f>=0);fwrite(f,edited);fclose(f);
q=fileread(out);assert(isequal(q,edited));assert(isequal(q(1:numel(head)),head) && isequal(q(end-numel(tail)+1:end),tail));
% Verify matching U1.41 top copper and top mask attributes in the unmodified raw set.
cu=fileread(fullfile(export_dir,'gerber','controller-F_Cu.gbr'));
mask=fileread(fullfile(export_dir,'gerber','controller-F_Mask.gbr'));
assert(contains(cu,'%TO.P,U1,41*%') && contains(mask,'%TO.P,U1,41*%'));
fprintf('Top U1.41 centered at (%.3f,%.3f) mm. Replaced one %.3f mm square by 9 rounded %.3f mm windows on %.3f mm pitch. Radius %.3f mm; web %.3f mm.\n',center(1),center(2),3.6,width,pitch,rad,pitch-width);
fprintf('Read-back polygons: total area %.5f mm2, %.2f%% of 4.15 mm square exposed pad, R0.05 chord sag %.4f um. TI example stencil thickness 0.125 mm.\n',sumarea,100*sumarea/4.15^2,1000*rad*(1-cos(pi/(4*n))));
fprintf('Compared all %d other top stencil bytes before/after U1.41. Wrote only %s; raw export untouched.\n',numel(head)+numel(tail),out);
end
function q=poly_xy(block)
  v=regexp(block,'(?m)^X(-?\d+)Y(-?\d+)D0[12]\*$','tokens');q=zeros(numel(v),2);
  for j=1:numel(v); d=v{j};q(j,:)=[str2double(d{1}),str2double(d{2})]*1e-6;end
end
function a=poly_area(q)
  q=q-q(1,:); a=abs(sum(q(1:end-1,1).*q(2:end,2)-q(2:end,1).*q(1:end-1,2)))/2;
end
