% Render energy grid points directly from the selected RunMat native sweep.
t=fileread('switching/75-energy-envelope.csv');
r=regexp(t,'(?m)^([0-9.]+),([0-9.]+),([0-9.]+),','tokens');assert(numel(r)==11);
x=zeros(11,1);h=x;q=x;
for i=1:11;cols=r{i};x(i)=str2double(char(cols{1}));h(i)=str2double(char(cols{2}));q(i)=str2double(char(cols{3}));end
f=fopen('switching-energy.svg','w');assert(f>0);
fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 880 582" role="img" aria-labelledby="title desc"><title id="title">Switching work versus phase current</title><desc id="desc">Positive terminal work per hard and quiet device per carrier. The quiet device has an isolated maximum of 35.74 microjoules at 9 amperes.</desc><rect width="880" height="582" fill="white"/><g font-family="sans-serif" fill="#142633">');
fprintf(f,'<text x="62" y="42" font-size="27" font-weight="bold">Switching energy by phase current</text><text x="62" y="70" font-size="15">75 Ω on, 6.8 Ω off, 33 nF at the MOSFET and 1 nF at the clamp pin</text>');
for panel=1:2
 y0=112+(panel-1)*200;yh=118;xl=80;xr=815;
 if panel==1;v=h;vmax=600;step=200;col='#075873';name='Hard-switching MOSFET';else;v=q;vmax=45;step=15;col='#ae4d18';name='Quiet MOSFET';end
 fprintf(f,'<text x="80" y="%d" font-size="17" font-weight="bold">%s  (µJ per carrier)</text>',y0,name);
 for g=0:step:vmax;y=y0+24+yh*(1-g/vmax);fprintf(f,'<path d="M 80 %.1f H 815" stroke="#dce2e5"/><text x="71" y="%.1f" font-size="12" text-anchor="end">%d</text>',y,y+4,g);end
 oldx=xl;oldy=y0+yh;
 for i=1:11
   cx=xl+(xr-xl)*x(i)/15;cy=y0+24+yh*(1-v(i)/vmax);
   if i>1;fprintf(f,'<line x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f" stroke="%s" stroke-width="2"/>',oldx,oldy,cx,cy,col);end
   fprintf(f,'<circle cx="%.2f" cy="%.2f" r="3.8" fill="%s"/>',cx,cy,col);
   oldx=cx;oldy=cy;
 end
 for i=0:3:15;cx=xl+(xr-xl)*i/15;fprintf(f,'<text x="%.2f" y="%.2f" text-anchor="middle" font-size="12">%d</text>',cx,y0+24+yh+18,i);end
end
fprintf(f,'<text x="447" y="502" text-anchor="middle" font-size="15">Absolute instantaneous phase current (A)</text><text x="62" y="539" font-size="13">Points are upper values from the modeled grid. Hard and quiet axes have different scales.</text><text x="62" y="559" font-size="13">The thermal calculation retains the 9 A quiet-device peak at higher currents and adds an uncertainty allowance.</text></g></svg>');
fclose(f);
