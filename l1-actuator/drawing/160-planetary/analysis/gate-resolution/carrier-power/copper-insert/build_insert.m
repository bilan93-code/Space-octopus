% Issue 2C variant. Mill and bond buried coins per vendor drawings; no live solder mask through to orthogonal net.
s=char(fileread('../power_carrier.circuit.layout'));pack=char(fileread('../carrier_packages.circuit'));sc=char(fileread('../power_carrier.circuit'));copyfile('../placements.csv','placements.csv');
% Wide-shunt force pad centers stay fixed. Only force land length extends along its rotated Y direction.
s=strrep(s,'size=[2.29,2.03]','size=[3.64,2.03]');pack=strrep(pack,'size=[2.29,2.03]','size=[3.64,2.03]');
pattern='footprint COIN_SURFACE={pads=[{number="1",shape=rect,layers=smd,at=[0,0],size=[1.95,2.60],mask=false,paste=false},{number="2",shape=rect,layers=smd,at=[0,2.05],size=[1.60,1.50],mask=false,paste=false},{number="3",shape=rect,layers=smd,at=[0,3.40],size=[7.00,1.20],mask=false,paste=false},{number="4",shape=rect,layers=smd,at=[0,8],size=[8,8],mask=false,paste=false}]}';
pack=[pack sprintf('\n') pattern sprintf('\n')];s=strrep(s,' net VBUS',sprintf(' %s\n net VBUS',strrep(pattern,'footprint ','package ')));
sp='part "DRAIN_INSERT_COLLECTOR"={category=connector,prefix="FC",manufacturer="Project",package=COIN_SURFACE,pins=[{name=P1,pad="1",type=passive},{name=P2,pad="2",type=passive},{name=P3,pad="3",type=passive},{name=P4,pad="4",type=passive}]}';sc=strrep(sc,'sheet main {',sprintf('%s\nsheet main {',sp));
for k=1:6;phs={'U','V','W'};net=['DH_' phs{ceil(k/2)}];if mod(k,2)==0;net=['PH_' phs{k/2}];end;sc=strrep(sc,'sheet main {',sprintf('sheet main {\ncomponent FC%d={part="DRAIN_INSERT_COLLECTOR"}',k));sc=strrep(sc,['connect=[net.' net ','],sprintf('connect=[net.%s,FC%d.P1,FC%d.P2,FC%d.P3,FC%d.P4,',net,k,k,k,k));end
f=fopen('power_carrier.circuit','w');fprintf(f,'%s',sc);fclose(f);
f=fopen('carrier_packages.circuit','w');fprintf(f,'%s',pack);fclose(f);s=strtrim(s);s=s(1:end-1);
q=[-34 25;-17 25;9 25;26 25;-9 -9;8 -9];hs=[-34 47;9 47;-9 -24];ph={'U','V','W'};removed=0;
for i=1:3;sg=1;if i==3;sg=-1;end;nn={'VBUS',['DH_' ph{i}]};for e=1:2;sgn=sg*(3-2*e);up=hs(i,:)+[.635 2.985]*sgn;for x=[-.38 .38];for y=[-.70 0 .70];needle=sprintf(' via %s={at=[%.4f,%.4f],size=0.700,drill=0.320}',nn{e},up+[x y]);assert(contains(s,needle));s=strrep(s,needle,'');removed=removed+1;end;end;end;end
for k=1:6;cc=q(k,:)+[0 8];net=['DH_' ph{ceil(k/2)}];if mod(k,2)==0;net=['PH_' ph{k/2}];end;for x=[-1.8 0];for y=[-2.0 0 2.0];needle=sprintf(' via %s={at=[%.4f,%.4f],size=0.700,drill=0.320}',net,cc+[x y]);assert(contains(s,needle));s=strrep(s,needle,'');removed=removed+1;end;end;end
s=regexprep(s,'(?m)^\s*track HKS_[UVW]_N = [^\n]*','');
% Take the fast W crossbar south of the MOSFET rows to clear the oppositely energized Q5 collector.
for layer={'F.Cu','In3.Cu'};l=layer{1};for k=1:3;wd=[1.6 2.35 1.65];a=[-6.46 -9;-6.46 -5.4;8 -5.4;8 -9];needle=sprintf(' track PH_W={layer=%s,width=%.4f,from=[%.4f,%.4f],to=[%.4f,%.4f]}',l,wd(k),a(k,:),a(k+1,:));assert(contains(s,needle));s=strrep(s,needle,'');end;end
assert(removed==72);f=fopen('power_carrier.circuit.layout','w');fprintf(f,'%s\n',s);g=fopen('inserts.csv','w');fprintf(g,'name,net,local_center_x_mm,local_center_y_mm,core_X_mm,core_Y_mm,z_from_bottom_mm,z_end_mm\n');
for layer={'F.Cu','In3.Cu'};l=layer{1};t(f,'PH_W',l,1.60,[-6.46 -9;-6.46 -12.6]);t(f,'PH_W',l,2.35,[-6.46 -12.6;8 -12.6]);t(f,'PH_W',l,1.65,[8 -12.6;8 -9]);end
for i=1:3;sg=1;if i==3;sg=-1;end;c=hs(i,:);t(f,['HKS_' ph{i} '_N'],'F.Cu',.30,[c+[1.27 -3.28]*sg;c+[1.9 -3.28]*sg;c+[3 -1.45]*sg;c+[3 0]*sg;c+[-7 0]*sg]);end
for i=1:3;sg=1;if i==3;sg=-1;end;nn={'VBUS',['DH_' ph{i}]};for e=1:2;sgn=sg*(3-2*e);up=hs(i,:)+[.635 2.985]*sgn;bt=hs(i,:)+[0 1.76]*sgn;
 keep(f,sprintf('sh%d_%d_core',i,e),up,[1.20 3.34]);keep(f,sprintf('sh%d_%d_head',i,e),bt,[3.40 2.10]);
 fprintf(g,'sh%d_%d_core,%s,%.3f,%.3f,1.20,3.34,0.00,1.80\n',i,e,nn{e},up);fprintf(g,'sh%d_%d_shoulder,%s,%.3f,%.3f,3.40,2.10,0.00,0.60\n',i,e,nn{e},bt);
 if e==1
  depart=up+[1.90*sgn 0];via(f,nn{e},depart);t(f,nn{e},'B.Cu',.65,[bt;bt+[1.9*sgn 0];depart]);t(f,nn{e},'F.Cu',.65,[up;depart]);
 else
  t(f,nn{e},'B.Cu',.80,[bt;up]);
 end
 end;end
for k=1:6;net=['DH_' ph{ceil(k/2)}];if mod(k,2)==0;net=['PH_' ph{k/2}];end;c=q(k,:);fprintf(f,' footprint FC%d={package=COIN_SURFACE,at=[%.4f,%.4f],rotation=0,pads={"1"=%s,"2"=%s,"3"=%s,"4"=%s}}\n',k,c,net,net,net,net);
 ce={c,c+[0 2.05],c+[0 3.40],c+[0 8],c+[0 8]};sz={[1.95 2.60],[1.6 1.50],[7 1.20],[8 8],[5 5]};for j=1:5;name=sprintf('q%d_%d',k,j);if j==1||j==2;name=[name '_drain'];end;keep(f,name,ce{j},sz{j});fprintf(g,'Q%d_%d,%s,%.3f,%.3f,%.2f,%.2f,',k,j,net,ce{j},sz{j});if j<=3;fprintf(g,'0.60,1.80\n');elseif j==4;fprintf(g,'0.00:0.30+0.60,1.80\n');else;fprintf(g,'0.30,0.60\n');end;end;end
fprintf(f,'}\n');fclose(f);fclose(g);
function keep(f,id,c,sz);tr='true';if contains(id,'_drain');tr='false';end;p=.25;lo=c-sz/2-p;hi=c+sz/2+p;fprintf(f,' keepout %s={layers=[In1.Cu,In2.Cu,In3.Cu,In4.Cu],tracks=%s,vias=true,pours=true,outline=[[%.4f,%.4f],[%.4f,%.4f],[%.4f,%.4f],[%.4f,%.4f]]}\n',id,tr,lo,hi(1),lo(2),hi,lo(1),hi(2));end
function t(f,n,l,w,p);for j=1:size(p,1)-1;fprintf(f,' track %s={layer=%s,width=%.4f,from=[%.4f,%.4f],to=[%.4f,%.4f]}\n',n,l,w,p(j,:),p(j+1,:));end;end
function via(f,n,p);fprintf(f,' via %s={at=[%.4f,%.4f],size=.60,drill=.28}\n',n,p);end
