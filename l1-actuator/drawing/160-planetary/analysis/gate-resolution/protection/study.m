% RunMat 0.7.2, SI internally. All parasitics and high-current scenarios are design screens.
r=499; trim=34; rs=0.005; c=820e-12; tau=r/2*c;
nominal=5*trim/(2*(2*r+trim))/(rs/2);
fprintf('Threshold nominal %.3f A, initial equalizer %.3f ns (%.3f nH measured shunt target)\n',nominal,tau*1e9,tau*rs*1e9);
% Independent resistor tolerance plus tempco to 100 C, individual shunt tolerance/TCR.
er=0.0005+75*10e-6; es=0.005+75*35e-6;
% Bias conservatively allows two input currents at VMON and one at threshold.
% Full 5 mV hysteresis, full input offset, and additional 1 mV for loading/dc ground shift.
electrical=0.005+0.005+3*5e-6*(r+trim)/2+0.001;
lo=1e6; hi=0;
for vs=[4.75 5.25]
 for e1=[-er er]; for e2=[-er er]; for e3=[-er er]; for e4=[-er er]
  atop=r*(1+e1); abot=r*(1+e2); btop=(r+trim)*(1+e3); bbot=r*(1+e4);
  gain=atop/(atop+abot); offset=vs*(abot/(atop+abot)-bbot/(btop+bbot)); 
  lo=min(lo,(offset-electrical)/(gain*rs*(1+es)));
  hi=max(hi,(offset+electrical)/(gain*rs*(1-es)));
 end;end;end;end
end
fprintf('Conservative settled physical pickup interval %.3f to %.3f A incl provisional extra 1mV; verify both polarities\n',lo,hi);
assert(lo>20 && hi<50);
% tdetect when compensated signal reaches max static trip plus a further 10 mV comparator overdrive.
% Added small-overdrive time + NAND + isolator + NOR + DFF + copper/fanout + driver + gate extinction.
latency_ns=[10 27 25 10 10 15 100 1200];
tchain=sum(latency_ns)*1e-9; clearlevel=hi+0.010/(rs*0.5);
fprintf('Time allocation from +10mV crossing to bridge conduction ending %.1f ns; effective trigger %.3f A\n',tchain*1e9,clearlevel);
f=fopen('fault-corners.csv','w');
fprintf(f,'bus_V,loop_R_mohm,loop_L_nH,shunt_ESL_nH,dt_ns,t_cross_ns,I_at_cross_A,t_interrupt_ns,I_at_interrupt_A,Rs_I2t_mJ,bus_energy_to_interrupt_mJ,magnetic_energy_at_interrupt_mJ\n');
w=fopen('fault-wave.csv','w');fprintf(w,'fault_L_nH,time_ns,true_current_A,detector_equivalent_A\n');
h=fopen('latency-sensitivity.csv','w');fprintf(h,'bus_V,loop_R_mohm,loop_L_nH,shunt_ESL_nH,post_OUT_extinction_ns,chain_after_overdrive_ns,I_at_extinction_A,over_730A\n');
rejects=zeros(1,5);reject=0; n=0; converge=0;
for bus=[42 54]
 for rl=[.025 .060]
  for ln=[12 24 40 200 2000 50000]
   for esl=[.5 1 5]
    L=ln*1e-9; Ls=esl*1e-9; T=L/rl; i0=13.19; infi=bus/rl; v0=i0*rs; a=infi*rs; b=(i0-infi)*(rs-Ls/T);
    for pass=1:2
     dtns=1/(2^(pass-1)); dt=dtns*1e-9;
     bound=max(1e-6,1.8*L*(clearlevel-i0)/(bus-rl*clearlevel)+10*tau); 
     t=(0:ceil(bound/dt))*dt;
     e1=exp(-t/T); e2=exp(-t/tau);
     if abs(T-tau)<1e-14
      v=a+(v0-a)*e2+b*(t/tau).*e2;
     else
      k=b*T/(T-tau); v=a+k*e1+(v0-a-k)*e2;
     end
     idx=find(v>=rs*clearlevel,1);assert(numel(idx)==1);
     tc=t(idx); ic=infi+(i0-infi)*exp(-tc/T); tk=tc+tchain;
     ik=infi+(i0-infi)*exp(-tk/T); 
     if pass==1;old_tc=tc;else;converge=max(converge,abs(tc-old_tc)*1e9);end
    end
    ti=(0:200)*tk/200; iw=infi+(i0-infi)*exp(-ti/T);
    shenergy=1e3*rs*trapz(ti,iw.^2); busenergy=1e3*bus*trapz(ti,iw);
    fprintf(f,'%.0f,%.0f,%.0f,%.3f,%.2f,%.1f,%.3f,%.1f,%.3f,%.5f,%.5f,%.5f\n',bus,rl*1000,ln,esl,dtns,tc*1e9,ic,tk*1e9,ik,shenergy,busenergy,1e3*0.5*L*ik^2);
    n=n+1;reject=reject+(ik>730);
    for z=1:5; choices=[100 220 500 950 1200];post=choices(z);lat=(sum(latency_ns(1:7))+post)*1e-9;current=infi+(i0-infi)*exp(-(tc+lat)/T);rejects(z)=rejects(z)+(current>730);
     fprintf(h,'%.0f,%.0f,%.0f,%.2f,%.0f,%.0f,%.2f,%d\n',bus,rl*1000,ln,esl,post,lat*1e9,current,current>730);end
    if bus==54 && rl==.025 && esl==1 && ln<=200
     fprintf('54V/25mohm %.0fnH: intercept %.1fns; interruption %.1fns, %.1fA, bus source %.2fmJ\n',ln,tc*1e9,tk*1e9,ik,busenergy);
     for j=1:20:numel(t); if t(j)>tk;break;end;fprintf(w,'%.0f,%.2f,%.4f,%.4f\n',ln,t(j)*1e9,infi+(i0-infi)*e1(j),v(j)/rs);end
    end
   end
  end
 end
end
fclose(f);fclose(w);fclose(h);fprintf('Corners over 730A at 297/417/697/1147/1397ns respectively: %.0f %.0f %.0f %.0f %.0f / 72.\n',rejects);assert(n==72 && converge<1.01 && reject>0);
fprintf('%d/72 cases above 730 A absolute rejection bound, cross-time grid change maximum %.2f ns (1 vs 0.50ns).\n',reject,converge);
% Normal step or diode reverse-recovery current pulse. For a finite ramp to Ipk in tr:
% y(Rs-normalized) = I(t) + slope*(Lsh/Rs-tau)*(1-exp(-t/tau)).
g=fopen('normal-edges.csv','w');fprintf(g,'current_change_A,rise_ns,shunt_ESL_nH,filtered_equivalent_peak_A,bottom_bound_trip_possible\n');
for ip=[13.19 20 30 45];for trn=[20 50 100 250];for en=[.5 1 5]
 tr=trn*1e-9;edge=ip+ip/tr*(en*1e-9/rs-tau)*(1-exp(-tr/tau));pk=max(ip,edge);
 fprintf(g,'%.2f,%.0f,%.1f,%.3f,%d\n',ip,trn,en,pk,pk>=lo);
 if ip==13.19 && trn==50;fprintf('Normal 0→13.19A transfer over 50ns at %.1fnH: positive peak %.2fA equivalent\n',en,pk);end
end;end;end;fclose(g);
% Arm truth table. Asserted physical CLR dominates any ARM rising edge, release never sets Q.
count=0;
for qprev=0:1;for hi_fault=0:1;for other_fault=0:1;for edge=0:1;for eligible=0:1
 clear_n=~(hi_fault||other_fault);q=qprev;if ~clear_n;q=0;elseif edge;q=eligible;end;kill=~q;
 assert(~(hi_fault||other_fault)||kill);assert(~(~edge&&~qprev)||kill);assert(~(~edge&&clear_n)||(q==qprev));count=count+1;
end;end;end;end;end
assert(count==32);fprintf('Arming truth table passed all %d combinations.\n',count);
fprintf('Budget: precision divider bank %.3fW at 5.25V, six comparators %.3fW at 7mA/channel; reserve 0.55W on isolated output and 0.8W at source with >=75%% conversion.\n',3*(5.25^2/(2*r)+2*5.25^2/(2*r+trim)),6*5.25*.007);
