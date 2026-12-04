% Carrier-synchronous PI on the averaged, zero-speed axis, exact sampled RL
% plant, delayed zero-order-held voltage and 200 A/s slew. Verify that every
% voltage command lies within its actual clipping limit, so the exact linear
% closed-loop filter is applicable for this restrained locked trajectory.
r0=.083/2; l0=.39e-3/2; kp=2*pi*500*l0; ki=2*pi*500*r0*(1+.00393*(65-25));
rc=[r0*.90*(1+.00393*(-45)),r0*1.10*(1+.00393*75)];
lc=l0*[.8 1.2]; N=160; kt=.252*.9; icmd=sqrt(2)*220./(N*kt*[.75 .65]);
% Include both sides of the 42..54V range even where voltage saturation is inactive.
fprintf('freq_kHz delay_carriers modeled_corner_count crossover_Hz_range phase_margin_min_deg peak_A overshoot_A settled_error_A total_peak_A_incl_generic_half_ripple\n');
for fs=[10e3 12e3 20e3]
 ts=1/fs; f=10.^(linspace(log10(80),log10(.48*fs),3500)); z=exp(2*pi*1i*f/fs);
 for delay=[1 2]
  minpm=Inf; minbw=Inf; maxbw=0;
  count=0; r=zeros(1,16);l=r;bus=r;cmd=r;
  for ri=rc
   for li=lc
    a=exp(-ri*ts/li);b=(1-a)/ri;
    % C(z) uses state from the previous interrupt; the command then waits
    % a further full carrier (or two for lag sensitivity) before reaching PWM.
    H=(kp+ki*ts./(z-1)).*b./((z-a).*z.^delay);
    [best,j]=min(abs(log(abs(H)))); phase=angle(H(j))*180/pi;
    minpm=min(minpm,180+phase); minbw=min(minbw,f(j));maxbw=max(maxbw,f(j));
    for v=[42 54]
     for c=icmd;count=count+1;r(count)=ri;l(count)=li;bus(count)=v;cmd(count)=c;end
    end
   end
  end
  peak=0;err=0;over=0;vpeak=0; t=(0:round(.40*fs)-1)*ts;
  for j=1:count
    a=exp(-r(j)*ts/l(j)); b=(1-a)/r(j);
    num=[zeros(1,delay+1),b*kp,b*(ki*ts-kp)];
    den=[1,-1-a,a,zeros(1,numel(num)-3)]+num;
    unum=conv([kp,ki*ts-kp],[1,-a]);
    ref=min(cmd(j),max(0,(t-.002+ts)*200));
    rev=(t>=.16); ref(rev)=max(-cmd(j),cmd(j)-200*(t(rev)-.16+ts));
    ii=filter(num,den,ref); u=filter(unum,den,ref);
    vpeak=max(vpeak,max(abs(u)));
    assert(max(abs(u))<.54*bus(j)/sqrt(3));
    peak=max(peak,max(abs(ii)));over=max(over,max(abs(ii)-cmd(j)));
    plateau=((t>.12)&(t<.155))|(t>.35);
    err=max(err,max(abs(ii(plateau)-ref(plateau))));
  end
  half=54/(6*min(lc)*fs);
  fprintf('%.0f %d %d %.1f..%.1f %.2f %.5f %.5f %.5f %.4f, max required voltage %.3f V\n',fs/1000,delay,count,minbw,maxbw,minpm,peak,over,err,peak+half,vpeak);
  assert(minpm>30 && err<.012 && peak+half<20);
 end
end
