% Run in drawing/160-planetary to generate the rear enclosure and native assemblies.
% XY is transverse to the shaft. Z0 is the brake rear datum and +Z is output.
out='integration/';
boxpart(out,'fixture_base',[-91 -104 91 -94],410,'Narrow bench fixture','6061_aluminum','#ADB9C2');
bay_saddle(out);
boxpart(out,'encoder_shelf',[-17 -69.7 17 -13],3.2,'Internal encoder support','6061_aluminum','#9DAFBC');
boxpart(out,'encoder_foot',[-6 -71.70 6 -69.7],3.2,'Encoder support foot envelope','6061_aluminum','#9DAFBC');
% The circular PCB uses its own plate. This flange mates the plate edge.
annulus(out,'pcb_transfer_flange',78,69,4,'Circular cold plate transfer flange','6061_aluminum','#8FA4AF');
a=(30:60:330)*pi/180;
h=[65*cos(a)',65*sin(a)',3.2*ones(6,1)];
round_part(out,'encoder_front_flange',78,59.50,4,h,'Rear bay adapter to brake frame','6061_aluminum','#8FA4AF');
annulus(out,'rear_bay_shell',78,74,64,'Circular rear electronics housing','6061_aluminum','#354F66');
annulus(out,'encoder_shell',78,72,26,'Encoder and harness chamber','6061_aluminum','#647D90');
half_shell(out,'rear_bay_section',78,74,64,'Rear electronics housing lower half');
half_shell(out,'encoder_section',78,72,26,'Encoder chamber lower half');
a=(0:7)*pi/4;
h=[75.35*cos(a)',75.35*sin(a)',1.55*ones(8,1)];
round_part(out,'rear_end_cover',77.95,0,4,h,'Removable round rear cover','6061_aluminum','#69869A');
a=(0:7)*pi/4;
h=[71*cos(a)',71*sin(a)',2.75*ones(8,1)];
bulkhead(out,'fixed_ring_mount',83,54.5,5,h,'Planetary fixed-ring reaction bracket');
bulkhead(out,'output_mount',69,55,8,zeros(0,3),'Output bearing support');
annulus(out,'output_bearing',54.95,40.06,8,'Bearing register envelope Ø80','steel','#94A7B4');
annulus(out,'output_pilot',15.96,12.5,2.50,'Output pilot Ø31.92 reference','titanium','#668094');
a=a+pi/8;
h=[31*cos(a)',31*sin(a)',4.10*ones(8,1)];
round_part(out,'planetary_output_flange',38.5,12.5,6,h,'Output adapter on Ø62 bolt circle','titanium','#59758B');
shaft(out);
assembly_file('actuator_planetary.assembly','actuator_planetary',0);
assembly_file('actuator_planetary_closed.assembly','actuator_planetary_closed',1);
assembly_file('actuator_planetary_exploded.assembly','actuator_planetary_exploded',2);
build_mounting_check(out);
fprintf('Wrote service, closed and exploded native planetary actuator assemblies.\n');

function build_mounting_check(out)
    % Independent outer-envelope check preserves the real motor, shaft, brake,
    % controller and housing. Involute profiles are checked in planetary/.
    annulus(out,'check_fixed_rings',75,68.0,91,'Check only: fixed ring and spacer envelope','steel','#51687A');
    annulus(out,'check_case_input',11,7.025,17,'Check only: input bore interface','steel','#51687A');
    annulus(out,'check_s1_cheek',54,12,3,'Check only: front rotating carrier sweep','steel','#51687A');
    annulus(out,'check_final_journal',40,16,8,'Check only: final bearing register envelope','steel','#51687A');
    f=fopen([out 'planetary_mounting_envelope.assembly'],'w'); assert(f>0);
    fprintf(f,'runmat 0.7\nstd 1\nassembly planetary_mounting_envelope {\n');
    occurrence(f,'part','check_fixed_rings','.','fixed_housing',[0 0 5]);
    occurrence(f,'part','check_case_input','.','input_bore',[0 0 0]);
    occurrence(f,'part','check_s1_cheek','.','input_cheek',[0 0 1.5]);
    occurrence(f,'part','check_final_journal','.','output_register',[0 0 105]);
    fprintf(f,'}\n'); assert(fclose(f)==0);
    text=fileread('actuator_planetary_closed.assembly');
    text=strrep(text,'assembly actuator_planetary_closed {','assembly planetary_mount_check {');
    text=strrep(text,'use assembly planetary_160 from "planetary" as planetary', ...
        'use assembly planetary_mounting_envelope from "integration" as planetary_mount_envelopes');
    assert(contains(text,'as planetary_mount_envelopes'));
    f=fopen('planetary_mount_check.assembly','w'); assert(f>0);
    fwrite(f,text,'char'); assert(fclose(f)==0);
end

function f=new_part(out,name)
    f=fopen([out name '.part'],'w'); assert(f>0);
    fprintf(f,'runmat 0.7\nstd 1\npart %s {\n',name);
end

function finish(f,name,label,material,color)
    fprintf(f,'    output %s = { body = feature.body.body, label = "%s", material = "material.%s", color = "%s" }\n}\n',name,label,material,color);
    assert(fclose(f)==0);
end

function polygon(f,pts,tag)
    for k=1:size(pts,1)
        p=pts(k,:); q=pts(mod(k,size(pts,1))+1,:);
        fprintf(f,'        %s%d = line(start = [%.6f mm, %.6f mm], end = [%.6f mm, %.6f mm])\n',tag,k,p,q);
    end
end

function circ(f,key,x,y,r)
    fprintf(f,'        %s = circle(center = [%.6f mm, %.6f mm], radius = %.6f mm)\n',key,x,y,r);
end

function drill(f,holes)
    for j=1:size(holes,1)
        circ(f,['drill' num2str(j)],holes(j,1),holes(j,2),holes(j,3));
    end
end

function boxpart(out,name,range,depth,label,material,color)
    f=new_part(out,name);
    fprintf(f,'    sketch profile on origin.xy {\n');
    polygon(f,range([1 2; 3 2; 3 4; 1 4]),'e');
    fprintf(f,'    }\n    feature body = extrude(profile = sketch.profile, distance = %.6f mm, mode = new)\n',depth);
    finish(f,name,label,material,color);
end

function annulus(out,name,outer,inner,depth,label,material,color)
    round_part(out,name,outer,inner,depth,zeros(0,3),label,material,color);
end

function round_part(out,name,outer,inner,depth,holes,label,material,color)
    f=new_part(out,name);
    fprintf(f,'    sketch profile on origin.xy {\n');
    circ(f,'outer',0,0,outer);
    if inner>0; circ(f,'bore',0,0,inner); end
    drill(f,holes);
    fprintf(f,'    }\n    feature body = extrude(profile = sketch.profile, distance = %.6f mm, mode = new)\n',depth);
    finish(f,name,label,material,color);
end

function half_shell(out,name,outer,inner,depth,label)
    f=new_part(out,name);
    fprintf(f,'    sketch profile on origin.xy {\n');
    % Only the service section is faceted, with less than 0.025 mm sag.
    a=linspace(pi,2*pi,65)';
    b=flipud(a);
    polygon(f,[outer*cos(a),outer*sin(a); inner*cos(b),inner*sin(b)],'p');
    fprintf(f,'    }\n    feature body = extrude(profile = sketch.profile, distance = %.6f mm, mode = new)\n',depth);
    finish(f,name,label,'6061_aluminum','#425F73');
end

function bay_saddle(out)
    f=new_part(out,'bay_skid');
    fprintf(f,'    sketch block on origin.xy {\n');
    polygon(f,[-35 -94;35 -94;35 -63;-35 -63],'e');
    fprintf(f,'    }\n    feature body = extrude(profile = sketch.block, distance = 64 mm, mode = new)\n');
    fprintf(f,'    sketch seat on origin.xy {\n');
    circ(f,'saddle_clearance',0,0,78.05);
    fprintf(f,'    }\n    feature clear = extrude(profile = sketch.seat, distance = 64 mm, mode = cut)\n');
    finish(f,'bay_skid','Electronics chassis saddle envelope','6061_aluminum','#7B93A1');
end

function bulkhead(out,name,w,inner,depth,holes,label)
    f=new_part(out,name);
    top=max(inner+12,39);
    if ~isempty(holes); top=max(top,max(holes(:,2))+max(holes(:,3))+8); end
    fprintf(f,'    sketch profile on origin.xy {\n');
    polygon(f,[-w -94;w -94;w top-9;w-9 top;-w+9 top;-w top-9],'e');
    circ(f,'register',0,0,inner);
    drill(f,holes);
    fprintf(f,'    }\n    feature body = extrude(profile = sketch.profile, distance = %.6f mm, mode = new)\n',depth);
    finish(f,name,label,'6061_aluminum','#9DAFBC');
end

function shaft(out)
    f=new_part(out,'planetary_input_shaft');
    step=[0 4.85 17;17 9.95 87.5;104.5 12 55.5;160 6.95 29.25];
    for k=1:size(step,1)
        plane='origin.xy';
        if k>1
            fprintf(f,'    feature step_plane%d = plane.offset(base = origin.xy, distance = %.6f mm)\n',k,step(k,1));
            plane=['plane.step_plane' num2str(k)];
        end
        fprintf(f,'    sketch shaft%d on %s {\n',k,plane);
        circ(f,'section',0,0,step(k,2));
        if k==1; feature='body'; mode='new'; else; feature=['step' num2str(k)]; mode='add'; end
        fprintf(f,'    }\n    feature %s = extrude(profile = sketch.shaft%d, distance = %.6f mm, mode = %s)\n',feature,k,step(k,3),mode);
    end
    finish(f,'planetary_input_shaft','Stepped shaft with Ø14 gear input seat','steel','#526C82');
end

function assembly_file(filename,name,view)
    f=fopen(filename,'w'); assert(f>0); fprintf(f,'runmat 0.7\nstd 1\nassembly %s {\n',name);
    own='integration'; old='../160/integration'; spread=(view==2);
    brake=-28*spread; motor=27*spread; gear=97*spread; cartridge=-106*spread;
    encoder=-63*spread; ring=-61*spread; spindle=104*spread;
    occurrence(f,'part','fixture_base',own,'frame',[0 0 -112]);
    occurrence(f,'part','bay_skid',own,'rear_bay_chassis_saddle',[0 0 -104]);
    if view==1
        occurrence(f,'part','rear_bay_shell',own,'rear_housing',[0 0 -104]);
        occurrence(f,'part','encoder_shell',own,'encoder_housing',[0 0 -36]);
        occurrence(f,'part','rear_end_cover',own,'rear_cover',[0 0 -108]);
    else
        occurrence(f,'part','rear_bay_section',own,'rear_housing_section',[0 0 -104+ring]);
        occurrence(f,'part','encoder_section',own,'encoder_housing_section',[0 0 -36+encoder]);
        if spread
            occurrence(f,'part','rear_end_cover',own,'rear_cover',[0 0 -218]);
        end
    end
    occurrence(f,'part','pcb_transfer_flange',own,'cold_plate_ring',[0 0 -40+encoder]);
    occurrence(f,'part','encoder_front_flange',own,'harness_chamber_flange',[0 0 -10+brake]);
    occurrence(f,'assembly','round_controller','electronics','rear_pcb',[0 0 -40+cartridge],true);
    occurrence(f,'part','encoder_shelf',own,'encoder_support',[0 0 -32.1+encoder]);
    occurrence(f,'part','encoder_foot',own,'encoder_foot',[0 0 -32.1+encoder]);
    occurrence(f,'part','encoder_head',old,'encoder',[0 0 -28.9+encoder]);
    occurrence(f,'part','encoder_ic',old,'encoder_chip',[0 0 -27.3+encoder]);
    occurrence(f,'part','angle_magnet',old,'angle_magnet',[0 0 -25.5+encoder]);
    occurrence(f,'part','brake_mount',old,'brake_support',[0 0 -6+brake]);
    occurrence(f,'assembly','brake_applied','../../brake-mechanical/cad','parking_brake',[0 0 brake]);
    occurrence(f,'part','rear_input_bearing',old,'bearing_rear',[0 0 75+brake]);
    occurrence(f,'part','rear_shaft_mount',old,'bearing_rear_support',[0 0 75+brake]);
    occurrence(f,'part','planetary_input_shaft',own,'input_shaft',[0 94*spread -22.5]);
    occurrence(f,'part','rotor_carrier',old,'carrier',[-110*spread 40*spread 90+motor]);
    occurrence(f,'assembly','tbm11526c','../160/motor','motor',[0 0 83+motor]);
    occurrence(f,'part','motor_clamp',old,'rear_clamp',[0 0 92+motor]);
    occurrence(f,'part','motor_clamp',old,'front_clamp',[0 0 109+motor]);
    occurrence(f,'part','motor_saddle',old,'rear_saddle',[0 0 92+motor]);
    occurrence(f,'part','motor_saddle',old,'front_saddle',[0 0 109+motor]);
    occurrence(f,'part','front_input_bearing',old,'bearing_front',[0 0 132+motor]);
    occurrence(f,'part','front_shaft_mount',old,'bearing_front_support',[0 0 132+motor]);
    occurrence(f,'part','fixed_ring_mount',own,'gearbox_reaction_mount',[0 0 150+gear]);
    if spread
        occurrence(f,'assembly','planetary_stages','planetary','planetary',[0 0 150+gear]);
    else
        occurrence(f,'assembly','planetary_160','planetary','planetary',[0 0 150]);
    end
    occurrence(f,'part','output_bearing',own,'bearing_output',[0 0 255+gear+spindle]);
    occurrence(f,'part','output_mount',own,'bearing_output_support',[0 0 255+gear+spindle]);
    occurrence(f,'part','output_pilot',own,'pilot',[0 0 260.5+gear+spindle]);
    occurrence(f,'part','planetary_output_flange',own,'flange',[0 0 263+gear+spindle]);
    occurrence(f,'part','output_spindle',old,'load_output',[0 0 269+gear+spindle]);
    fprintf(f,'}\n'); assert(fclose(f)==0);
end

function occurrence(f,kind,part,folder,name,p,flip)
    if nargin<7; flip=false; end
    fprintf(f,'    use %s %s from "%s" as %s {\n',kind,part,folder,name);
    fprintf(f,'        placement = { placement = offset, offset = { translation = [%.6f mm, %.6f mm, %.6f mm]',p);
    if flip
        fprintf(f,', rotation = { rotation = axis_angle, axis = [0, 1, 0], angle = 180 deg }');
    end
    fprintf(f,' } }\n    }\n');
end
