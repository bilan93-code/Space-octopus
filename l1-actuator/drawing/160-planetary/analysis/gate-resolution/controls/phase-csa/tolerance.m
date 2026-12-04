% True 5 V/V physical network. Enumerate worst matching, op-amp and shunt.
% Values are electrical design/screening allocations, not measured hardware.
sy=fileread('phase-csa.circuit');assert(contains(sy,'OPA320AIDBVR') && contains(sy,'TNPW08052K00BEEA') && contains(sy,'TNPW080510K0BEEA'));
worst=0;minCM=Inf;maxCM=-Inf;outMin=Inf;outMax=-Inf;n=0;
for temp=[-20 25 100]
 tol=.001+25e-6*abs(temp-25);
 for j=0:15
  bit=2*mod(floor(j./[1 2 4 8]),2)-1;R=[2000 10000 2000 10000].*(1+bit*tol);
  for ref=[1.637 1.663] % 1.65 ±13mV differential wrt stored calibration. Derive below.
   for cm=[-.075 .075]
    for sh=[.0098 .0102]
     for off=[-1 1]*(150e-6+5e-6*abs(temp-25))
      i=[-26 -20 0 20 26];vp=(R(2)*(cm+i*sh)+R(1)*ref)/(R(1)+R(2));
      vo=(1+R(4)/R(3))*(vp+off)-cm*R(4)/R(3);
      minCM=min(minCM,min(vp));maxCM=max(maxCM,max(vp));outMin=min(outMin,min(vo));outMax=max(outMax,max(vo));
      worst=max(worst,max(abs((vo-1.65)/.05-i)));n=n+numel(i);
     end
    end
   end
  end
 end
end
% Midbuffer source/sink loading approximately three 10k feedback legs. All
% balanced phase currents sum zero. Shared +reference supplies ~0.41mA.
Iref=3*(1.65-1.65/6)/1e4;
T=373.15;k=1.380649e-23;noiseGain=6;rp=2000*10000/12000;
% Two independent input-side resistor equivalents and op-amp white noise;
% 100 ohm ADC isolator Johnson noise and reference-buffer noise included.
en=sqrt((7e-9*noiseGain)^2+(4*k*T*rp*2*noiseGain^2)+(4*k*T*100)+(7e-9)^2);
bw=1/(4*100*1e-9);ir=en*sqrt(bw)/.05;
lsb=3.3/4095/.05;alloc=.030+.005*20+4.5*lsb+.030+.060;
fprintf('%d DC corners: output %.5f..%.5f V, OPA input common-mode %.5f..%.5f V for up to ±26 A, low Kelvin return ±75mV and shunt ±2%%. Raw uncalibrated worst current indication error %.4f A.\n',n,outMin,outMax,minCM,maxCM,worst);
fprintf('Shared half-reference nominal load %.3f mA, 12bit ADC LSB %.5f A/count, predicted white noise %.3f mA RMS, six sigma %.3f mA (power/EMI and ADC excluded).\n',Iref*1000,lsb,ir*1000,6*ir*1000);
fprintf('Unit-qualified zero 0.030 A, gain 0.5%% x 20, ADC incl quantization 4.5counts = %.5fA, pickup/noise 0.030A and settling 0.060A give %.5f A worst additive vs 0.300A control allocation.\n',4.5*lsb,alloc);
assert(minCM>-.10 && maxCM<3.40 && outMin>.03 && outMax<3.27 && alloc<.30);
