% Per-conductor checks used to size the PCB current paths. Lengths in mm,
% resistance in ohms. Inputs are layout budgets, pending measurement of
% the fabricated geometry and confirmation by the chosen board house.
clear;
rho20 = 1.7241e-8;             % ohm m, annealed copper at 20 deg C
alpha = 0.00393;               % 1/K, copper near room temperature
copper_hot_C = 85;
rho = rho20 * (1 + alpha * (copper_hot_C - 20));
finished_foil_min_um = 63;     % 70 um specified, allow 10 percent loss
finished_track_min_mm = 3.0;
single_leg_length_mm = 40;     % explicit example, run per measured path
R_track = rho * single_leg_length_mm * 1e-3 / ...
    (finished_track_min_mm * 1e-3 * finished_foil_min_um * 1e-6);
board_thickness_mm = 1.8;      % nominal six-layer stack including masks
finished_via_dia_mm = 0.35;
barrel_plating_min_um = 20;
ri = finished_via_dia_mm * 1e-3 / 2;
ro = ri + barrel_plating_min_um * 1e-6;
R_barrel = rho * board_thickness_mm * 1e-3 / (pi * (ro^2 - ri^2));
vias = 8;                      % example closely spaced parallel array
share_factor = 1.5;            % hottest barrel 1.5x equal-share current
I = [12, 12 * sqrt(2), 20];    % Arms; static peak at 12 Arms; imposed ceiling
fprintf('Copper at %g C, finished track %.2f mm x %.0f um, length %.0f mm\n', ...
    copper_hot_C, finished_track_min_mm, finished_foil_min_um, single_leg_length_mm);
fprintf('Track %.3f mOhm. Single through barrel %.3f mOhm. %d ideal parallel %.3f mOhm.\n', ...
    1e3*R_track, 1e3*R_barrel, vias, 1e3*R_barrel/vias);
fprintf('I[A]  track drop[mV]  track loss[W]  hottest barrel[mW]\n');
for k = 1:numel(I)
    fprintf('%.3f  %.3f  %.4f  %.4f\n', I(k), I(k)*R_track*1000, ...
        I(k)^2*R_track, 1000*(I(k)*share_factor/vias)^2*R_barrel);
end
assert(R_track > 0 && R_barrel > 0);
% This model excludes pad constriction, contact and spreading resistance.
% Per-branch current, heat rejection and rise require layout extraction and
% thermal testing. Copper width alone cannot establish a current rating.

% First-order resistance of the authored high-side rail and phase strip.
% Parallel conductors from input to the selected high side: B.Cu plus
% In2.Cu. Ignore other same-net copper for this estimate. Each branch
% uses one term per rail section. Includes the narrow TO-220 lead exits;
% excludes plating barrel/lead/contact resistance and 3D spreading.
t_outer = finished_foil_min_um * 1e-6;
t_inner = 0.9*35e-6;
w_bus = 5e-3;
fet_centres_mm = [42 68 94];
trunk_m = (5.7 + (fet_centres_mm - 10))*1e-3;
R_bus = rho * (trunk_m/w_bus + 3.0/3.0 + 2.3/1.8) / (t_outer + t_inner);
% Selected high-side source to the CENTRE of the phase output terminal.
R_phase = rho/t_outer * (2.5/1.8 + (sqrt(2)*2.96 + 15.54)/3.2);
fprintf('Ideal dual-layer VBUS rail J1 -> Q1/Q3/Q5 drain [mOhm]: %.4f  %.4f  %.4f\n',1e3*R_bus(1),1e3*R_bus(2),1e3*R_bus(3));
fprintf('Single outer-layer high-side source -> phase terminal centre [mOhm]: %.4f\n',1e3*R_phase);
fprintf('At 20 A instantaneous far-leg VBUS drop + phase drop [V]: %.4f\n',20*(R_bus(3)+R_phase));
