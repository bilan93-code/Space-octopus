% Custom 608-turn brake. Exact exponentials in each fixed-R, fixed-L state.
% The effective L and additional stroke linkage need measurement on the built unit.
clear
rwind=[6.782 11.691]; supply=[22.8 25.2]; rlead=[0 .15 .30]; shunt=.030;
Lopen=[.60 .810 1.053]; stroke=[0 .25 .50]; vdrop=.30; marker=1.52;
% Bound the extra time for an additional specified positive stroke linkage at
% constant marker current under continuous available excitation. This replaces
% a moving-armature solution and is a sensitivity only. Requires unbroken drive.
tmin=Inf; tmax=0; fits=0; cases=0;
for rw=rwind
 for vb=supply
  for cable=rlead
   R=rw+cable+shunt; V=vb-vdrop; Iinf=V/R;
   for L=Lopen
    for dx=stroke
     tr=-L/R*log(1-marker/Iinf); tx=dx/(V-R*marker);
     t=tr+tx; cases=cases+1; tmin=min(tmin,t); tmax=max(tmax,t);
     % Worst 10ms scan phase, then second consecutive sample. Physical travel and
     % electrical classifications are assumed already valid together at t.
     fits=fits+double(t+.020<.250);
    end
   end
  end
 end
end
fprintf('PICKUP | %d electrical/stroke sensitivities, %.1f..%.1f ms to 1.52 A plus modeled extra linkage; %d leave 20 ms scan allowance before 250 ms.\n',cases,1000*tmin,1000*tmax,fits);
R=rwind(2)+rlead(3)+shunt; V=supply(1)-vdrop;
tr=-max(Lopen)/R*log(1-R*marker/V); left=V-R*marker;
fprintf('Hot, low bus, long cable, high Lopen: %.1f ms fixed-gap to marker, %.3f V left there; additional linkage budget in 230ms = %.3f V*s.\n',1000*tr,left,left*(.230-tr));
% Chopped current: on is source through Q1, off is Schottky plus Q2 at fixed gap.
th_lo=[.5766 1.5720]; th_hi=[.6228 1.6182];
for m=1:2
 fmin=Inf; fmax=0; min_duty=1; max_duty=0;
 for rw=rwind
  for vb=supply
   for cable=rlead
    for L=[.30 .810 7.019 9.125]
     for vf=[.35 1.2]
      Ron=rw+cable+shunt; Roff=Ron+.05; V=vb-vdrop; a=vf/Roff;
      ton=L/Ron*log((V-Ron*th_lo(m))/(V-Ron*th_hi(m)));
      toff=L/Roff*log((th_hi(m)+a)/(th_lo(m)+a));
      f=1/(ton+toff); d=ton*f; fmin=min(fmin,f); fmax=max(fmax,f);
      min_duty=min(min_duty,d); max_duty=max(max_duty,d);
     end
    end
   end
  end
 end
 fprintf('Regulated mode %d: ideal hysteretic frequency %.2f..%.2f Hz, duty %.3f..%.3f with nominal trip levels.\n',m,fmin,fmax,min_duty,max_duty);
end
% Upper relative tail includes zero diode drop and zero bypass on-resistance.
% Start at nominal pull peak, stop at upper hold edge. Add 100ms hold proof.
I0=1.6182; Ih=.6228; R=rwind(1)+shunt; L=9.125; fast=34*.95;
for vf=[0 .35 1.20]
 ts=L/R*log((R*I0+vf)/(R*Ih+vf));
 tf=L/(R+fast)*log(((R+fast)*I0+vf)/((R+fast)*Ih+vf));
 fprintf('PULL TO HOLD | Vf %.2f V: slow %.3f s; assured-on dump %.3f s; slow + 100 ms qualification %.3f s.\n',vf,ts,tf,ts+.100);
end
% Upper end of population current bounds from thresholds.m rounded outward.
% A physical classified hold band could end at a different current. 
twide=L/R*log(1.762/.565); fprintf('Independent population-edge screen: from 1.762 to 0.565 A = %.3f s slow tail plus 100 ms and scan phase.\n',twide);
% Could a REQUEST low pulse plus fast restart preserve a 0.57 A hold floor?
% 0.68 A is an illustrative current at which to restore REQUEST already in HOLD.
% If Q2 is slow, Q1 may still re-energize once current falls below comparator trough;
% budget below deliberately ignores that recovery and assumes continuing fast decay.
for lx=[.30 .810 7.019 9.125]
 Rfast=rwind(2)+rlead(3)+shunt+34*1.05; vf=1.2;
 gap=lx/Rfast*log((Rfast*.68+vf)/(Rfast*.57+vf));
 fprintf('Fast pulse L %.3f H: from 0.680 to 0.570 A in %.2f ms (1.2 V diode, max R).\n',lx,1000*gap);
end
% Turnoff with bypass removed. Constant L. The actual loop includes both sides
% of the winding cable; the external dump pair may add resistance/inductance.
I0=2; limitQ1=150; limitQ2=100; rslow=rwind(1)+shunt;
for rd=[0 34*.95 34*1.05 68*1.05]
 t5=L/(rslow+rd)*log(20); % slower than a positive diode model
 q2=I0*rd; q1=supply(2)+q2+1.2; E=.5*L*I0^2;
 edump=E*rd/(rslow+rd); % sum for bank with zero forward drop
 fprintf('DUMP | %.1f ohm: 5%% current %.3fs, bank energy <=%.2f J, Vds Q1/Q2 %.1f/%.1f V before ringing.\n',rd,t5,edump,q1,q2);
end
base1=supply(2)+2*34*1.05+1.2; base2=2*34*1.05;
for stray_uH=[.1 .5 2]
 for off_us=[.1 1 5]
  spike=stray_uH*2/off_us;
  fprintf('Harness %.1f uH transfer %.1f us: L*dI/dt %.1f V. Raw rating headroom if applied wholly to one device: Q1 %.1f, Q2 %.1f V.\n',stray_uH,off_us,spike,limitQ1-base1-spike,limitQ2-base2-spike);
 end
end
% Strong bench source: ideal step into a resistor and cable/winding short inductance.
% An upstream fuse or supply current readback does not establish this transient.
% Start just at 1.90 A threshold; serial R is example 0.10 ohm (incl shunt).
V=25.2; R=.10; Ith=1.90;
for Lu=[2 20 200 300000]
 for delay_us=[2 10 25]
  tau=Lu*1e-6/R; x=delay_us*1e-6/tau;
  ip=Ith+(V/R-Ith)*(1-exp(-x));
  fprintf('Short/coil L %.0f uH, lag %.0f us: %.3f A at turnoff for 0.10 ohm stiff-source sensitivity.\n',Lu,delay_us,ip);
 end
end
assert(tmin>0 && tmax>.230 && fits>0 && fits<cases && base1<limitQ1 && base2<limitQ2);
assert(twide+.10>1.0 && 2*68*1.05>limitQ2 && supply(2)+2*68*1.05+1.2>limitQ1);
% Heating during the slow PULL→HOLD current tail. With constant L and no positive
% stroke work, the entire magnetic energy decrement upper-bounds winding heat
% for Q1 disabled until the hold threshold; all other dissipation is passive.
% Overlaps base hold loss intentionally. Both pulls and tails allowed twice/min.
for guarded=[1 0]
 if guarded==1
    ptop=1.68; htop=.630; hend=.570;
 else
    ptop=1.762; htop=.699; hend=.565;
 end
 tail_j=.5*L*(ptop^2-hend^2); pulse_j=.25*rwind(2)*ptop^2;
 phold=rwind(2)*htop^2; pavg=phold+(tail_j+pulse_j)/30; T=45+7.5*pavg;
 fprintf('HEAT | Guarded=%d, peak pull/hold %.3f/%.3f A, pull/tail budget %.2f/%.2f J, 2/min hot average %.3f W. At measured <=7.5 K/W, model T %.2f C (earliest thermostat 85 C).\n',guarded,ptop,htop,pulse_j,tail_j,pavg,T);
 if guarded==1
    pone=phold+(tail_j+pulse_j)/60;
    fprintf('One guarded pull/min gives %.3f W conservative average and %.2f C mean under the same assumptions.\n',pone,45+7.5*pone);
 end
end
for from=[1.68 1.762]
 fprintf('Exit pull band, %.3f to 1.520 A | %.1f ms at 9.125 H / 6.812 ohm and Vf=0.\n',from,1000*L/(rwind(1)+shunt)*log(from/1.52));
end
