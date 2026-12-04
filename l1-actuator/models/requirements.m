% Earth-Moon L1 robotic servicing joint, prototype requirements and reference conversions.
% The physical axis has one rotary motor and reducer. SI except labeled units.
torque_Nm = 220;
reach_m = 1;
contact_m_s = 0.02;
cruise_rpm = 1;
precision_rpm = contact_m_s * 60/(2*pi*reach_m);
mission_year = 5;
bus_V = [42, 48, 54];
source_limit_A = 10;
sink_limit_A = 5;
coldplate_degC = [-20, 45];
wind_target_degC = 100;
phase_cont_design_Arms = 12;
duty_hold_move_inhibit = [0.60, 0.20, 0.20];
assert(abs(sum(duty_hold_move_inhibit)-1)<1e-8);
fprintf('Precision at 1 m reach: %.4f rpm, free motion: %.2f rpm = %.2f cm/s\n',precision_rpm,cruise_rpm,reach_m*cruise_rpm*2*pi/60*100);
fprintf('Output rating %.1f Nm at 0 to %.2f rpm, power at 1 rpm %.3f W.\n',torque_Nm,cruise_rpm,torque_Nm*cruise_rpm*2*pi/60);
fprintf('Bus %.0f to %.0f V (%.0f nominal), bench source/sink %.0f / %.0f A\n',bus_V(1),bus_V(3),bus_V(2),source_limit_A,sink_limit_A);
