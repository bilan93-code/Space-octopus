% Moving-package first-order coupled vibration screen, no imposed launch spectrum.
% CAD mm from armature.part, liner_moving.part, keeper_moving.part. Average
% diametral inertia calculated by subtracting equally distributed CAD holes.
% Dense ring approximates the impact of rocking around either in-plane axis.
rhoFe=7800e-9; rhoAlumina=3900e-9;
A=pi*(70.5^2-23.5^2-6*4.45^2-2*4.075^2-9*.8^2);
ma=rhoFe*10*A;
Iarm=pi/4*(70.5^4-23.5^4)*rhoFe*10;
Iarm=Iarm-pi*10*rhoFe*(6*4.45^2*(4.45^2/4+65^2/2)+2*4.075^2*(4.075^2/4+61^2/2)+6*.8^2*(.8^2/4+51.8^2/2)+3*.8^2*(.8^2/4+49.1^2/2));
Iarm=Iarm+ma*10^2/12;
ml=rhoAlumina*pi*((49.45^2-29^2)*.65+(48^2-29^2)*1.35);
mk=rhoFe*pi*((54^2-49.65^2)*.8+(54^2-48.22^2)*.65-6*1.1^2*1.45);
mfast=.012; m=ma+ml+mk+mfast;
% Moving rings offset from armature midplane. Holes, single-slot orientation
% and fastener precision influence principal inertias. Sweep ±15% inertia.
I=(Iarm+ml*((48^2+29^2)/4+6^2)+mk*((54^2+49^2)/4+6^2)+mfast*(51.8^2/2+6^2))*1e-6;
k=75500*1.8^4/(8*7.8^3*5.75)*1000; g0=9.80665;
Kroll=3*k*.061^2; Kz=6*k; hold_min=475.41;
fprintf('CAD volume mass ring %.4f, moving liner %.4f, keeper %.4f kg; assumed hardware %.3f => mass %.4f kg, diametral I %.6f kg m^2.\n',ma,ml,mk,mfast,m,I);
assert(m<1.30);
fprintf('Free-travel six-spring modes (excluded when stops/contact engaged).\n');
for stiffness=[.92 1 1.08]
    for mass=[.85 1 1.15]
        fprintf('k scale %.2f mass/inertia %.2f axial %.2f Hz, tilt %.2f Hz, applied lift threshold %.1f g.\n',stiffness,mass,sqrt(stiffness*Kz/(mass*m))/(2*pi),sqrt(stiffness*Kroll/(mass*I))/(2*pi),hold_min/(mass*m*g0));
    end
end
% Forced relative displacement to base acceleration when freely suspended;
% 0.02/0.05/0.10 are sensitivity, not measured damping.
f0=sqrt(Kz/m)/(2*pi);
for damping=[.02 .05 .10]
    for f=[5 25 f0 100 200 500 1000 2000]
        w=2*pi*f; wn=2*pi*f0;
        xperg=1000*g0/sqrt((wn^2-w^2)^2+(2*damping*wn*w)^2);
        fprintf('free axial %.2f Hz damping %.2f: %.4f mm/g; input for 0.065 mm excursion %.3f g.\n',f,damping,xperg,.065/xperg);
    end
end
% Pseudo-static lateral response after guide clearance is taken up, one or
% two pins share load. No impact or bore compliance is included.
E=195e9; pinI=pi*(.007996^4-.001^4)/64; L=.0215; Kpin=3*E*pinI/L^3;
for pins=[1 2]
    fprintf('%d engaged guides, assumed clamp: lateral tangent mode %.1f Hz.\n',pins,sqrt(pins*Kpin/m)/(2*pi));
    for accel=[1 5 10 20]
        F=m*accel*g0/pins; sigma=F*L*.007996/(2*pinI);
        fprintf('lateral %.0f g => %.1f N/pin %.2f MPa bending and %.4f mm elastic beyond %.4f mm nominal radial clearance\n',accel,F,sigma/1e6,F/Kpin*1000,(8.15-7.996)/2);
    end
end
% Differential spring force excites rocking. Without guides/stops, Delta F
% on one spring produces a moment at 61 mm. This indicates if free-spring
% centering alone meets the ±0.010 mm combined witness uncertainty.
for dF=[1 5 10]
    theta=dF*.061/Kroll;
    fprintf('single-spring imbalance %.0f N: free tilt %.3f mrad, ±%.3f mm inferred witness error at R63 mm; high/low pair doubles both.\n',dF,theta*1000,.063*theta*1000);
end
