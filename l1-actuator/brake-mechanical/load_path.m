% Quasi-static short load-path screens in N and mm. These are engineering
% checks; joint stiffness, contact fit, wear, grades and fatigue require test.
E = 195e3; % assumed pin modulus MPa over the fit-temperature range
rguide = 61; lever = (40.38+10/2)-23.88; thick_arm = 10;
dguide = 7.996; dvent = 1; Iguide = pi*(dguide^4-dvent^4)/64; drivet = 3; rrivet = 17; plate = 0.40;
dshaft = 20; key_width = 6; key_engaged = 14; key_depth_eff = 2.5;
fprintf('Single guide carrying entire input torque: unsupported lever %.2f mm.\n',lever);
for T = [4.889 7.036 30]
    M = 1000*T; Fguide = M/rguide;
    shear_guide = Fguide/(pi*(dguide^2-dvent^2)/4);
    bend = Fguide*lever*(dguide/2)/Iguide;
    deflect = Fguide*lever^3/(3*E*Iguide);
    bearing_arm = Fguide/(dguide*thick_arm);
    Fkey=M/(dshaft/2);
    key_shear=Fkey/(key_width*key_engaged);
    key_bear=Fkey/(key_engaged*key_depth_eff);
    % Three of six rivets sharing at the limiting inner station, single shear.
    Frivet=M/(3*rrivet);
    rivet_bear=Frivet/(plate*drivet);
    rivet_shear=Frivet/(pi*drivet^2/4);
    fprintf('Torque %.3f Nm: guide %.2f N / %.2f MPa bending / %.4f mm deflection, shear %.2f MPa, armature bearing %.2f MPa.\n',T,Fguide,bend,deflect,shear_guide,bearing_arm);
    fprintf('    6x14mm key shear %.2f MPa / effective bearing %.2f MPa; 3/6 rivets shear %.2f MPa, diaphragm bearing %.2f MPa.\n',key_shear,key_bear,rivet_shear,rivet_bear);
end
