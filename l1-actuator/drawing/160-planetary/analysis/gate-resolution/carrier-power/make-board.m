Q=[-34 25;-17 25;9 25;26 25;-9 -9;8 -9];high=[-34 47;9 47;-9 -24];term=[-46 -30;-28 -45;-50 18;52 23;20 -39];bulk=[-49 -.5;-32 -15;39 -39];ph={'U','V','W'};refs={};pn={};pkg={};ends={};pose=zeros(0,3);
for i=1:5;refs{end+1}=sprintf('J%d',i);pn{end+1}='7460307';pkg{end+1}='REDCUBE7460307';ns={'VBUS','GND','PH_U','PH_V','PH_W'};ends{end+1}=repmat(ns(i),1,8);pose(end+1,:)=[term(i,:) 0];end
for i=1:3
 p=ph{i};sg=1;if i==3;sg=-1;end; hi=Q(2*i-1,:);lo=Q(2*i,:);hs=high(i,:);ls=lo+[7.2 7.5*sg];hrot=90*sg;lc=hs+[5.3 2.985]*sg;if i==1;lc(1)=lc(1)+1.4;end;
 n={['G_' p 'H'],['DH_' p],['PH_' p],['G_' p 'L'],['LS_' p],['HKS_' p '_P'],['HKS_' p '_N'],['KS_' p '_P'],['KS_' p '_N']};
 rr={sprintf('Q%d',2*i-1),sprintf('Q%d',2*i),['RH' p],sprintf('RS%d',i),sprintf('C%d',12+i),sprintf('CB%d',i),['JH' p],['JL' p],sprintf('RK%dP',i),sprintf('RK%dN',i),sprintf('TG%d',2*i-1),sprintf('TG%d',2*i)};
 parts={'IRLB4030PbF','IRLB4030PbF','WSK25125L000DEA','WSLP2512R0100FEA','C3225X7R2A105K250AB','UPM2A471MHD','HIGH_SENSE_TAIL3','LOW_SENSE_TAIL2','RC0603JR-070RL','RC0603JR-070RL','GATE_WITNESS','GATE_WITNESS'};
 pack={'TO220_IRLB4030','TO220_IRLB4030','WSK2512_5M','WSLP2512_10M','MLCC1210','RADIAL16_P7_5','LINK3','LINK2','R0603','R0603','LINK1','LINK1'};
 nodes={{n{1},n{2},n{3}},{n{4},n{3},n{5}},{'VBUS',n{6},n{7},n{2}},{n{5},'GND'},{'VBUS','GND'},{'VBUS','GND'},{n{6},n{7},'VBUS'},{n{8},n{9}},{n{5},n{8}},{'GND',n{9}},{n{1}},{n{4}}};
 % Low positive sense link contacts the shunt land edge separately; no gate current flows through it.
 poses=[hi 0;lo 0;hs hrot;ls hrot;lc 90*(1-sg);bulk(i,:) 0;hs+[-7*sg 0] hrot;ls+[8 0] hrot;ls+[4.40 -2.855*sg] 0;ls+[4.40 2.855*sg] 0;hi+[-6.85 -.50] 0;lo+[-6.85 -.50] 0];
 refs=[refs rr];pn=[pn parts];pkg=[pkg pack];ends=[ends nodes];pose=[pose;poses];
 refs=[refs,{sprintf('THQ%d',2*i-1),sprintf('THQ%d',2*i),['THR' p]}];pn=[pn,{'DRAIN_COLD_FACE','DRAIN_COLD_FACE','SHUNT_SPLIT_COLD_FACE'}];pkg=[pkg,{'PRESS8','PRESS8','SPLIT_CONTACT'}];ends=[ends,{{n{2}},{n{3}},{'VBUS',n{2}}}];pose=[pose;hi+[0 8] 0;lo+[0 8] 0;hs 90*(1-sg)];
end

nets={'VBUS','GND'};for i=1:3;p=ph{i};nets=[nets,{['G_' p 'H'],['DH_' p],['PH_' p],['G_' p 'L'],['LS_' p],['HKS_' p '_P'],['HKS_' p '_N'],['KS_' p '_P'],['KS_' p '_N']}];end
f=fopen('placed.layout','w');fprintf(f,'runmat 0.7\nstd 1\nuse circuit power_carrier\nlayout power_carrier {\n stackup rigid {\n finish=ENIG\n');lsn={'F.Cu','In1.Cu','In2.Cu','In3.Cu','In4.Cu','B.Cu'};
for i=1:6;fprintf(f,'layer "%s"={kind=copper,thickness=.070,weight=2,material=copper}\n',lsn{i});if i<6;d=[.16 .20 .66 .20 .16];fprintf(f,'layer d%d={kind=core,thickness=%.3f,material=fr4}\n',i,d(i));end;end;fprintf(f,'}\noutline=');poly(f,[0 0],69,180);fprintf(f,'\nlimits={clearance=.25,track=.20,via_diameter=.55,drill=.25,annular=.125,hole_to_hole=.3,copper_to_edge=.5,silk_to_pad=.12}\n');
lib=char(fileread('carrier_packages.circuit'));beg=strfind(lib,'footprint TO220');fprintf(f,'%s\n',strrep(lib(beg(1):end),'footprint ','package '));
for k=1:numel(nets);fprintf(f,' net %s\n',nets{k});end;for i=1:numel(refs);fprintf(f,' footprint %s={package=%s,at=[%.4f,%.4f],rotation=%.2f,',refs{i},pkg{i},pose(i,1:2),pose(i,3)+180*strcmp(pkg{i},'TO220_IRLB4030'));if strcmp(pkg{i},'TO220_IRLB4030')||strncmp(refs{i},'TH',2);fprintf(f,'side=bottom,');end;fprintf(f,'pads={');for j=1:numel(ends{i});if j>1;fprintf(f,',');end;fprintf(f,'"%d"=%s',j,ends{i}{j});end;fprintf(f,'}}\n');end
for k=0:5;cen=63*[cosd(60*k) sind(60*k)];fprintf(f,'cutout=');poly(f,cen,1.6,36);fprintf(f,'\nkeepout mount%d={layers=[F.Cu,In1.Cu,In2.Cu,In3.Cu,In4.Cu,B.Cu], tracks=true, vias=true, pours=true, outline=',k);poly(f,cen,3.8,36);fprintf(f,'}\n');end;fprintf(f,'}\n');fclose(f);
f=fopen('placements.csv','w');fprintf(f,'ref,part,package,x_mm,y_mm,angle_deg,side\n');for i=1:numel(refs);side='F';if strcmp(pkg{i},'TO220_IRLB4030')||strncmp(refs{i},'TH',2);side='B';end;fprintf(f,'%s,%s,%s,%.4f,%.4f,%.1f,%s\n',refs{i},pn{i},pkg{i},pose(i,1:2),pose(i,3)+180*strcmp(pkg{i},'TO220_IRLB4030'),side);end;fclose(f);
function poly(f,c,r,n);fprintf(f,'[');for a=0:n-1;if a>0;fprintf(f,',');end;fprintf(f,'[%.4f,%.4f]',c(1)+r*cos(2*pi*a/n),c(2)+r*sin(2*pi*a/n));end;fprintf(f,']');end
