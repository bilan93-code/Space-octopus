% Analytic series-RL bolted-fault timing over a bounded conducting interval.
% A fixed rail drives a loop initially at 15.242 A. Clearing is ideal only
% at the end of the declared total delay. No avalanche/freewheel decay follows.
bus_v = [42 54];
loop_r = [0.033 0.090];
loop_l = [0.20e-6 2e-6 50e-6];
threshold_a = [21.80 26.51];
delay_s = [0.5e-6 2e-6 5e-6];
i0 = 15.242;
out=fopen('fault-delay.csv','w');
fprintf(out,'Vbus_V,Rloop_ohm,Lloop_uH,trip_A,delay_us,cross_us,peak_A,I2t_A2s,energy_L_mJ\n');
for vb=bus_v
    for r=loop_r
        for l=loop_l
            asymptote=vb/r;
            tau=l/r;
            for trip=threshold_a
                cross=tau*log((asymptote-i0)/(asymptote-trip));
                for delay=delay_s
                    duration=cross+delay;
                    end_current=asymptote+(i0-asymptote)*exp(-duration/tau);
                    % Integrate I^2 over the entire interval with a positive integrand.
                    time=linspace(0,duration,1001);
                    current=i0+(asymptote-i0)*(-expm1(-time/tau));
                    i2t=trapz(time,current.^2);
                    assert(abs(current(end)-end_current)<1e-8 && end_current>trip);
                    fprintf(out,'%.0f,%.3f,%.2f,%.2f,%.2f,%.6f,%.5f,%.9g,%.6f\n',vb,r,l*1e6,trip,delay*1e6,cross*1e6,end_current,i2t,500*l*end_current^2);
                end
            end
        end
    end
end
fclose(out);
fprintf('Wrote 72 fault-delay cases. Post-turnoff, shared inductance and FET SOA require separate evidence.\n');
