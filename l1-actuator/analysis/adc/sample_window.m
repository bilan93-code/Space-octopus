% Run from the project root: runmat --offline - < analysis/adc/sample_window.m
% Center-aligned SVPWM, upper pulses centered. An all-low window straddles
% the carrier's opposite extreme and gives access to all three low-side shunts.
torque_Nm = 220;
gear_ratio = 120;
transfer_floor = 0.75;
hot_Kt_min_Nm_Arms = 0.2268;
phase_peak_A = sqrt(2)*torque_Nm/(gear_ratio*transfer_floor*hot_Kt_min_Nm_Arms);
period_us = 50;
pole_pairs = 10;
hot_phase_ohm = 0.5*0.083*1.10*(1+0.00393*(100-25));
cold_phase_ohm = 0.5*0.083*0.90*(1+0.00393*(-20-25));
Lq_H = 0.5*0.00039*[0.80,1.20];
psi_Wb = 17.1*sqrt(2/3)/(1000*(2*pi/60)*pole_pairs)*[0.80,1.10];

theta = (0:359)*pi/180;
phases = [theta;theta-2*pi/3;theta+2*pi/3];
% The guard is from trigger uncertainty and sample aperture together, both
% explicitly allocated. Actual ADC trigger/scan timing needs a scope trace.
jitter_us = 0.25;
aperture_us = 1.0;
n = 0;
fprintf('Center-aligned 20 kHz three-shunt sampling at %.3f A phase peak.\n', phase_peak_A);
fprintf('Speed    worst all-low width (us)   time to aperture (us)   worst bus (V)\n');
for speed_rpm = [-1 0 1]
    worst_width_us = Inf;
    worst_bus_V = NaN;
    electrical_speed = pole_pairs*gear_ratio*speed_rpm*2*pi/60;
    for bus_V = [42 48 54]
        for resistance = [cold_phase_ohm hot_phase_ohm]
            for inductance = Lq_H
                for flux = psi_Wb
                    for sign_torque = [-1 1]
                        iq = phase_peak_A*sign_torque;
                        vd = -electrical_speed*inductance*iq;
                        vq = resistance*iq+electrical_speed*flux;
                        phase_V = vd*cos(phases)-vq*sin(phases);
                        midpoint_V = 0.5*(max(phase_V,[],1)+min(phase_V,[],1));
                        duty = 0.5+(phase_V-midpoint_V)/bus_V;
                        assert(all(duty(:)>0 & duty(:)<1));
                        width_us = period_us*(1-max(duty(:)));
                        if width_us < worst_width_us
                            worst_width_us = width_us;
                            worst_bus_V = bus_V;
                        end
                        n = n+1;
                    end
                end
            end
        end
    end
    to_aperture_us = 0.5*worst_width_us-jitter_us-0.5*aperture_us;
    fprintf('%+3.0f rpm %15.3f %24.3f %17.0f\n',speed_rpm,worst_width_us,to_aperture_us,worst_bus_V);
    assert(to_aperture_us > 0);
end

% Also evaluate full algorithm voltage-command limit, including transient
% commands. phase spread/Vdc <= 0.90 in all sectors. Centering puts half the
% remaining duty in each of the all-low and all-high zero vectors.
full_spread_limit = 0.90;
full_width_us = 0.5*period_us*(1-full_spread_limit);
full_settle_us = 0.5*full_width_us-jitter_us-0.5*aperture_us;
fprintf('%d plant/supply/sign cases x %d electrical angles.\n',n,numel(theta));
fprintf('At full 90%% voltage spread: %.3f us all-low width, %.3f us before aperture.\n',full_width_us,full_settle_us);
for settling_us = [2 3 5 8]
    % Require the window's half-width to contain the aperture after the
    % preceding edge, including the firmware trigger-jitter allocation.
    max_spread = 1-4*(settling_us+jitter_us+0.5*aperture_us)/period_us;
    assert(max_spread > 0 && max_spread < full_spread_limit);
    fprintf('Measured edge-to-valid %.1f us -> max command spread %.1f%% of bus for this aperture.\n', ...
        settling_us,100*max_spread);
end
assert(n==144 && abs(full_settle_us-0.5)<1e-10);
