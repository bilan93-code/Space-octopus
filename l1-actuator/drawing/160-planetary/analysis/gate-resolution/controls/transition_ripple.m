% Condition for externally qualified transfer from hold through 0.25 rpm.
% Use the maximum static vector at every speed in both directions.
th=(0:359)*pi/180;ax=[th;th-2*pi/3;th+2*pi/3];
L0=.39e-3/2;Lm=.8*L0;fl=17.1*sqrt(2/3)/(1000*2*pi/60*10);
span=0;pp=0;count=0;
for rpm=[-.25 -.125 0 .125 .25];w=rpm*160*10*2*pi/60;
 for q=[-14.241 -12.469 12.469 14.241]
  for vb=[42 48 54];for L=L0*[.8 1.2];for R=.083/2*[.9*(1-.00393*45) 1.1*(1+.00393*75)];for psi=fl*[.8 1.1]
   v=-w*L*q*cos(ax)-(R*q+w*psi)*sin(ax);d=.5+(v-(max(v)+min(v))/2)/vb;edge=(1-d)/2;
   for leg=1:3;t=edge(leg,:);acc=max(0,t-edge)-d.*t;di=acc-sum(acc)/3;pp=max(pp,2*max(max(abs(di)))*vb/(Lm*12000));end
   span=max(span,max(max(d)-min(d)));count=count+360;
  end;end;end;end
 end
end
err=(4/3)*54/Lm*2*.50e-6;fprintf('%d signed take-up speed, current, rotor, motor, and bus cases: matched %.4f App + calibrated physical edge residual %.4f = %.4f App, vs 1.3500 App allocation; max ideal voltage spread %.5f.\n',count,pp,err,pp+err,span);
fprintf('Adverse true carrier-averaged vector 14.24052 A plus half the full 1.3500 App allocation yields %.5f A vs 15.0 A switch-event ceiling.\n',14.24052+.675);
excursion=pp/2+err;fprintf('One-sided allowance using half the matched centered ripple and the FULL independent edge-error swing, with unproved centering of the latter: %.5f A vs 0.675 A. Peak including adverse vector %.5f A.\n',excursion,14.24052+excursion);
assert(pp+err<1.35 && excursion<.675 && 14.24052+.675<15);
