% Actual round-board transverse Kirchhoff plate, static/forced/random vibration.
clear
r=.069; thick=.0018; E=20e9; nu=.16; D=E*thick^3/(12*(1-nu^2)); g=9.80665;
% Six copper layers total 0.28 mm. Unfilled copper artwork area is treated as resin/FR4.
arealmass=(thick-.00028*.55)*1850 + .00028*.55*8960; p=14;
theta=(0:5)'*pi/3; seats=.063*[cos(theta),sin(theta)]; rail=.001*[-24 27.5;-12 27.5;12 27.5;24 27.5;-6 6.5;6 6.5];
[xx,yy,ww]=disk_quad(r,0,0,16,30); [b0,xx0,yy0,xy0]=plate_basis(xx,yy,p,r);
% Exact continuous-edge clamped disk reference w(0)=qR^4/64D.
trial=(1-(xx.^2+yy.^2)/r^2).^2; coef=b0\trial; ax=xx0*coef; ay=yy0*coef; axy=xy0*coef;
kb=D*sum(ww.*(ax.^2+ay.^2+2*nu*ax.*ay+2*(1-nu)*axy.^2)); wref=sum(ww.*trial)/kb; exact=r^4/(64*D);
fprintf('Solid clamped disk validation for q=1 Pa: Ritz %.10g m, exact %.10g m, relative error %.3g.\n',wref,exact,abs(wref/exact-1)); assert(abs(wref/exact-1)<1e-6);
for j=1:12
 if j<=6;xy=seats(j,:);rh=.0016;else;xy=rail(j-6,:);rh=.0027;end
 [x,y,w]=disk_quad(rh,xy(1),xy(2),7,28); xx=[xx;x];yy=[yy;y];ww=[ww;-w];
end
[B,XX,YY,XY]=plate_basis(xx,yy,p,r); K=D*(XX'*(ww.*XX)+YY'*(ww.*YY)+nu*(XX'*(ww.*YY)+YY'*(ww.*XX))+2*(1-nu)*XY'*(ww.*XY));
Mb=arealmass*(B'*(ww.*B)); Lb=arealmass*(B'*ww); [pos,m,can,lug,refs]=component_masses();[Bp,~,~,~,Dx,Dy]=plate_basis(pos(:,1),pos(:,2),p,r);
% Seat mean around a 2.7 mm radius inside each actual annular post contact. Rotation free.
C=zeros(6,size(B,2)); seat_angle=(0:23)'*2*pi/24;
for j=1:6
 val=plate_basis(seats(j,1)+.0027*cos(seat_angle),seats(j,2)+.0027*sin(seat_angle),p,r); C(j,:)=mean(val,1);
end
% Two optional opposed dielectric sleeves sit coaxially around existing thermal holes 5 and 6.
Cs=zeros(6,size(B,2));
for j=1:6
 val=plate_basis(rail(j,1)+.00285*cos(seat_angle),rail(j,2)+.00285*sin(seat_angle),p,r); Cs(j,:)=mean(val,1);
end
% Distributed disk validation; independent sampled interior observations for the board.
[X,Y]=meshgrid(-.065:.005:.065); x=X(:);y=Y(:);valid=x.^2+y.^2<(.068)^2;
for j=1:6;valid=valid & hypot(x-seats(j,1),y-seats(j,2))>.007 & hypot(x-rail(j,1),y-rail(j,2))>.004;end
for j=find(can|lug)'; valid=valid & hypot(x-pos(j,1),y-pos(j,2))>.006;end
x=x(valid);y=y(valid);[Bo,Xo,Yo,Xyo]=plate_basis(x,y,p,r);
strain=thick/2*[Xo;Yo;0.5*(Xo+Yo)+Xyo;0.5*(Xo+Yo)-Xyo];
fprintf('PCB bare %.2f g at %.3f kg/m2; estimated packages %.2f g, incl cans %.1f, terminals %.1f, n=%d. Cu coverage=55%%.\n',1000*arealmass*sum(ww),arealmass,1000*sum(m),1000*sum(m(can)),1000*sum(m(lug)),length(m));
for j=find(can|lug)';fprintf('  %s at (%5.1f,%5.1f) mm: %.1f g.\n',refs{j},pos(j,1)*1000,pos(j,2)*1000,m(j)*1000);end
for ci=1:13
 plate_case(ci,m,can,lug,E,K,Mb,Lb,Bp,Dx,Dy,C,Cs,arealmass,ww,Bo,strain,x,y,g);
end
