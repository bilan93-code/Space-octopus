% Raw sweep requested by the thermal study. Signed phase/q test-point currents
% and +/-160 motor rpm include motor back-emf and flux/L/R parameter corners.
th=(0:359)*pi/180;axes=[th;th-2*pi/3;th+2*pi/3];
L0=.39e-3/2;Lm=.8*L0;R25=.083/2;
flux=17.1*sqrt(2/3)/(1000*2*pi/60*10);
for fs=[12000 20000]
 current=[11.053 12.922 12.118 13.897];rpmStatus=[1 1 0 0];
 if fs==12000;current=[current 11.409 13.270 12.469 14.241];rpmStatus=[rpmStatus 1 1 0 0];end
 for point=1:numel(current)
  q0=current(point);pp=0;spread=0;speed=rpmStatus(point);
  for s=[-1 1];w=s*speed*160*10*2*pi/60;
   for q=q0*[-1 1]
    for v=[42 48 54]
     for L=L0*[.8 1.2]
      for r=R25*[.90*(1-.00393*45),1.10*(1+.00393*75)]
       for psi=flux*[.8 1.1]
        va=-w*L*q*cos(axes)-(r*q+w*psi)*sin(axes);d=.5+(va-(max(va)+min(va))/2)/v;
        spread=max(spread,max(max(d)-min(d)));ed=(1-d)/2;
        for leg=1:3;t=ed(leg,:);acc=max(0,t-ed)-d.*t;z=acc-sum(acc)/3;pp=max(pp,2*max(max(abs(z)))*v/(Lm*fs));end
       end
      end
     end
    end
   end
  end
  fprintf('%.0fkHz %d rpm %.3f A input pk, %.4f A phase pp upper at matched low-modulation PWM, max spread %.5f.\n',fs/1000,speed,q0,pp,spread);
 end
end
% Independent change of any pole's two edge times within an interval of one
% carrier. Max line-neutral weighting 2/3+1/3+1/3. Uses measured/calibrated
% physical pole edge, with remaining crossover ambiguity qualified separately.
extra=(4/3)*54/Lm*(2*.50e-6);
fprintf('Independent 0.50us error on each of the six physical pole edges adds at most %.4f A to one-carrier peak-to-peak phase excursion. Calibrate each effective pole time and measure crossover and actual ripple.\n',extra);
