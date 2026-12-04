% Bounded output-axis brake tests, independent of static friction calculation.
% Dynamic output torque has to be MEASURED through the actual rotating
% friction pair and reducer in the overrunning direction.
Tload = 220;             % continuous external overrunning torque, Nm
Tdyn = 330;              % preliminary required guaranteed dynamic torque, Nm
initial_speed = 2*pi/60; % 1 rpm, before complete loss of motor support
ang = 180/pi;
assert(Tdyn>Tload);
fprintf('Assume %.0f Nm constant overrunning load, %.0f Nm measured sliding brake at output, initial 1 rpm.\n',Tload,Tdyn);
fprintf('Inertia   onset_ms   onset_rpm   slip_deg_total   brake_heat_J   stop_s_total\n');
for inertia=[10 50 115.112]
    for delay=[0.02 0.05 0.10 0.25 0.50]
        w = initial_speed+Tload/inertia*delay;
        travel_delay = initial_speed*delay+0.5*Tload/inertia*delay^2;
        stop_s = w*inertia/(Tdyn-Tload);
        travel_brake = w*stop_s/2;
        Efric = Tdyn*travel_brake;
        E0 = 0.5*inertia*initial_speed^2;
        assert(abs(Efric-E0-Tload*(travel_brake+travel_delay))<1e-8);
        fprintf('%7.3f %10.0f %11.3f %16.3f %14.3f %14.3f\n',inertia,1000*delay,w*60/(2*pi),(travel_brake+travel_delay)*ang,Efric,delay+stop_s);
    end
end
