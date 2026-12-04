% Conditional example using output-side inertia and measured-or-assumed sliding torque directly.
% Shared magnetic analysis predicts 22.76--69.19 ms command-to-first friction; includes its 5ms switch allocation.
% Separately add up to one 10ms polling interval when only a software command tells the live brake supply to drop.
Jset=[10 115.112];loadNm=220;brakeNm=330;ramp=.020;
f=fopen('blackout-corners.csv','w');fprintf(f,'J_kgm2,initial_rpm,onset_ms,angle_before_friction_deg,total_stop_deg,friction_energy_J,stop_time_s\n');
for J=Jset;for rpm=[0 1];for onsetMs=[22.76 69.19 79.19]
 d=onsetMs/1000;w0=rpm*2*pi/60;w1=w0+loadNm*d/J;before=w0*d+.5*loadNm*d^2/J;
 t0=ramp*loadNm/brakeNm+sqrt((ramp*loadNm/brakeNm)^2+2*J*ramp*w1/brakeNm);
 t=min(ramp,t0);mid=w1*t+.5*loadNm*t^2/J-brakeNm*t^3/(6*ramp*J);
 w2=max(0,w1+loadNm*t/J-.5*brakeNm*t^2/(ramp*J));tail=0;if t==ramp;tail=J*w2/(brakeNm-loadNm);end
 distance=before+mid+w2*tail/2;heat=(brakeNm/ramp)*(w1*t^2/2+loadNm*t^3/(3*J)-brakeNm*t^4/(8*ramp*J))+brakeNm*w2*tail/2;
 assert(abs(heat-(J*w0^2/2+loadNm*distance))<1e-7);fprintf(f,'%.3f,%.0f,%.2f,%.4f,%.4f,%.3f,%.5f\n',J,rpm,onsetMs,before*180/pi,distance*180/pi,heat,d+t+tail);
 if J==10 && rpm==1;fprintf('J=10 kgm2, 220Nm overrun at 1rpm, %.2fms onset: %.3f degrees before friction, %.3f degrees total, %.2fJ brake work.\n',onsetMs,before*180/pi,distance*180/pi,heat);end
end;end;end;fclose(f);
fprintf('12 solved corners satisfy kinetic energy + load work. No finite arrest under constant positive overrun if measured output sliding brake torque <=220 Nm.\n');
