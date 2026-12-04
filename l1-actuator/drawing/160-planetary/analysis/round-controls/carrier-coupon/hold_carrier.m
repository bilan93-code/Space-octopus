% Center-aligned, balanced star PMSM at true zero mechanical speed, Ld=Lq.
% Keep the board reference and 20 kHz firmware unchanged.
theta=(0:359)*pi/180; ax=[theta;theta-2*pi/3;theta+2*pi/3];
N=160; Kt=.252*.90; target=220; Vhi=54; Lnom=.39e-3/2;
Rs=[.083*.9/2*(1+.00393*(-45)),.083*1.1/2*(1+.00393*75)];
Ls=[Lnom*.8,Lnom*1.2]; busCases=[42 48 54];
fprintf('freq_kHz eta iq_A phase_peak_A phase_pp_A iq_pp_A tq_pp_Nm iq_ripple_rms_bound_A copper_ripple_upper_W fixedADC_us minActive_us rated12Arms_upper_A adverse_transient_upper_A board_rms_ceiling_A\n');
for fs=[10e3 12e3 20e3]
 T=1/fs; genericHalf=54/(6*min(Ls)*fs);
 for eta=[.75 .65]
  iq=sqrt(2)*target/(N*eta*Kt); base=-iq*sin(ax);
  peak=0; pp=0; ppQ=0; boundQ=0; sumVar=0; minAdv=Inf; minActive=Inf;
  for vb=busCases
   for r=Rs
    for l=Ls
     voltage=r*base; d=.5+(voltage-.5*(max(voltage)+min(voltage)))/vb;
     e=(1-d)/2; E=sort(e,1); z=zeros(1,numel(theta)); o=ones(1,numel(theta));
     tedges=[z;E;1-E(3,:);1-E(2,:);1-E(1,:);o];
     aCycle=exp(-r*T/l); initial=zeros(3,numel(theta));
     for pass=1:2
      cur=initial; q=-2/3*sum(sin(ax).*cur); hi=cur; lo=cur; qhi=q; qlo=q; qsq=q*0; phaseSq=0*q;
      for j=1:7
       dt=T*(tedges(j+1,:)-tedges(j,:)); mid=(tedges(j+1,:)+tedges(j,:))/2;
       on=(e<mid)&(mid<(1-e)); vseg=vb*(on-sum(on)/3)-voltage;
       k=exp(-r*dt/l); dest=k.*cur+(1-k).*vseg/r;
       q2=-2/3*sum(sin(ax).*dest);
       % Within each dwell each deviation follows one monotone scalar exponential.
       % The squared endpoint maximum integrated over the dwell bounds the RMS.
       qsq=qsq+dt.*max(q.^2,q2.^2)/T;
       phaseSq=phaseSq+dt.*sum(max(cur.^2,dest.^2))/T;
       hi=max(hi,dest); lo=min(lo,dest); qhi=max(qhi,q2); qlo=min(qlo,q2); cur=dest; q=q2;
      end
      if pass==1; initial=cur/(1-aCycle); end
     end
     assert(max(max(abs(cur-initial)))<1e-8);
     peak=max(peak,max(max(max(abs(base+hi),abs(base+lo)))));
     pp=max(pp,max(max(hi-lo))); ppQ=max(ppQ,max(qhi-qlo)); boundQ=max(boundQ,sqrt(max(qsq))); sumVar=max(sumVar,r*max(phaseSq));
     minAdv=min(minAdv,min(T*(1-(max(d)-min(d)))/4-.75e-6));
     % Active-vector dwell longest/smaller can be zero at sector edge; size
     % the whole active half-carrier interval rather than any dead state.
     minActive=min(minActive,min(T*(max(d)-min(d))/2));
    end
   end
  end
  fprintf('%.0f %.2f %.5f %.5f %.5f %.5f %.4f %.5f %.5f %.3f %.3f %.3f %.3f %.3f\n',fs/1000,eta,iq,peak,pp,ppQ,ppQ*Kt*N*eta/sqrt(2),boundQ,sumVar,minAdv*1e6,minActive*1e6,12*sqrt(2)+genericHalf,iq+genericHalf,(20-genericHalf)/sqrt(2));
  assert(peak<14 && ppQ<1 && minAdv>5e-6 && iq+genericHalf<20);
 end
 fprintf('%.0fkHz: 54%% cap all-low edge-to-aperture %.3fus; 90%% %.3fus; 54V effective net duty mismatch 1 / 2us -> %.3f / %.3f V before neutral subtraction.\n',fs/1000,1e6*T*(1-.54)/4-.75,1e6*T*(1-.90)/4-.75,Vhi*fs*1e-6,Vhi*fs*2e-6);
end
