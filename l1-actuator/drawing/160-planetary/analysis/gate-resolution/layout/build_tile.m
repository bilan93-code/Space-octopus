% Native RunMat 0.7.2. Driver tile local coordinates in millimetres. G / D / S at x=0/2.54/5.08.
% Each row: name, part, footprint, category, ordered net list, x y theta, side, height.
refs={'U1','RON','ROFF','RGS','D1','D2','C1','C2','C3','C4','J1','J2','J3','C5','C6','C7','R1','R2','C8'};
parts={'UCC5350MCDR','RC1206FR-0775RL','RC0805FR-076R8L','RC0805FR-0747KL','SS14-E3/61T','SS14-E3/61T','GRM21BR71H104KA01L','GRM21BR71H104KA01L','GRM21BR71E225KA73L','GRM21BR71H104KA01L','PRIMARY_SOLDER_TAILS','ISOLATED_SOLDER_TAILS','IRLB4030_GATE_SOURCE_PICKOFF','GRM31CR71A226KE15L','GRM32ER71E226KE15L','C1206C333J5GACTU','RC0805FR-0710KL','RC0805FR-0710KL','GRM1885C1H102JA01D'};
fp={'TID','R12','S08','S08','SMA','SMA','S08','S08','S08','S08','LOGIC4','BIAS3','LEADS','C1206','C1210','C1206','S08','S08','C0603'};
cat={'integrated_circuit','resistor','resistor','resistor','diode','diode','capacitor','capacitor','capacitor','capacitor','connector','connector','connector','capacitor','capacitor','capacitor','resistor','resistor','capacitor'};
landnets={{'VCC1','PWM','INHIBIT','GND_LOGIC','VPOS','OUT','GATE','GND_VEE'},{'OUT','GATE'},{'DISCH','OUT'},{'GATE','KSOURCE'},{'DISCH','GATE'},{'GATE','GND_VEE'},{'VCC1','GND_LOGIC'},{'VPOS','GND_VEE'},{'VPOS','GND_VEE'},{'KSOURCE','GND_VEE'},{'VCC1','PWM','INHIBIT','GND_LOGIC'},{'VPOS','GND_VEE','KSOURCE'},{'GATE','KSOURCE'},{'KSOURCE','GND_VEE'},{'VPOS','KSOURCE'},{'GATE','KSOURCE'},{'PWM','GND_LOGIC'},{'INHIBIT','VCC1'},{'GATE','GND_VEE'}};
pos=[.8 7.2 -90 0;-1.85 2.375 180 0;-4.35 4.8 0 0;-3.3 -6.0 0 1;-4.35 -1.85 -90 0;2.4 -3.3 180 1;.8 11 180 1;.8 4.4 180 1;.8 2.4 180 1;5.08 2.6 -90 1;.8 15 0 0;1.4 -9.35 0 0;0 0 0 0;6.4 -4.6 -90 0;-.25 -6.0 0 0;2.54 -2.52 0 0;3.90 12.22 180 0;-2.40 12.22 180 0;2.07 2.70 0 0];
netlist={'VCC1','PWM','INHIBIT','GND_LOGIC','VPOS','OUT','GATE','GND_VEE','DISCH','KSOURCE'};
fn=fopen('tile_packages.circuit','w');fprintf(fn,'runmat 0.7\nstd 1\n');
ys=[1.905;.635;-.635;-1.905];makefp(fn,'TID',[-2.7+zeros(4,1) ys;2.7+zeros(4,1) flipud(ys)],repmat([1.55 .60],8,1),[-3.72 -2.75 3.72 2.75],[3.9 4.9 1.75],0);
makefp(fn,'R12',[-1.40 0;1.40 0],repmat([1.3 1.8],2,1),[-2.3 -1.1 2.3 1.1],[3.2 1.6 .61],0);
makefp(fn,'C1206',[-1.40 0;1.40 0],repmat([1.3 1.8],2,1),[-2.3 -1.1 2.3 1.1],[3.2 1.6 1.8],0);
makefp(fn,'C1210',[-1.40 0;1.40 0],repmat([1.3 2.71],2,1),[-2.25 -1.60 2.25 1.60],[3.2 2.5 2.5],0);
makefp(fn,'C0603',[-.750 0;.750 0],repmat([.80 .95],2,1),[-1.40 -.70 1.40 .70],[1.60 .8 .9],0);
makefp(fn,'S08',[-.825 0;.825 0],repmat([1.05 1.40],2,1),[-1.57 -.90 1.57 .90],[2.0 1.25 1.25],0);
makefp(fn,'SMA',[-1.765 0;1.765 0],repmat([1.75 1.8],2,1),[-2.94 -1.7 2.94 1.7],[4.5 2.79 2.29],0);
makefp(fn,'LOGIC4',[4.5 0;1.5 0;-1.5 0;-4.5 0],repmat([1.7 2.6],4,1),[-5.5 -1.48 5.5 1.48],[0 0 0],0);
makefp(fn,'BIAS3',[-3.3 0;0 0;3.3 0],repmat([1.8 2.6],3,1),[-4.45 -1.5 4.45 1.5],[0 0 0],0);
makefp(fn,'LEADS',[0 0;5.08 0],repmat([1.85 2.4],2,1),[-1.10 -1.27 6.18 1.27],[0 0 0],1.4);fclose(fn);
f=fopen('gate_tile.circuit','w');fprintf(f,'runmat 0.7\nstd 1\nuse "./tile_packages.circuit"\ncircuit gate_tile {\n root = main\n');
makers={'Texas Instruments','Yageo','Yageo','Yageo','Vishay','Vishay','Murata','Murata','Murata','Murata','Project','Project','Project','Murata','Murata','KEMET','Yageo','Yageo','Murata'};
for i=1:numel(refs)
 if ~any(strcmp(parts(1:i-1),parts{i}))
  fprintf(f,' part "%s" = { category = %s, prefix = "%s", manufacturer = "%s", package = %s, pins = [',parts{i},cat{i},refs{i}(1),makers{i},fp{i});
  for p=1:numel(landnets{i});typ='passive';if i==1;if any(p==[1 4 5 8]);typ='power_in';elseif any(p==[2 3]);typ='input';elseif p==6;typ='output';end;end
   if p>1;fprintf(f,',');end;fprintf(f,'{name=P%d, pad="%d", type=%s}',p,p,typ);end;fprintf(f,'] }\n');
 end
end
fprintf(f,' sheet main {\n');for i=1:numel(refs);fprintf(f,' component %s = {part="%s"}\n',refs{i},parts{i});end
for k=1:numel(netlist);n=netlist{k};if any(strcmp({'VCC1','GND_LOGIC','VPOS','GND_VEE','KSOURCE'},n));fprintf(f,' net %s = {power_flag=true}\n',n);end
 fprintf(f,' connect = [net.%s',n);for i=1:numel(refs);for p=1:numel(landnets{i});if strcmp(n,landnets{i}{p});fprintf(f,',%s.P%d',refs{i},p);end;end;end;fprintf(f,']\n');end;fprintf(f,' }\n}\n');fclose(f);
f=fopen('placed.layout','w');fprintf(f,'runmat 0.7\nstd 1\nuse circuit gate_tile\nlayout gate_tile {\n stackup rigid {\n finish=ENIG\n');
for i=1:4;ls={'F.Cu','In1.Cu','In2.Cu','B.Cu'};fprintf(f,' layer "%s" = {kind=copper, thickness=0.035, weight=1, material=copper}\n',ls{i});if i<4;th=[.16 .38 .16];fprintf(f,' layer d%d = {kind=core,thickness=%.3f,material=fr4}\n',i,th(i));end;end;fprintf(f,' }\n');
fprintf(f,' outline=[[-6.3,-11.2],[8.2,-11.2],[8.2,17.2],[-6.3,17.2]]\n limits={clearance=.20, track=.18, via_diameter=.55, drill=.25, annular=.125, hole_to_hole=.3, copper_to_edge=.40}\n');
defs=char(fileread('tile_packages.circuit'));beg=strfind(defs,'footprint TID');fprintf(f,'%s\n',strrep(defs(beg(1):end),'footprint ','package '));
for n=1:numel(netlist);fprintf(f,' net %s\n',netlist{n});end
for i=1:numel(refs)
 fprintf(f,' footprint %s = {package=%s, at=[%.4f,%.4f], rotation=%.1f, ',refs{i},fp{i},pos(i,1:3));if pos(i,4);fprintf(f,'side=bottom, ');end;fprintf(f,'pads={');
 for p=1:numel(landnets{i});if p>1;fprintf(f,',');end;fprintf(f,'"%d"=%s',p,landnets{i}{p});end;fprintf(f,'}}\n');
end
fprintf(f,' cutout = [');for k=0:47;if k>0;fprintf(f,',');end;fprintf(f,'[%.4f,%.4f]',2.54+1.00*cos(2*pi*k/48),1.00*sin(2*pi*k/48));end;fprintf(f,']\n');
% An all-layer transverse isolation strip under the complete IC. Primary enters only from +Y, secondary from -Y.
fprintf(f,' keepout isolation_barrier = {layers=[F.Cu,In1.Cu,In2.Cu,B.Cu], tracks=true, vias=true, pours=true, outline=[[-6.3,5.50],[8.2,5.50],[8.2,8.90],[-6.3,8.90]]}\n');
fprintf(f,'}\n');fclose(f);
function makefp(f,id,xy,sz,cy,b,dr)
 fprintf(f,'footprint %s = {\n pads=[',id);for j=1:size(xy,1);if j>1;fprintf(f,',');end;fprintf(f,'{number="%d",shape=rect,size=[%.3f,%.3f],at=[%.3f,%.3f],',j,sz(j,:),xy(j,:));if dr>0;fprintf(f,'layers=through,drill=%.2f}',dr);else;fprintf(f,'layers=smd}');end;end
 fprintf(f,'],\n courtyard=rect([%.3f,%.3f],[%.3f,%.3f])',cy);if b(3)>0;fprintf(f,', fab=[rect([%.3f,%.3f],[%.3f,%.3f])], body={height=%.3f,size=[%.3f,%.3f]}',-b(1:2)/2,b(1:2)/2,b(3),b(1:2));end
 if strcmp(id,'TID');fprintf(f,', silk=[circle([-2.7,2.60],0.12,fill=true)]');end
 if strcmp(id,'SMA');fprintf(f,', silk=[line([-.58,-.83],[-.58,.83])]');end
 if strcmp(id,'LOGIC4');fprintf(f,', silk=[circle([4.5,1.77],0.13,fill=true)]');end
 if strcmp(id,'BIAS3');fprintf(f,', silk=[circle([-4.65,0],0.13,fill=true)]');end
 if strcmp(id,'LEADS');fprintf(f,', silk=[circle([-.95,-1.62],0.12,fill=true)]');end
 fprintf(f,'\n}\n');
end
