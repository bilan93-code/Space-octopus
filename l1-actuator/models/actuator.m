% L1 actuator screening model. See results/actuator-notes.md for sources,
% thermal boundaries and bench acceptance. Run: runmat models/actuator.m
output_torque_Nm = 220;
output_rpm = 1;
ratios = [80 100 120];
moving_efficiency = 0.75;
% Static torque transmission is an independent budget, not an efficiency.
% At zero speed the mechanical input and output powers are both zero.
holding_transfer = 0.75;
continuous_drive_Arms = 12;
Tplate_C = 45;
Tmin_C = -20;
Tlimit_C = 100;
bus_min_V = 42;
bus_nom_V = 48;
bus_max_V = 54;
pole_pairs = 10;
years = 5;
hours = years*365.25*24;

% Published cold/hot Kt values refer to +25/+155 C. Use the low
% tolerance limit of the published hot value throughout the screen.
Kt_min_Nm_Arms = 0.252*(1-0.10);
Rll25_max_ohm = 0.083*(1+0.10);
copper_alpha_per_K = 0.00393;
Rll_limit_ohm = Rll25_max_ohm*(1+copper_alpha_per_K*(Tlimit_C-25));
Rll_cold_ohm = Rll25_max_ohm*(1+copper_alpha_per_K*(Tmin_C-25));
Lqll_max_H = 0.39e-3*(1+0.20);
Ke_cold_max_Vrms_krpm = 17.1*(1+0.10);
% Rtheta below is a reference fixture winding-to-ambient number.
% For the design comparison, test the hypothesis that installed
% winding-to-baseplate resistance is no greater than this value.
Rtheta_trial_K_W = 1.21;
% Fixed-angle ohmic dissipation per hottest phase can be 2x its
% rotating average. Use 2x the reference Rtheta as a hotspot screen
% only. Measured local thermal impedances determine the real hotspot.
static_hotspot_multiplier = 2;
moving_hotspot_multiplier = 1;
output_W = output_torque_Nm*2*pi*output_rpm/60;
gear_loss_W = output_W*(1/moving_efficiency-1);
bus_ll_max_Vrms = bus_min_V/sqrt(2); % ideal linear SVPWM fundamental
min_ratio_current = output_torque_Nm/(holding_transfer*Kt_min_Nm_Arms*continuous_drive_Arms);
fprintf('L1 ACTUATOR / TBM2G-11526C / screen, not qualification\n');
fprintf('%.0f Nm from zero through %.1f output rpm | bus %.0f/%.0f/%.0f V | %.1f Arms budget\n',output_torque_Nm,output_rpm,bus_min_V,bus_nom_V,bus_max_V,continuous_drive_Arms);
fprintf('Worst hot Kt %.5f Nm/Arms; Rll upper %.5f ohm at %.0f C and %.5f ohm at %.0f C\n',Kt_min_Nm_Arms,Rll_cold_ohm,Tmin_C,Rll_limit_ohm,Tlimit_C);
fprintf('Output %.3f W while moving; gearbox loss %.3f W at %.2f efficiency; at rest both shaft powers are zero\n',output_W,gear_loss_W,moving_efficiency);
fprintf('Minimum ideal ratio from drive current and static transfer %.3f:1\n',min_ratio_current);
fprintf('Ratio  MotorRPM  ElecHz  Tm_move_Nm  I_move_Arms  I_hold_Arms  Iphase_max_A  Cu_hold_at100_W  Tstand_C  Tmove_C\n');
for ratio = ratios
    motor_rpm = output_rpm*ratio;
    fe_Hz = pole_pairs*motor_rpm/60;
    Tmove = output_torque_Nm/(moving_efficiency*ratio);
    Imove = Tmove/Kt_min_Nm_Arms;
    Ihold = output_torque_Nm/(holding_transfer*ratio*Kt_min_Nm_Arms);
    Ileg_max = sqrt(2)*Ihold;
    % Balanced sinusoidal phase-equivalent RMS current; Rphase=Rll/2
    % in the equivalent wye. At standstill RMS-equivalent I sets the
    % vector amplitude; each individual leg carries a fixed DC current.
    Qhold = 1.5*Rll_limit_ohm*Ihold^2;
    Qmove = 1.5*Rll_limit_ohm*Imove^2;
    % Solve T = Tplate + Rtheta*k*Pcu25*(1+alpha*(T-25)).
    % Constant-current copper-only solution, conditional on assumed Rtheta.
    ramp_static = Rtheta_trial_K_W*static_hotspot_multiplier*1.5*Rll25_max_ohm*Ihold^2;
    ramp_move = Rtheta_trial_K_W*moving_hotspot_multiplier*1.5*Rll25_max_ohm*Imove^2;
    assert(max([ramp_static ramp_move])*copper_alpha_per_K < 1);
    Tstand = (Tplate_C+ramp_static*(1-25*copper_alpha_per_K))/(1-ramp_static*copper_alpha_per_K);
    TmoveC = (Tplate_C+ramp_move*(1-25*copper_alpha_per_K))/(1-ramp_move*copper_alpha_per_K);
    fprintf('%5.0f %8.0f %7.2f %11.3f %12.3f %12.3f %13.3f %16.3f %9.2f %8.2f\n',ratio,motor_rpm,fe_Hz,Tmove,Imove,Ihold,Ileg_max,Qhold,Tstand,TmoveC);
    if ratio == 120
        % Conservative line-line RMS sum without cancellation. Ke cold is
        % specified at 25 C; its value at -20 C is not characterized.
        Vemf = Ke_cold_max_Vrms_krpm*motor_rpm/1000;
        Vres = sqrt(3)*Imove*Rll_limit_ohm/2;
        Vind = sqrt(3)*Imove*2*pi*fe_Hz*Lqll_max_H/2;
        Vrequired = Vemf+Vres+Vind;
        Rtheta_eff_limit = (Tlimit_C-Tplate_C)/Qhold;
        other_W = (Tlimit_C-Tplate_C)/(Rtheta_trial_K_W*static_hotspot_multiplier)-Qhold;
        Ithermal = sqrt((Tlimit_C-Tplate_C)/(1.5*Rll_limit_ohm*Rtheta_trial_K_W*static_hotspot_multiplier));
        max_Nm = min(continuous_drive_Arms,Ithermal)*holding_transfer*ratio*Kt_min_Nm_Arms;
        transfer_min = output_torque_Nm/(ratio*Kt_min_Nm_Arms*min(Ithermal,continuous_drive_Arms));
        fprintf('120:1 steady hold: measured hotspot-to-baseplate effective K/W must be <= %.3f at %.3f W of copper loss (no other heat).\n',Rtheta_eff_limit,Qhold);
        fprintf('With the 2x trial multiplier, equivalent mean thermal-path budget <= %.3f K/W. Extra heat through that same path <= %.3f W.\n',Rtheta_eff_limit/static_hotspot_multiplier,other_W);
        fprintf('Trial stator thermal limit %.3f Arms; predicted steady hold limit %.2f Nm; minimum static transfer %.4f, all conditional on the thermal model.\n',Ithermal,max_Nm,transfer_min);
        fprintf('At 1 rpm output: EMF %.3f + resistive %.3f + reactive %.3f = %.3f V line-line RMS upper sum at tabulated constants, vs %.3f V ideal at minimum bus.\n',Vemf,Vres,Vind,Vrequired,bus_ll_max_Vrms);
        fprintf('Continuous revolutions upper scenario: %.0f output and %.0f motor over %.0f hours at 1 rpm output.\n',hours*60*output_rpm,hours*60*motor_rpm,hours);
        assert(Ihold < continuous_drive_Arms);
        assert(Qhold > 0 && Tstand < Tlimit_C && other_W > 0);
        assert(Vrequired < bus_ll_max_Vrms);
    end
end
