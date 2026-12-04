% Build the axial interface drawing from the applied/released stack dimensions.
% The spring, hole and restraint stations are projected into a developed section.
f=fopen('../exchange/brake-section.svg','w');assert(f>=0);
fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="1450" height="940" viewBox="0 0 1450 940"><rect width="1450" height="940" fill="white"/><g font-family="Arial,sans-serif" fill="#13283b">');
fprintf(f,'<text x="52" y="52" font-size="34" font-weight="bold">B0 parking brake • axial interfaces</text><text x="53" y="84" font-size="18">Motor-side assembly in the spring-applied position. Dimensions in millimetres. Nominal beginning-of-life geometry.</text>');
% Geometry is scaled uniformly in the Z-R section. Axial zero = rear mount face.
fprintf(f,'<g transform="translate(128 688) scale(7.7 -7.7)" stroke="#13283b" stroke-width="0.16">');
yoke='#88a2b3'; a='#b1c6d1'; rotor='#ce784f'; lining='#efd398'; coil='#b66b40'; hub='#799e94'; titanium='#d7dce0';
box(f,0,24,10,71,yoke);box(f,10,24,40,34,yoke);box(f,10,49,40,55,yoke);box(f,10,55,23.88,71,yoke);
box(f,10.4,34.2,10.75,48.8,titanium);box(f,10.75,34.2,39.25,34.55,titanium);box(f,39.25,34.2,39.60,48.8,titanium);box(f,11.32,35.74,38.68,47.26,coil);
box(f,23.88,55.1,26.88,55.8,yoke);box(f,23.88,66.2,26.88,66.9,yoke);
fprintf(f,'<path fill="none" stroke="#566a78" stroke-width="0.72" d="');
for j=0:180, q=j/180;z=23.88+0.9+14.7*q;rr=61+3.9*cos(2*pi*7.75*q);if j==0,cmd='M';else,cmd='L';end;fprintf(f,'%s %.3f %.3f ',cmd,z,rr);end;fprintf(f,'"/>');
box(f,38.80,52.4,40.08,53.6,'#526776');box(f,40.38,23.5,50.38,70.5,a);
box(f,50.38,29,52.38,48,lining);box(f,50.38,48,51.03,49.45,lining);box(f,50.38,49.65,51.83,54,titanium);box(f,51.18,48.22,51.83,49.65,titanium);
box(f,52.38,21.5,55.38,50,rotor);box(f,55.38,29,57.38,48,lining);box(f,56.73,48,57.38,49.45,lining);
box(f,55.93,49.65,57.38,54,titanium);box(f,55.93,48.22,56.58,49.65,titanium);box(f,57.38,23.5,64.38,71,yoke);
box(f,31.98,10,48.98,16,hub);box(f,48.98,10,51.98,20,hub);box(f,51.98,13,52.38,28,rotor);
fprintf(f,'<path d="M -8 0 H 73" fill="none" stroke-dasharray="1.5 0.8" stroke="#64727e" stroke-width="0.18"/></g>');
textat(f,56,694,'shaft axis',15);textat(f,64,126,'R',17);textat(f,710,695,'+Z',17);
% Indexed leader points leave the physical section visible without covering small clearances.
call(f,177,362,'1');call(f,327,374,'2');call(f,366,218,'3');call(f,474,315,'4');call(f,528,355,'5');call(f,542,401,'6');call(f,559,336,'7');call(f,597,245,'8');call(f,451,595,'9');call(f,527,521,'10');
dim(f,128,128+40*7.7,742,'40.00  pole face');dim(f,128+40*7.7,128+64.38*7.7,742,'24.38');dim(f,128,128+64.38*7.7,796,'64.38  housing stack');
textat(f,54,845,'Six mounting screws and their projecting heads/threads lie outside the sectioned housing stack.',16);
textat(f,54,876,'Spring and stop shown at projected stations. Part geometry and both poses are defined in the accompanying STEP files.',16);
textat(f,54,912,'B0-M-002   •   Mechanical design study   •   All measurements refer to nominal CAD and require drawing tolerances before production.',14);
fprintf(f,'<path d="M770 120V819" stroke="#c2cbd0"/>');
textat(f,802,147,'Radial and axial stack',24);
rows={'1  Pot yoke and spring seats. Pole radii 24–34 and 49–55.';'2  608-turn AWG22 winding. Nominal pack R35.74–47.26 × 27.36.';'3  Six X-750 springs on Ø122. Applied working height 16.50.';'4  Moving armature, 10.00 thick, guided on two Ø7.996 pins.';'5  Moving alumina lining, 2.00 thick, with captive flange.';'6  17-4 PH rotor, 3.00 thick; active faces on Ø58–96.';'7  Stationary alumina lining, 2.00 thick; three drive keys per lining.';'8  Stationary reaction plate, 7.00 thick; outer housing Ø142.';'9  Keyed steel hub. Shaft fit Ø20 H7, 6 mm keyway.';'10  Axially compliant 0.40 diaphragm riveted to hub and rotor.'};
for i=1:numel(rows),textat(f,802,170+26*i,rows{i},16);end
textat(f,802,489,'Motion at the friction faces',24);textat(f,802,516,'Released state, clearances enlarged for legibility.',16);
fprintf(f,'<rect x="813" y="538" width="75" height="84" fill="%s"/><rect x="888" y="538" width="14" height="84" fill="%s"/><rect x="936" y="538" width="33" height="84" fill="%s"/><rect x="1003" y="538" width="14" height="84" fill="%s"/><rect x="1017" y="538" width="75" height="84" fill="%s"/>',a,lining,rotor,lining,yoke);
dim(f,902,936,655,'0.15');dim(f,969,1003,655,'0.15');textat(f,1109,563,'Rotor follows half',16);textat(f,1109,588,'the armature stroke.',16);
textat(f,802,706,'Applied magnetic gap 0.38 ±0.04; end-of-life upper bound 0.52.',16);textat(f,802,736,'Nominal release stroke 0.30; residual stop gap 0.08 (max 0.10).',16);textat(f,802,766,'Armature and six springs move 0.30; the rotor moves 0.15.',16);textat(f,802,796,'Total wear budget 0.10 across both interfaces.',16);
fprintf(f,'</g></svg>');fclose(f);
function box(f,z0,r0,z1,r1,c)
fprintf(f,'<rect x="%.4f" y="%.4f" width="%.4f" height="%.4f" fill="%s"/>',z0,r0,z1-z0,r1-r0,c);
end
function textat(f,x,y,s,sz)
fprintf(f,'<text x="%g" y="%g" font-size="%g">%s</text>',x,y,sz,s);
end
function call(f,x,y,s)
fprintf(f,'<circle cx="%g" cy="%g" r="10.5" fill="white" stroke="#44525a"/><text x="%g" y="%g" font-size="13" text-anchor="middle">%s</text>',x,y,x,y+4.4,s);
end
function dim(f,x0,x1,y,s)
fprintf(f,'<path d="M%g %g v14 M%g %g v14 M%g %g H%g" fill="none" stroke="#73828c" stroke-width="1"/><text x="%g" y="%g" text-anchor="middle" font-size="15">%s</text>',x0,y-7,x1,y-7,x0,y,x1,(x0+x1)/2,y-8,s);
end
