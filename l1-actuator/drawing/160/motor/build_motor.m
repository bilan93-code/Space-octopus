% Motor-local coordinates in mm, brake end at Z0 with +Z towards reducer.
% Off-drawing interior diameters are expressly representative. See motor.md.
motor_ring('tbm_stator_stack',57.500,36.75,26.30,0,0,0);
motor_ring('tbm_rear_end_turns',56.005,39.00,7.70,12,39.20,2.25);
motor_ring('tbm_front_end_turns',56.300,39.00,8.79,12,39.20,2.25);
motor_ring('tbm_lead_board',56.885,38.00,1.60,0,0,0);
motor_ring('tbm_rotor_yoke',32.75,28.7675,35.36,0,0,0);
motor_ring('tbm_field_band',36.25,32.75,35.36,20,36.35,0.28);
f=fopen('tbm11526c.assembly','w');
fprintf(f,'runmat 0.7\nstd 1\nassembly tbm11526c {\n');
place(f,'tbm_stator_stack','stationary_laminations',7.70);
place(f,'tbm_rear_end_turns','stationary_brake_end_winding',0);
place(f,'tbm_front_end_turns','stationary_lead_end_winding',34.00);
place(f,'tbm_lead_board','stationary_termination_envelope',42.79);
place(f,'tbm_rotor_yoke','rotating_field_carrier',7.00);
place(f,'tbm_field_band','rotating_magnetic_envelope',7.00);
fprintf(f,'}\n'); fclose(f);
function place(f,name,label,z)
    fprintf(f,'    use part %s as %s {\n',name,label);
    fprintf(f,'        placement = { placement = offset, offset = { translation = [0 mm, 0 mm, %.4f mm] } }\n    }\n',z);
end
function motor_ring(name,ro,ri,height,n,cut_r,cutrad)
    f=fopen([name '.part'],'w');
    fprintf(f,'runmat 0.7\nstd 1\npart %s {\n    sketch ring on origin.xy {\n',name);
    fprintf(f,'        outer = circle(center = [0 mm, 0 mm], radius = %.4f mm)\n',ro);
    fprintf(f,'        bore = circle(center = [0 mm, 0 mm], radius = %.4f mm)\n    }\n',ri);
    fprintf(f,'    feature body = extrude(profile = sketch.ring, distance = %.4f mm, mode = new)\n',height);
    if n>0
        % Shallow edge flutes on field and relief between end-winding groups
        % provide visual separation. Their depths/pitch are illustrative.
        fprintf(f,'    sketch edge_reliefs on origin.xy {\n');
        for k=1:n
            angle=2*pi*(k-1)/n;
            fprintf(f,'        relief%d = circle(center = [%.5f mm, %.5f mm], radius = %.4f mm)\n',k,cut_r*cos(angle),cut_r*sin(angle),cutrad);
        end
        fprintf(f,'    }\n    feature edges = extrude(profile = sketch.edge_reliefs, distance = %.4f mm, mode = cut)\n',height);
    end
    fprintf(f,'    output %s = { body = feature.body.body }\n}\n',name); fclose(f);
end
