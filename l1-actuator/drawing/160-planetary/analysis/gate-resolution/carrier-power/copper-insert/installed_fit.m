% Nominal 3-stage laminate with matching full-depth and stepped conductor cavities.
% Copies verified part geometry from the same revision. No overlap allowances are assumed.
mkdir('mechanical');list=dir('../mechanical/*.part');for i=1:numel(list);n=char(list(i).name);if ~strcmp(n,'pc_disk.part');copyfile(['../mechanical/' n],['mechanical/' n]);end;end
copyfile('../mechanical/gate_tile_assy.assembly','mechanical/gate_tile_assy.assembly');for c={'drain_insert','coin_plus','coin_minus'};n=c{1};copyfile(['../../thermal/cooling-hardware/' n '.part'],['mechanical/' n '.part']);end
q=[-34 25;-17 25;9 25;26 25;-9 -9;8 -9];sh=[-34 47;9 47;-9 -24];tr=[-46 -30;-28 -45;-50 18;52 23;20 -39];cb=[-49 -.5;-32 -15;39 -39];
cols=[-.975 -1.30;.975 -1.30;.975 1.30;.80 1.30;.80 2.8;3.5 2.8;3.5 4;4 4;4 12;-4 12;-4 4;-3.5 4;-3.5 2.8;-.80 2.8;-.80 1.30;-.975 1.30];heads=[-1.70 .71;1.70 .71;1.70 2.81;1.235 2.81;1.235 4.655;.035 4.655;.035 2.81;-1.70 2.81];upr=[.035 1.315;1.235 1.315;1.235 4.655;.035 4.655];th=[.30 .30 1.20];z=[0 .30 .60];
for lay=1:3;n=sprintf('pc_insert_%d',lay);f=fopen(['mechanical/' n '.part'],'w');fprintf(f,'runmat 0.7\nstd 1\npart %s { sketch s on origin.xy { outside=circle(center=[0 mm,0 mm],radius=69 mm)\n',n);h=0;
 for k=0:5;h=h+1;ho(f,h,63*[cosd(k*60) sind(k*60)],1.6);end
 for k=1:6;for x=[-2.54 0 2.54];if x~=0||lay<3;h=h+1;ho(f,h,q(k,:)+[x 0],.7);end;end
 if lay==1;shape=[-4 4;4 4;4 12;-4 12];elseif lay==2;shape=[-2.5 5.5;2.5 5.5;2.5 10.5;-2.5 10.5];else;shape=cols;end;outline(f,sprintf('c%d',k),shape+q(k,:));end
 for k=1:5;for y=[-3.81 3.81];for x=[-3.81 -1.27 1.27 3.81];h=h+1;ho(f,h,tr(k,:)+[x y],.7375);end;end;end
 for k=1:3;for x=[-3.75 3.75];h=h+1;ho(f,h,cb(k,:)+[x 0],.55);end;sg=1;if k==3;sg=-1;end;for j=1:2;ar=heads;if lay==3;ar=upr;end;outline(f,sprintf('s%d_%d',k,j),sh(k,:)+sg*(3-2*j)*ar);end;end
 fprintf(f,'}\nfeature b=extrude(profile=sketch.s,distance=%.3f mm,mode=new)\noutput %s={body=feature.b.body,color="#487657"}\n}\n',th(lay),n);fclose(f);
end
original=char(strtrim(fileread('../mechanical/power_tiles.assembly')));b=regexprep(original,'(?m)^[^\n]*use part pc_disk as carrier[^\n]*','');b=strrep(b,'assembly power_tiles {','assembly insert_power_tiles {');f=fopen('mechanical/insert_power_tiles.assembly','w');fprintf(f,'%s\n',b(1:end-1));
for k=1:3;occ(f,sprintf('pc_insert_%d',k),sprintf('substrate%d',k),[0 0 z(k) 0]);end
for k=1:6;occ(f,'drain_insert',sprintf('C110_Q%d',k),[q(k,:) 0 0]);end
for k=1:3;rot=0;if k==3;rot=180;end;occ(f,'coin_plus',sprintf('C110_SH%d_pos',k),[sh(k,:) 0 rot]);occ(f,'coin_minus',sprintf('C110_SH%d_neg',k),[sh(k,:) 0 rot]);end;fprintf(f,'}\n');fclose(f);
function ho(f,n,c,r);fprintf(f,'h%d=circle(center=[%.4f mm,%.4f mm],radius=%.4f mm)\n',n,c,r);end
function outline(f,n,p);for j=1:size(p,1);v=p(1+mod(j,size(p,1)),:);fprintf(f,'%s_%d=line(start=[%.4f mm,%.4f mm],end=[%.4f mm,%.4f mm])\n',n,j,p(j,:),v);end;end
function occ(f,n,id,p);fprintf(f,'use part %s as %s {placement={placement=offset,offset={translation=[%.4f mm,%.4f mm,%.4f mm],rotation={rotation=axis_angle,axis=[0,0,1],angle=%.4f deg}}}}\n',n,id,p);end
