% Reachability and sampling through actual signed deadband compensation;
% profile-qualified torque points, hot/cold motor parameters, signed rotation.
th=(0:359)*pi/180;ax=[th;th-2*pi/3;th+2*pi/3];total=0;
for rate=[12000 20000]
 p=guard_profile(rate);tf=p.T;settleMin=Inf;shortMin=Inf;spanMax=0;worst=0;
 rpmList=[-1 0 1];
 for rpm=rpmList
  iq=[12.118 13.897];if rpm~=0;iq=[11.053 12.922];end
  if rate==12000
   if rpm==0;iq=[iq 12.469 14.241];else;iq=[iq 11.409 13.270];end
  end
  for qcase=1:numel(iq)
   for sign_i=[-1 1]
    q=sign_i*iq(qcase);w=rpm*160*10*2*pi/60;ph=-q*sin(ax);
    for angleErr=[-5 5]*pi/180
     aa=ax+angleErr;
     for vb=[42 48 54]
      for R=.083/2*[.90*(1-.00393*45) 1.10*(1+.00393*75)]
       for L=.39e-3/2*[.8 1.2]
        for flux=p.flux*[.8 1.1]
         va=-w*L*q*cos(aa)-(R*q+w*flux)*sin(aa);
         % Effective blank/edge error includes a measured calibrated 3.388us
         % nominal width and independent 0.5us residual for each pole.
         for terr=[-.50 .50]
          tb=(p.deadTicks/p.us+terr)*1e-6;futurePh=-q*sin(ax+w*tf);comp=min(1,max(-1,futurePh/.50))*vb*tb/tf;
          volt=va+comp;span=(max(volt)-min(volt))/vb;
          duty=.5+(volt-(max(volt)+min(volt))/2)/vb;
          cmp=round(p.arr*duty);h=p.arr-max(cmp);
          inputSettle=(h+p.sampleOffset-2*p.jitter-p.aperture/2-p.edgeGuard)/p.us;
          minLeg=2*min(min(cmp,p.arr-cmp))/p.us;
          settleMin=min(settleMin,min(inputSettle));shortMin=min(shortMin,min(minLeg));
          spanMax=max(spanMax,max(span));worst=max(worst,max(span-p.spread));total=total+360;
         end
        end
       end
      end
     end
    end
   end
  end
 end
 fprintf('%.0fkHz admissible spread %.5f, required spread max %.5f, excess %.5f, worst sample set-up after registration/aperture/edge guards %.3fus vs %.0fus, shortest physical timer leg %.3fus (%.3fus after 3.388us blank).\n',rate/1e3,p.spread,spanMax,worst,settleMin,p.settle/p.us,shortMin,shortMin-p.deadTicks/p.us);
 assert(worst==0 && isfinite(settleMin) && spanMax>.005 && settleMin>=p.settle/p.us && shortMin>=9);
end
fprintf('%d angular/voltage/motor/bias corners passed with timer quantization.\n',total);
