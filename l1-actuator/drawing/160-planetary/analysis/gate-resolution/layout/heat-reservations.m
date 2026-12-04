q=[-34 25;-17 25;9 25;26 25;-9 -9;8 -9];sh=[-34 47;9 47;-9 -24];
% Heat lands lie on the distinct cold face of a new carrier. Tile SMDs occupy the other structure.
f=fopen('carrier-heat-reservations.csv','w');fprintf(f,'region,centre_x_mm,centre_y_mm,available_x_mm,available_y_mm,area_mm2,provisional_max_K_per_W\n');
T=zeros(9,4);for j=1:6;c=q(j,:)+[0 8];T(j,:)=[c-[4 4] c+[4 4]];fprintf(f,'Q%d-drain-only,%.3f,%.3f,8,8,64,6.5\n',j,c);end
for j=1:3;c=sh(j,:);T(6+j,:)=[c-[4.75 3] c+[4.75 3]];fprintf(f,'RS-HS-%d split insulated,%.3f,%.3f,9.5,6,57,8\n',j,c);end;fclose(f);
ms=inf;rim=inf;lead=inf;for i=1:9;a=T(i,:);rim=min(rim,69-hypot(max(abs(a([1 3]))),max(abs(a([2 4])))));for j=i+1:9;b=T(j,:);dx=max([0 b(1)-a(3) a(1)-b(3)]);dy=max([0 b(2)-a(4) a(2)-b(4)]);ms=min(ms,hypot(dx,dy));end
 for j=1:6;for sx=[-2.54 0 2.54];p=q(j,:)+[sx 0];dx=max([0 a(1)-p(1) p(1)-a(3)]);dy=max([0 a(2)-p(2) p(2)-a(4)]);lead=min(lead,hypot(dx,dy));end;end;end
assert(ms>0&&rim>0&&lead>=4);f=fopen('cold-face-fit.txt','w');fprintf(f,'9 cold-face candidate rectangles are mutually separated by at least %.3f mm. Minimum radial margin inside diameter 138 mm is %.3f mm. Minimum distance from rectangle edge to any of the 18 MOSFET lead axes is %.3f mm.\n',ms,rim,lead);fclose(f);
