% DC thresholds of populated R6,7,8,17,18,19, U1, U2/3 and RS1..3.
% Assumptions: measured 3V3 rail within 3%, comparator aggregate offset
% budget 5.5mV; individual shunt tolerance 1% plus 1% thermal allowance.
ihi=0; ilo=100; ovhi=0; ovlo=100;
for a=[0.999 1.001]
 for b=[0.999 1.001]
  for c=[0.999 1.001]
   ra=3010*a; rb=16200*b; rc=3010*c;
   for v=3.3*[0.97 1.03]
    vlow=v*rc/(ra+rb+rc); vhigh=v*(rb+rc)/(ra+rb+rc);
    for boundary=[v/2-vlow, vhigh-v/2]
     for g=[4.85 5.15]
      for r=0.010*[0.98 1.02]
       for off=[-1 1]
        itrip=((boundary+off*0.0055)/g+off*0.003)/r;
        ihi=max(ihi,itrip); ilo=min(ilo,itrip);
       end
      end
     end
    end
    for tol=[-0.01 0.01]
     ratio=1+(2*100e3*(1+tol))/(10e3*(1-tol));
     for vos=[-0.0055 0.0055]
      ov=ratio*(vhigh+vos); ovhi=max(ovhi,ov); ovlo=min(ovlo,ov);
     end
    end
   end
  end
 end
end
tau=1e-9/(1/200e3+1/10e3);
vnom=3.3*(16200+3010)/(16200+2*3010)*21;
dt=-tau*log((65-vnom)/(65-54));
fprintf('Static comparator screening (fully settled valid shunt window): %.2f to %.2f A abs. Includes allocated offsets.\n',ilo,ihi);
fprintf('Settled DC-link hardware trip: %.2f V nominal, %.2f to %.2f V corner screen.\n',vnom,ovlo,ovhi);
fprintf('ADC_BUS RC nominal %.3f us. Step 54 to 65 V, ideal delay through RC to nominal threshold: %.3f us before comparator propagation.\n',1e6*tau,1e6*dt);
assert(ilo>20 && ovlo>54);
