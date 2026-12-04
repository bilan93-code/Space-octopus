% Local copper around the insert conductor islands; RunMat checks exact original segments before replacement.
file='power_carrier.circuit.layout';b=char(strtrim(fileread(file)));b=b(1:end-1);more='';
for i=1:2;ph={'U','V'};x=[-17 26];c=[x(i) 25];n=['LS_' ph{i}];old=[c+[2.54 0];c+[2.54 2.4];c+[7.2 4.645]];w=[1.55 2.7];for z=1:2;b=drop(b,n,'F.Cu',w(z),old(z,:),old(z+1,:));end;more=[more track(n,'F.Cu',1.55,c+[2.54 0],c+[6.7 1.3]) track(n,'F.Cu',2.7,c+[6.7 1.3],c+[7.2 4.645])];end
for l={'F.Cu','In3.Cu'};layer=l{1};b=drop(b,'PH_W',layer,1.60,[-6.46 -9],[-6.46 -12.6]);b=drop(b,'PH_W',layer,2.35,[-6.46 -12.6],[8 -12.6]);
 more=[more track('PH_W',layer,1.60,[-6.46 -9],[-4.4 -12.6]) track('PH_W',layer,2.35,[-4.4 -12.6],[8 -12.6])];end
b=drop(b,'PH_W','In3.Cu',3.70,[8 -5.4],[27 -5.4]);more=[more track('PH_W','In3.Cu',3.70,[14.5 -5.4],[27 -5.4])];
for x=[14.6 15.7 16.8];for y=[-5.95 -4.85];more=[more sprintf(' via PH_W={at=[%.4f,%.4f],size=.75,drill=.34}\n',x,y)];end;end
f=fopen(file,'w');fprintf(f,'%s\n%s}\n',b,more);fclose(f);
q=[-34 25;-17 25;9 25;26 25;-9 -9;8 -9];f=fopen('placements.csv','w');fprintf(f,'%s\n',strtrim(char(fileread('../placements.csv'))));for j=1:6;fprintf(f,'FC%d,DRAIN_INSERT_COLLECTOR,COIN_SURFACE,%.4f,%.4f,0.0,F\n',j,q(j,:));end;fclose(f);
function t=track(n,l,w,a,b);t=sprintf(' track %s={layer=%s,width=%.4f,from=[%.4f,%.4f],to=[%.4f,%.4f]}\n',n,l,w,a,b);end
function x=drop(x,n,l,w,a,b);q=strtrim(track(n,l,w,a,b));assert(contains(x,q));x=strrep(x,q,'');end
