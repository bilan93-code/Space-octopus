% Native RunMat drawing from independently extracted ordered route vertices.
csv=char(fileread('gate-path-vertices.csv')); rows=regexp(csv,'(?m)^Q(\d),(OUT|RETURN),(\d+),([-0-9.]+),([-0-9.]+),([-0-9.]+)','tokens');
m=char(fileread('gate-loops.csv'));metrics=regexp(m,'(?m)^Q\d,[^\n]+','match');assert(numel(metrics)==6);
f=fopen('gate-paths.svg','w');fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="1320" height="866" viewBox="0 0 1320 866"><rect width="1320" height="866" fill="white"/><style>text{font-family:Arial,sans-serif;fill:#162c38}.head{font-size:30px;font-weight:bold}.sub{font-size:16px}.name{font-size:22px;font-weight:bold}.small{font-size:15px}</style>\n');
fprintf(f,'<text x="30" y="42" class="head">Installed DRV8353S gate-drive and source-return copper</text><text x="30" y="74" class="sub">Top view of the same motor-stage area in every panel. Vertical transitions project to points. All coordinates in mm.</text>');
line(f,32,104,75,104,'#176894',4,''); line(f,358,104,401,104,'#c24c26',4,'');fprintf(f,'<text x="84" y="110" class="sub">Gate output through 4.7 Ω to G</text><text x="410" y="110" class="sub">Driver SH/SP return to S</text><text x="680" y="110" class="sub">Dashed grey: device pin separation. Dark dots: layer transfers.</text>');
phase={'U high','U low','V high','V low','W high','W low'};scale=5.80;
for j=1:6
  col=mod(j-1,3);r=floor((j-1)/3);x=30+col*428;y=140+r*326;ox=x+193;oy=y+211;
  fprintf(f,'<rect x="%.1f" y="%.1f" width="407" height="297" fill="#f7f9fa" stroke="#d5dfe2"/><text x="%.1f" y="%.1f" class="name">Q%d · %s</text>',x,y,x+12,y+29,j,phase{j});
  vv=sscanf(char(metrics{j}),'Q%d,%d,%d,%f,%f,%f,%f,%f');
  fprintf(f,'<text x="%.1f" y="%.1f" class="small">Gate %.1f mm · return %.1f mm</text>',x+12,y+52,vv(4),sum(vv(5:7)));
  for n=1:2
    if n==1;id='OUT';color='#176894';else;id='RETURN';color='#c24c26';end
    p=zeros(0,3);
    for i=1:numel(rows); t=rows{i};if str2double(t{1})==j && strcmp(t{2},id);p(end+1,:)=[str2double(t{4}) str2double(t{5}) str2double(t{6})];end;end
    assert(size(p,1)>2);xx=ox+p(:,1)*scale;yy=oy-p(:,2)*scale;
    for i=1:size(p,1)-1
      if abs(p(i,3)-p(i+1,3))>.01;fprintf(f,'<circle cx="%.2f" cy="%.2f" r="3" fill="#162c38"/>',xx(i),yy(i));else;line(f,xx(i),yy(i),xx(i+1),yy(i+1),color,2.4,'');end
    end
    if n==1;g=[xx(end) yy(end)];a=[xx(1) yy(1)];else;s=[xx(end) yy(end)];b=[xx(1) yy(1)];end
  end
  line(f,g(1),g(2),s(1),s(2),'#697a81',1.3,'stroke-dasharray="3 3"');line(f,a(1),a(2),b(1),b(2),'#697a81',1.3,'');
  fprintf(f,'<circle cx="%.1f" cy="%.1f" r="3.5" fill="#176894"/><circle cx="%.1f" cy="%.1f" r="3.5" fill="#c24c26"/>',g,s);
  line(f,x+14,y+277,x+14+10*scale,y+277,'#344651',2,'');fprintf(f,'<text x="%.1f" y="%.1f" class="small">10 mm</text>',x+23+10*scale,y+283);
end
fprintf(f,'<text x="30" y="815" class="sub">Low-side return includes the high-current source-to-shunt stem and shunt-pad takeoff. Gate and 0 Ω link bodies are drawn as pad chords.</text><text x="30" y="844" class="sub">Dimensions describe ordered trace centerlines. Plane currents, package bond wires, pin contact depth and current distribution require measurement.</text></svg>');fclose(f);
function line(f,x,y,x2,y2,c,w,pat)
 fprintf(f,'<line x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f" stroke="%s" stroke-width="%.1f" stroke-linecap="round" %s/>',x,y,x2,y2,c,w,pat);
end
