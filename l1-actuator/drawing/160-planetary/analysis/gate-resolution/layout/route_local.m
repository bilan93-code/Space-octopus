b=char(strtrim(fileread('placed.layout')));f=fopen('manual-local.layout','w');fprintf(f,'%s\n',b(1:end-1));
% Direct quiet-gate clamp from IC pad 7 to MOSFET G (J3.1).
t(f,'GATE','F.Cu',.60,[1.435 4.5;1.62 3.90;1.62 1.77;.72 1.04;0 0]);
% IC-side clamp-release capacitor C8 at U1.7/8, distinct from C7 at MOS G/S.
t(f,'GATE','F.Cu',.40,[1.435 4.5;1.32 2.70]);t(f,'GND_VEE','F.Cu',.40,[2.705 4.50;2.82 2.70]);
% Active gate path. RON in series, cathode side of optional diode to ROFF.
t(f,'OUT','F.Cu',.50,[.165 4.5;.165 3.55;-.45 3.15;-.45 2.375]);
t(f,'GATE','F.Cu',.62,[-3.25 2.375;-3.25 1.75;-.80 .70;0 0]);
t(f,'OUT','F.Cu',.40,[-.45 2.375;-1.65 2.98]);v(f,'OUT',-1.65,2.98);v(f,'OUT',-3.525,4.80);
t(f,'OUT','In1.Cu',.5,[-1.65 2.98;-3.525 4.8]);
t(f,'GATE','F.Cu',.60,[0 0;-.90 -1.10;-3.00 -2.05;-4.35 -3.615]);
% Compact split return at source: cap pad C4.1 to device S; C4.2 to pin 8.
t(f,'GND_VEE','F.Cu',.55,[2.705 4.5;2.95 3.83;3.25 3.50]);v(f,'GND_VEE',3.25,3.50);
t(f,'GND_VEE','B.Cu',.7,[3.25 3.50;3.8 3.425;5.08 3.425]);
t(f,'KSOURCE','B.Cu',.85,[5.08 1.775;5.08 0]);
% Direct small-scale bypass on the back of U1 charge-supply pins. Both gate rails stay entirely secondary-side.
t(f,'VPOS','F.Cu',.5,[-1.105 4.5;-1.60 4.50]);v(f,'VPOS',-1.6,4.50);
t(f,'VPOS','B.Cu',.60,[-1.6 4.50;-.025 4.4]);t(f,'VPOS','B.Cu',.60,[-.025 4.4;-.025 2.4]);
t(f,'GND_VEE','B.Cu',.60,[3.25 3.50;2.53 3.65;1.625 4.4]);t(f,'GND_VEE','B.Cu',.60,[1.625 4.4;1.625 2.4]);
% Direct rail caps to J3 as installed. D2 polarity: cathode G, anode VEE2.
t(f,'GATE','B.Cu',.65,[0 0;0 -1.65;.635 -2.32;.635 -3.30]);
t(f,'KSOURCE','F.Cu',1.0,[5.08 0;6.4 -1.20;6.4 -3.20]);
t(f,'GATE','F.Cu',.5,[0 0;.45 -.80;.75 -1.35;1.14 -2.52]);
t(f,'KSOURCE','F.Cu',.5,[5.08 0;4.63 -.80;4.33 -1.35;3.94 -2.52]);
% Source and gate share no motor-current copper on this tile. The carrier alone bears drain/source commutation.
fprintf(f,'}\n');fclose(f);
function t(f,n,l,w,p)
 for i=1:size(p,1)-1;fprintf(f,' track %s = {layer=%s,width=%.4f,from=[%.4f,%.4f],to=[%.4f,%.4f]}\n',n,l,w,p(i,:),p(i+1,:));end
end
function v(f,n,x,y);fprintf(f,' via %s = {at=[%.4f,%.4f],size=.70,drill=.30}\n',n,x,y);end
