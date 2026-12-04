% Audit centerlines directly against complete native artwork; all lengths in mm.
board=char(fileread('power_carrier.circuit.layout'));ph={'U','V','W'};q=[-34 25;-17 25;9 25;26 25;-9 -9;8 -9];high=[-34 47;9 47;-9 -24];
f=fopen('power-paths.csv','w');fprintf(f,'phase,positive_cap_feed_mm,drain_feed_mm,phase_crossbar_mm,low_source_mm,forward_pcb_mm,plane_return_chord_mm,projected_area_mm2,phase_terminal_branch_mm,R_forward_mohm_85C,R_terminal_mohm_85C,L_close_nH,L_mid_nH,L_remote_nH,L_distant_nH,headroom_to_24nH_close,headroom_to_24nH_mid\n');
g=fopen('power-segments.csv','w');fprintf(g,'phase,net,layer,width_mm,x1,y1,x2,y2,length_mm\n');
s=fopen('power-paths.svg','w');fprintf(s,'<svg xmlns="http://www.w3.org/2000/svg" width="920" height="650" viewBox="0 0 920 650"><rect width="920" height="650" fill="#ffffff"/><g font-family="sans-serif" fill="#17323b"><text x="28" y="36" font-size="26" font-weight="bold">Three routed switching loops</text><text x="28" y="62" font-size="15">Ø138 mm power carrier • top view • prototype engineering review</text><circle cx="329" cy="352" r="262.2" fill="#f0f5f3" stroke="#4b6b65" stroke-width="2"/>');
for k=0:5;a=63*[cosd(60*k) sind(60*k)];dot(s,a,1.6,'white');end
cl={'#c45b30','#007b78','#5b64ae'};Rsheet=1.724e-8*(1+.00393*(85-20))/.000063*1000;
for i=1:3
 p=ph{i};sg=1;if i==3;sg=-1;end;hi=q(2*i-1,:);lo=q(2*i,:);hs=high(i,:);ls=lo+[7.2 7.5*sg];lc=hs+[5.3 2.985]*sg;if i==1;lc(1)=lc(1)+1.4;end
 capP=lc+[-1.425*sg 0];capN=lc+[1.425*sg 0];i1=hs+[.635 2.985]*sg;i2=hs+[-.635 -2.985]*sg;hsour=hi+[2.54 0];lp=ls+[0 -2.855*sg];lg=ls+[0 2.855*sg];lowS=lo+[2.54 0];a=hsour+[0 -3.60*sg];b=lo+[0 -3.60*sg];
 v={ [capP;i1], [hi;hi+[0 3.4*sg];i2+[0 -4.4*sg];i2], [hsour;a;b;lo], [lowS;lowS+[0 2.4*sg];lp] }; w={1.50,[1.65 3.80 1.80],[1.60 2.35 1.65],[1.55 2.70]};nets={'VBUS',['DH_' p],['PH_' p],['LS_' p]};layers={'','B.Cu','In3.Cu',''};
 if i==1;branch=[a;a+[-4.5 0];-41 18;-50 18];elseif i==2;branch=[b;32 21.4;40 21.4;52 23];else;branch=[b;27 -5.4;29 -10;29 -26;20 -39];end
 R=0;L=zeros(1,4);lengths=zeros(1,4);h=[.16 .23 .8 1.4];
 for j=1:4;v0=v{j};ww=w{j};for z=1:size(v0,1)-1;pa=v0(z,:);pb=v0(z+1,:);di=norm(pb-pa);width=ww(z);verify(board,nets{j},'F.Cu',width,pa,pb);if ~isempty(layers{j});verify(board,nets{j},layers{j},width,pa,pb);end
  fprintf(g,'%s,%s,F.Cu,%.3f,%.4f,%.4f,%.4f,%.4f,%.5f\n',p,nets{j},width,pa,pb,di);lenlines(s,pa,pb,width,cl{i},'');lengths(j)=lengths(j)+di;R=R+Rsheet*di/width/(1+~isempty(layers{j}));u=width./h;L=L+di*(120*pi/299792458*1e6)./(u+1.393+.667*log(u+1.444));end;end
 bl=0;for z=1:size(branch,1)-1;pa=branch(z,:);pb=branch(z+1,:);verify(board,nets{3},'F.Cu',3.70,pa,pb);verify(board,nets{3},'In3.Cu',3.70,pa,pb);bl=bl+norm(pb-pa);lenlines(s,pa,pb,2.0,'#749a9e','');end;rp=Rsheet*bl/(2*3.7);
 ring=[capP;i1;i2;flipud(v{2});hi;hsour;a;b;lo;lowS;lowS+[0 2.4*sg];lp;lg;capN;capP];ar=abs(sum(ring(1:end-1,1).*ring(2:end,2)-ring(1:end-1,2).*ring(2:end,1)))/2;
 fprintf(f,'%s,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.5f,%.5f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f\n',p,lengths,sum(lengths),norm(lg-capN),ar,bl,R,rp,L,24-L(1),24-L(2));
 lenlines(s,lg,capN,.35,'#455f72','stroke-dasharray="4 4"');dot(s,hs,1.7,cl{i});dot(s,ls,1.7,cl{i});dot(s,lc,1.1,'#d89e25');for j=1:2;pt=q(2*i-2+j,:);dot(s,pt,1.1,'#203640');end
 xy=branch(end,:);fprintf(s,'<text x="%.3f" y="%.3f" font-size="15" font-weight="bold">%s</text>',329+3.8*xy(1)+4,352-3.8*xy(2)-9,p);
end
fprintf(s,'<g font-size="15"><text x="625" y="141" font-size="18" font-weight="bold">Forward path</text><text x="625" y="171">Local ceramic positive</text><text x="625" y="196">4-terminal high-side shunt</text><text x="625" y="221">High FET → shared phase node</text><text x="625" y="246">Low FET → low-side shunt</text><text x="625" y="290" font-size="18" font-weight="bold">Distributed return</text><text x="625" y="320">In1 + In4 GND pours</text><text x="625" y="344">Dashed line is the straight</text><text x="625" y="368">chord used for area only.</text><text x="625" y="415" font-size="18" font-weight="bold">Terminal path</text><text x="625" y="444">Blue-grey 3.70 mm branches</text><text x="625" y="468">run on F.Cu and In3.Cu.</text><text x="625" y="523">Power section only</text><text x="625" y="547">All dimensions in millimetres</text></g></g></svg>');fclose(s);fclose(g);fclose(f);
function verify(t,n,l,w,a,b);needle=sprintf('track %s={layer=%s,width=%.4f,from=[%.4f,%.4f],to=[%.4f,%.4f]}',n,l,w,a,b);assert(contains(t,needle),'Native artwork differs from audited segment.');end
function lenlines(f,a,b,w,c,attr);fprintf(f,'<line x1="%.3f" y1="%.3f" x2="%.3f" y2="%.3f" stroke="%s" stroke-width="%.3f" stroke-linecap="round" %s/>',329+3.8*a(1),352-3.8*a(2),329+3.8*b(1),352-3.8*b(2),c,max(1,3.8*w),attr);end
function dot(f,a,r,c);fprintf(f,'<circle cx="%.3f" cy="%.3f" r="%.3f" fill="%s" stroke="#45616b"/>',329+3.8*a(1),352-3.8*a(2),3.8*r,c);end
