% Read the verified RunMat coordinate table. Arrays expressed in millimetres.
raw=fileread('coupon-positions.tsv'); rows=regexp(raw,'(?m)^([A-Za-z0-9]+)\t([A-Za-z0-9]+)\t([-0-9.]+)\t([-0-9.]+)\t([-0-9.]+)\t([-0-9.]+)\t([-0-9.]+)\t([-0-9.]+)\t([-0-9.]+)','tokens');n=numel(rows);
names=cell(n,1);kinds=cell(n,1);pose=zeros(n,3);bound=zeros(n,4);
for i=1:n;r=rows{i};names{i}=char(r{1});kinds{i}=char(r{2});for j=1:3;pose(i,j)=str2double(r{j+2});end;for j=1:4;bound(i,j)=str2double(r{j+5});end;end
assert(n==44);cut=[27.95 36.05];bw=116;bh=86;gmin=inf;
for i=1:n;for j=1:i-1;v=bound(i,:);w=bound(j,:);dx=max([0,v(1)-w(3),w(1)-v(3)]);dy=max([0,v(2)-w(4),w(2)-v(4)]);sep=hypot(dx,dy);if sep<gmin;gmin=sep;ia=i;ib=j;end;end;end
emin=min([min(bound(:,1)) min(bound(:,2)) bw-max(bound(:,3)) bh-max(bound(:,4))]);
out='coupon-layout-plan.svg';f=fopen(out,'w');start(f);txt(f,54,64,34,'Double-pulse coupon','bold');txt(f,56,95,16,'Component-side fixture planning drawing  |  millimetres  |  Ground laboratory unit','normal');
sc=7.1;ox=80;oy=762;X=@(v)ox+sc*v;Y=@(v)oy-sc*v;
fillrect(f,X(0),Y(bh),sc*bw,sc*bh,'#eef4f3','#2e4b54',2);fillrect(f,X(cut(1)),Y(bh),sc*(cut(2)-cut(1)),sc*bh,'#d7e5ed','#9eb9c4',.8);
for x=0:10:110;ln(f,X(x),Y(0),X(x),Y(0)+6,'#526b72',1);txt(f,X(x)-6,Y(0)+25,12,num2str(x),'normal');end
for y=0:10:80;ln(f,X(0)-6,Y(y),X(0),Y(y),'#526b72',1);txt(f,X(0)-32,Y(y)+4,12,num2str(y),'normal');end
txt(f,X(2),Y(81),14,'LOGIC','bold');txt(f,X(42),Y(81),14,'FLOATING GATE DRIVES','bold');txt(f,X(88),Y(81),14,'POWER','bold');
for i=1:n
 t=kinds{i};v=bound(i,:);x=pose(i,1);y=pose(i,2);p=names{i};col='#e8dfce';bd='#7a6553';
 if any(strcmp(t,{'M4','CAN','TO220','2512'}));col='#edd4aa';bd='#8f632e';elseif startsWith(t,'H');col='#dfe6ee';bd='#536981';elseif strcmp(t,'DW');col='#466578';bd='#233d4b';end
 if strcmp(t,'CAN');cir(f,X(x),Y(y),8.55*sc,col,bd,1.3);else;fillrect(f,X(v(1)),Y(v(4)),sc*(v(3)-v(1)),sc*(v(4)-v(2)),col,bd,1.1);end
 if strcmp(t,'M4')
  fprintf(f,'<rect x="%g" y="%g" width="%g" height="%g" fill="none" stroke="#99651a" stroke-dasharray="4 3"/>',X(x-9),Y(y+9),18*sc,18*sc);cir(f,X(x),Y(y),2*sc,'#fcf9eb','#966933',1);txt(f,X(x)-23,Y(y)-22,15,p,'bold');
 elseif strcmp(t,'DW')
  for pin=1:16;if pin<=8;xx=x-4.875;yy=y+(4.5-pin)*1.27;else;xx=x+4.875;yy=y+(pin-12.5)*1.27;end;fillrect(f,X(xx-.825),Y(yy+.30),sc*1.65,sc*.6,'#fbebbb','#988740',.4);end
  fprintf(f,'<text x="%g" y="%g" fill="#ffffff" font-size="16" font-weight="bold" text-anchor="middle">U1</text>',X(x),Y(y)+5);
 elseif strcmp(t,'TO220')
  for j=-1:1;cir(f,X(x+j*2.54),Y(y),2.3,'#f9f2d8','#4b4c42',1);end;txt(f,X(x)-10,Y(y)+14,10,p,'bold');
 else
  fs=9.4;if strcmp(t,'CAN');fs=15;end;fprintf(f,'<text x="%g" y="%g" font-size="%g" font-weight="bold" text-anchor="middle" fill="#253b41">%s</text>',X(x),Y(y)+3,fs,p);
 end
end
txt(f,55,832,15,'116 × 86 mm proposed board outline. Datum is the lower-left corner. Top view, +X right and +Y up.','normal');
txt(f,55,858,14,sprintf('44 rectangular courtyard envelopes checked; minimum separation %.2f mm (%s / %s), board edge %.2f mm.',gmin,names{ia},names{ib},emin),'normal');
txt(f,55,883,14,'Dashed 18 × 18 mm squares reserve top tool access at the three M4 terminals.','normal');
txt(f,945,181,22,'Fixture connections','bold');txt(f,945,218,16,'J1  Protected DC bus +','bold');txt(f,945,245,16,'J2  Power return','bold');txt(f,945,272,16,'J3  Half-bridge switch node','bold');
txt(f,945,320,16,'J4  Logic and fault control','bold');bl(f,945,348,{'1  3.3 V      2  logic return','3  INA       4  INB','5  DISABLE   6  logic return'});
txt(f,945,455,16,'J5 / J6  Split gate supplies','bold');bl(f,945,482,{'1  +12 V','2  Kelvin source midpoint','3  −1.5 V','J5 floats with Q1 source (SW).','J6 floats with Q2 source above RS1.'});
txt(f,945,647,16,'External energy and inhibit hardware','bold');bl(f,945,674,{'300 µH nominal pulse inductor','Characterized source/sink and disconnect','Independent latch, pulse limiter and reset'});
footer(f,'01 / 02','Planning dimensions only. No routed copper or manufacturing artwork.');fclose(f);
function start(f);fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="420mm" height="297mm" viewBox="0 0 1380 976"><rect width="1380" height="976" fill="#fbfaf5"/><g font-family="DejaVu Sans, sans-serif" fill="#20343b">');end
function txt(f,x,y,s,str,w);fprintf(f,'<text x="%g" y="%g" font-size="%g" font-weight="%s">%s</text>',x,y,s,w,str);end
function bl(f,x,y,lines);for j=1:numel(lines);txt(f,x,y+25*(j-1),14,lines{j},'normal');end;end
function fillrect(f,x,y,w,h,fill,stroke,sw);fprintf(f,'<rect x="%.3f" y="%.3f" width="%.3f" height="%.3f" fill="%s" stroke="%s" stroke-width="%g"/>',x,y,w,h,fill,stroke,sw);end
function ln(f,x,y,xx,yy,c,w);fprintf(f,'<line x1="%g" y1="%g" x2="%g" y2="%g" stroke="%s" stroke-width="%g"/>',x,y,xx,yy,c,w);end
function cir(f,x,y,r,col,bd,w);fprintf(f,'<circle cx="%g" cy="%g" r="%g" fill="%s" stroke="%s" stroke-width="%g"/>',x,y,r,col,bd,w);end
function footer(f,n,note);ln(f,54,914,1325,914,'#6c8387',1);txt(f,55,946,15,note,'normal');txt(f,1260,946,15,n,'bold');fprintf(f,'</g></svg>');end
