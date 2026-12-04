% Run from this directory. The previously checked thermal model is reused.
addpath('../thermal');
kt = 0.2268;              % Nm/A rms, hot datasheet tolerance floor
phase_limit_A = 12;
hold_transfer = 0.75;     % static torque transfer, independent of efficiency
drive_efficiency = 0.75;  % only a common reference, not a supplier guarantee
torque_Nm = 220;
rotor_J = 3.55e-4;        % kg m^2
phase_hot_R = (0.083*1.10/2)*(1+0.00393*(100-25));
output_power = torque_Nm*(2*pi/60);
% Existing candidate heat paths, guarded brake current, two picks/min.
% The separate speed-dependent residual loss allocation remains 0.5 W.
cfg = [45 .10 2.13 12 .50 2 2 1 2.30 hold_transfer 1 .655 Inf .630 120];
fprintf('220 Nm, 0 to 1 rpm. Current uses %.2f static transfer; moving %.2f efficiency.\n',hold_transfer,drive_efficiency);
fprintf('Gear   shaft    Hold    leg pk   Cu @100C   J rotor   2x brake min   min static  Input W  Hold motor C\n');
for ratio=[80 100 120 160]
    I = torque_Nm/(ratio*hold_transfer*kt);
    shaft_T = torque_Nm/(ratio*hold_transfer);
    cfg(15) = ratio;
    cfg(10) = hold_transfer;
    max_hold_motor = -Inf;
    for angle=0:10:350
        theta = solve_point(1,angle,cfg);
        max_hold_motor = max(max_hold_motor,max(theta(1:3)));
    end
    cfg(10) = drive_efficiency;
    [theta,~,~,p25,b] = solve_point(2,0,cfg);
    pin = output_power+sum(p25+b.*(theta-25));
    fprintf('%4d %7.3f %7.3f %8.3f %10.3f %9.3f %12.3f %9.4f %8.2f %13.2f\n', ...
        ratio,shaft_T,I,sqrt(2)*I,3*phase_hot_R*I^2,rotor_J*ratio^2,2*shaft_T, ...
        torque_Nm/(ratio*kt*phase_limit_A),pin,max_hold_motor);
    if ratio==120; pin120=pin; end
end
% Change only 160:1 moving efficiency. This includes the effect of
% higher motor current as efficiency falls. No such efficiency is claimed.
cfg(15)=160;
lo=0.45; hi=0.85;
for n=1:20
    eta = (lo+hi)/2; cfg(10)=eta;
    [theta,~,~,p25,b] = solve_point(2,0,cfg);
    pin = output_power+sum(p25+b.*(theta-25));
    if pin>pin120
        lo=eta;
    else
        hi=eta;
    end
end
assert(lo>0.45 && hi<0.85);
fprintf('160:1 break-even moving efficiency %.4f vs 120:1 at %.2f for the same input power.\n',(lo+hi)/2,drive_efficiency);
fprintf('160:1 break-even static transfer %.4f vs 120:1 at %.2f for the same hold current.\n',120/160*hold_transfer,hold_transfer);
fprintf('Output kinetic energy with 110 kg m^2 nonmotor inertia at 1 rpm: %.4f J (120), %.4f J (160).\n', ...
    0.5*(110+rotor_J*120^2)*(2*pi/60)^2,0.5*(110+rotor_J*160^2)*(2*pi/60)^2);
