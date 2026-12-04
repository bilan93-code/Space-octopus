% Nominal C110 and pocket drawing for vendor engineering review, XY in mm.
f=fopen('insert-detail.svg','w');fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="1180" height="806"><rect width="1180" height="806" fill="#fff"/><g font-family="sans-serif" fill="#1b3543">');
str(f,30,42,27,'Ø138 mm power carrier with stepped C110 copper inserts','bold');str(f,30,70,16,'Issue 2C  |  Ground prototype  |  Nominal XY in millimetres  |  Z from back copper face  |  Fabricator engineering review','normal');
q=[-34 25;-17 25;9 25;26 25;-9 -9;8 -9];sh=[-34 47;9 47;-9 -24];qs=[-.975 -1.3;.975 -1.3;.975 1.3;.8 1.3;.8 2.8;3.5 2.8;3.5 4;4 4;4 12;-4 12;-4 4;-3.5 4;-3.5 2.8;-.8 2.8;-.8 1.3;-.975 1.3];hs=[-1.7 .71;1.7 .71;1.7 2.81;1.235 2.81;1.235 4.655;.035 4.655;.035 2.81;-1.7 2.81];us=[.035 1.315;1.235 1.315;1.235 4.655;.035 4.655];
circle(f,285,353,234.6,'#f2f5f2','#56756e');str(f,38,106,17,'Rear carrier coordinates viewed from the component face','bold');
for k=0:5;po=63*[cosd(60*k) sind(60*k)];circle(f,285+3.4*po(1),353-3.4*po(2),5.44,'white','#56756e');end
for k=1:6;poly(f,[285 353],3.4,q(k,:)+qs,'#ca8652','#8f5030');str(f,287+3.4*q(k,1),369-3.4*q(k,2),11,sprintf('Q%d',k),'bold');end
ph={'U','V','W'};for k=1:3;sg=1;if k==3;sg=-1;end;for j=[-1 1];poly(f,[285 353],3.4,sh(k,:)+j*sg*hs,'#4b928d','#2b676a');end;str(f,294+3.4*sh(k,1),349-3.4*sh(k,2),12,['RH' ph{k}],'bold');end
str(f,35,625,16,'Coordinate datums','bold');str(f,35,649,14,'Q1/2/3/4/5/6 drain centres   (−34,25), (−17,25), (9,25), (26,25), (−9,−9), (8,−9).','normal');
str(f,35,673,14,'RHU, RHV, RHW centres   (−34,47), (9,47), (−9,−24). W rotates both inserts 180°.','normal');
str(f,35,697,14,'Six Ø3.20 mounting bores on Ø126 circle. Top is +Y. A small radial cut relief is a vendor detail.','normal');
str(f,560,114,19,'Q drain collector  •  six pieces','bold');poly(f,[647 311],13.3,qs,'#e2b18e','#794829');circle(f,647,311,13.3*.70,'#fff','#794829');str(f,729,150,14,'Upper collector   z 0.60…1.80','bold');str(f,729,175,14,'TO-220 bore Ø1.40 at local (0,0). Land 1.95 × 2.60.','normal');str(f,729,199,14,'Neck 1.60 wide, y 1.30…2.80. Flare 7.00 wide to y 4.00.','normal');str(f,729,223,14,'Collector width 8.00 at y 4.00…12.00.','normal');str(f,729,256,14,'Midsection   z 0.30…0.60','bold');str(f,729,279,14,'5.00 × 5.00 mm centred at local (0,8).','normal');str(f,729,309,14,'Back face   z 0.00…0.30','bold');str(f,729,332,14,'8.00 × 8.00 mm centred at local (0,8).','normal');
str(f,560,390,19,'Shunt force electrodes  •  six pieces in three isolated pairs','bold');for j=[1 -1];poly(f,[650 491],16,j*hs,'#b3d3ca','#38716b');poly(f,[650 491],16,j*us,'#4b928d','#38716b');end
str(f,729,431,14,'Shunt centre is local (0,0) for U and V.','normal');str(f,729,457,14,'Upper stud   z 0.60…1.80','bold');str(f,729,480,14,'1.20 × 3.34 at (+0.635,+2.985) for positive force.','normal');str(f,729,503,14,'Negative force uses (−0.635,−2.985).','normal');str(f,729,535,14,'Back head   z 0.00…0.60','bold');str(f,729,558,14,'Union of its stud outline with 3.40 × 2.10 at (0,±1.76).','normal');
str(f,561,601,14,'Force lands on F.Cu are 2.03 × 3.64. Shunt sense lands retain their original footprint.','normal');
str(f,35,742,15,'Bond, lamination, embedded-hole and panel registration tolerances are not specified on this nominal drawing.','bold');
str(f,35,768,14,'Use the native STEP and per-piece coordinates for controlled supplier DFM. Verify flatness, isolation, contact resistance and thermal performance on coupons.','normal');
fprintf(f,'</g></svg>');fclose(f);
function str(f,x,y,pt,txt,weight);fprintf(f,'<text x="%.2f" y="%.2f" font-weight="%s" font-size="%g">%s</text>',x,y,weight,pt,txt);end
function circle(f,x,y,r,c,line);fprintf(f,'<circle cx="%.3f" cy="%.3f" r="%.3f" fill="%s" stroke="%s"/>',x,y,r,c,line);end
function poly(f,off,sc,p,col,stroke);fprintf(f,'<polygon points="');for i=1:size(p,1);fprintf(f,'%.2f,%.2f ',off(1)+p(i,1)*sc,off(2)-p(i,2)*sc);end;fprintf(f,'" fill="%s" stroke="%s"/>',col,stroke);end
