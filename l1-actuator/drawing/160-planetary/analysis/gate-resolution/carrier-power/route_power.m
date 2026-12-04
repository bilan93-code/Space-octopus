% Native power copper: intentionally explicit shape and electrode coordinates. Carrier input and phase terminal currents stay on classed broad paths.
q=[-34 25;-17 25;9 25;26 25;-9 -9;8 -9];high=[-34 47;9 47;-9 -24];term=[-46 -30;-28 -45;-50 18;52 23;20 -39];ph={'U','V','W'};base=char(strtrim(fileread('placed.layout')));f=fopen('power-local.layout','w');fprintf(f,'%s\n',base(1:end-1));
shield(f,'GND','power_return_primary','[In1.Cu]',68);shield(f,'VBUS','bus_upstream','[In2.Cu]',68);shield(f,'GND','power_return_secondary','[In4.Cu]',68);
for i=1:5;n={'VBUS','GND','PH_U','PH_V','PH_W'};c=term(i,:);p(f,n{i},sprintf('terminal_%d',i),'[F.Cu, In3.Cu, B.Cu]',c+[-5.20 -5.20],c+[5.20 5.20],4);end
for i=1:3
 pfx=ph{i};sw=['PH_' pfx];dh=['DH_' pfx];lsn=['LS_' pfx];sg=1;if i==3;sg=-1;end;hh=q(2*i-1,:);ll=q(2*i,:);hs=high(i,:);ls=ll+[7.2 7.5*sg];lc=hs+[5.3 2.985]*sg;if i==1;lc(1)=lc(1)+1.4;end;
 % Pads 1/4 carry current. Pads 2/3 are independent high-side Kelvin leads.
 in=hs+[.635 2.985]*sg;post=hs+[-.635 -2.985]*sg;lowp=ls+[0 -2.855*sg];lowg=ls+[0 2.855*sg];
 capP=lc+[-1.425*sg 0];capN=lc+[1.425*sg 0];
 for x=[-.32 .32];for y=[-.80 0 .80];via(f,'VBUS',capP+[x y],.68,.30);via(f,'GND',capN+[x y],.68,.30);end;end
 for x=[-.38 .38];for y=[-.70 0 .70];via(f,'VBUS',in+[x y],.7,.32);end;end
 % Load current upstream plus and distributed return, with direct ceramic to I1.
 t(f,'VBUS','F.Cu',1.50,[capP;in]);
 for x=[-1.32 -.44 .44 1.32];for y=[-.35 .35];via(f,'GND',lowg+[x y],.70,.35);end;end
 % Drain path right at the high-current electrode. Geometrically parallel F/B branches with through connections at Q high drain and shunt I2.
 for x=[-.38 .38];for y=[-.70 0 .70];via(f,dh,post+[x y],.70,.32);end;end
 for l={'F.Cu','B.Cu'};layer=char(l{1});t(f,dh,layer,1.65,[hh;hh+[0 3.4*sg]]);t(f,dh,layer,3.8,[hh+[0 3.4*sg];post+[0 -4.4*sg]]);t(f,dh,layer,1.80,[post+[0 -4.4*sg];post]);end
 % Phase crossbar includes both high source and low drain. Pad-centred spur to each die, with F and In3 in parallel.
 hsour=hh+[2.54 0];tap_y=hh(2)-3.60*sg;crossL=[hsour(1) tap_y];crossR=[ll(1) tap_y];
 for l={'F.Cu','In3.Cu'};layer=char(l{1});t(f,sw,layer,1.60,[hsour;crossL]);t(f,sw,layer,2.35,[crossL;crossR]);t(f,sw,layer,1.65,[crossR;ll]);end
 % Off-module phase line uses two internal/external branches to the eight-pin terminal.
 if i==1;branch=[crossL;crossL+[-4.5 0];-41 18;-50 18];elseif i==2;branch=[crossR;32 21.4;40 21.4;52 23];else;branch=[crossR;27 -5.4;29 -10;29 -26;20 -39];end
 for l={'F.Cu','In3.Cu'};layer=char(l{1});t(f,sw,layer,3.70,branch);end
 % Low MOSFET source to shunt high land. Downstream GND always passes through RS. Via barrels may need filled/capped first article processes.
 lowS=ll+[2.54 0];knee=lowS+[0 2.40*sg];t(f,lsn,'F.Cu',1.55,[lowS;knee]);t(f,lsn,'F.Cu',2.70,[knee;lowp]);
 % Distinct electrode-side Kelvin pickup traces to 0-ohm links (pad1). Both links pad2 then go to a local measurement header.
 t(f,lsn,'F.Cu',.30,[lowp+[1.56 0];lowp+[3.65 0]]);t(f,'GND','F.Cu',.30,[lowg+[1.56 0];lowg+[3.65 0]]);
 % Gate pad witnesses only. Gate tiles make their direct high-frequency connection to MOSFET leads, per separate tile layout.
 gates={['G_' pfx 'H'],['G_' pfx 'L']};for j=1:2;loc=q(2*i-2+j,:);t(f,gates{j},'F.Cu',.35,[loc+[-2.54 0];loc+[-3.4 -.50];loc+[-6.85 -.50]]);end
 % 8x8 cold-face radiator islands reserved at the previously released centers. Top pads collect heat after its correct current electrode.
 nd={dh,sw};for j=1:2;loc=q(2*i-2+j,:);nm=nd{j};cc=loc+[0 8];p(f,nm,sprintf('cold_Q%d',2*i-2+j),'[B.Cu]',cc-4,cc+4,3);p(f,nm,sprintf('top_Q%d',2*i-2+j),'[F.Cu]',cc+[-2.6 -2.8],cc+[1.1 2.8],3);
  t(f,nm,'B.Cu',1.60,[loc;loc+[0 3.2]]);t(f,nm,'B.Cu',3.30,[loc+[0 3.2];cc]);
  for vx=[-1.8 0];for vy=[-2.0 0 2.0];via(f,nm,cc+[vx vy],.70,.32);end;end
 end
end
fprintf(f,'}\n');fclose(f);
function t(f,n,l,w,v);for j=1:size(v,1)-1;fprintf(f,' track %s={layer=%s,width=%.4f,from=[%.4f,%.4f],to=[%.4f,%.4f]}\n',n,l,w,v(j,:),v(j+1,:));end;end
function via(f,n,a,d,b);fprintf(f,' via %s={at=[%.4f,%.4f],size=%.3f,drill=%.3f}\n',n,a,d,b);end
function p(f,n,name,l,lo,hi,prio);fprintf(f,' pour %s={name=%s,layers=%s,outline=[[%.4f,%.4f],[%.4f,%.4f],[%.4f,%.4f],[%.4f,%.4f]],priority=%d,connect=solid}\n',n,name,l,lo,hi(1),lo(2),hi,lo(1),hi(2),prio);end
function shield(f,n,name,l,r);fprintf(f,' pour %s={name=%s,layers=%s,outline=[',n,name,l);for a=0:119;if a>0;fprintf(f,',');end;fprintf(f,'[%.4f,%.4f]',r*cos(2*pi*a/120),r*sin(2*pi*a/120));end;fprintf(f,'],priority=1,connect=solid}\n');end
