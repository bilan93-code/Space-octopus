raw=fileread('coupon-probe-pairs.tsv'); rows=regexp(raw,'(?m)^([A-Z_]+)\t(J[0-9]+)\t[^\t\n]+\t([-0-9.]+)\t([-0-9.]+)\t([-0-9.]+)\t([-0-9.]+)','tokens');assert(numel(rows)==5);
model=cell(5,1);jn=cell(5,1);probe=zeros(5,4);for i=1:5;r=rows{i};model{i}=char(r{1});jn{i}=char(r{2});for j=1:4;probe(i,j)=str2double(r{j+2});end;end
f=fopen('coupon-probes.svg','w');start(f);txt(f,54,64,34,'Isolation and probe access','bold');txt(f,56,95,16,'Reference coordinates use the proposed layout datum on sheet 1. All dimensions in mm.','normal');
txt(f,60,158,22,'U1   TI DW0016B isolation land pattern','bold');
a=32;z=252;for pin=1:16
 if pin<=8;x=-4.875;y=(4.5-pin)*1.27;else;x=4.875;y=(pin-12.5)*1.27;end
 cx=280+a*x;cy=330-a*y;col='#b78d56';if any(pin==[7 12 13]);col='#bec6c4';end
 fillrect(f,cx-a*.825,cy-a*.30,a*1.65,a*.60,col,'#5e675f',.7);
 txt(f,cx+sign(x)*39-8,cy+4,13,num2str(pin),'normal');
end
fillrect(f,280-a*3.8,330-a*5.25,7.6*a,10.5*a,'none','#708485',1.0);ln(f,280-a*4.05,330,280+a*4.05,330,'#557383',1.4);txt(f,212,320,16,'8.10 copper gap','bold');
bl(f,65,544,{'16 lands, 1.65 × 0.60 on 1.27 pitch. Row centres 9.75 apart.','HV land pattern keeps 8.10 between input and output copper.','Reserve X27.95 to 36.05 on every layer. Extend clear to the edges.','Keep NC7, NC12 and NC13 off all routed nets. The A14-to-B11','live-land edge gap is 3.21; two NC lands lie between them.'});
txt(f,671,158,22,'J7–J11   Differential device contacts','bold');
txt(f,671,199,13,'HEADER / SIGNAL','bold');txt(f,856,199,13,'POSITIVE (X, Y)','bold');txt(f,1062,199,13,'NEGATIVE (X, Y)','bold');
for i=1:5
 yy=239+(i-1)*53;ln(f,668,yy-22,1290,yy-22,'#cdcfbf',.7);
 txt(f,671,yy,16,[jn{i},'   ',model{i}],'bold');txt(f,856,yy,16,sprintf('(%.2f, %.2f)',probe(i,1),probe(i,2)),'normal');txt(f,1062,yy,16,sprintf('(%.2f, %.2f)',probe(i,3),probe(i,4)),'normal');
end
bl(f,671,542,{'Put the differential tips directly at both component contacts.','The 2.54 mm headers provide lower-bandwidth access.','For Q1 VDS, probe Q1 drain (61.00, 52.00) and source','(63.54, 52.00). Keep high- and low-side measurement returns','independent with isolated differential instrumentation.'});
txt(f,60,725,21,'Power and driver routing targets','bold');bl(f,60,757,{'Place the DC ceramics against the Q1/Q2 commutation loop. Check DC bias capacitance, loop inductance and probe clearance.','Kelvin returns terminate separately at the source leads and at the inner shunt-land edges. Keep clamp diodes beside the gate leads.','Verify the specific connector insulation, accessible-parts protection and fixture fault latency before releasing a routed prototype.'});
footer(f,'02 / 02','Package dimensions and contact coordinates are reviewed. Crowded routing, creepage certification and fixture integration remain open.');fclose(f);
function start(f);fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="420mm" height="297mm" viewBox="0 0 1380 976"><rect width="1380" height="976" fill="#fbfaf5"/><g font-family="DejaVu Sans, sans-serif" fill="#20343b">');end
function txt(f,x,y,s,str,w);fprintf(f,'<text x="%g" y="%g" font-size="%g" font-weight="%s">%s</text>',x,y,s,w,str);end
function bl(f,x,y,lines);for j=1:numel(lines);txt(f,x,y+25*(j-1),14,lines{j},'normal');end;end
function fillrect(f,x,y,w,h,fill,stroke,sw);fprintf(f,'<rect x="%.3f" y="%.3f" width="%.3f" height="%.3f" fill="%s" stroke="%s" stroke-width="%g"/>',x,y,w,h,fill,stroke,sw);end
function ln(f,x,y,xx,yy,c,w);fprintf(f,'<line x1="%g" y1="%g" x2="%g" y2="%g" stroke="%s" stroke-width="%g"/>',x,y,xx,yy,c,w);end
function cir(f,x,y,r,col,bd,w);fprintf(f,'<circle cx="%g" cy="%g" r="%g" fill="%s" stroke="%s" stroke-width="%g"/>',x,y,r,col,bd,w);end
function footer(f,n,note);ln(f,54,914,1325,914,'#6c8387',1);txt(f,55,946,15,note,'normal');txt(f,1260,946,15,n,'bold');fprintf(f,'</g></svg>');end
