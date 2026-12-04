% Rebuild the 160:1 integration supports and two native assemblies.
% Invoke in drawing/160. All cartesian coordinates and depths are millimetres.
out = 'integration/';
boxpart(out,'fixture_base',[-91 -104 315 -94],319,'Bench fixture plate','6061_aluminum','#A6AFB9');
boxpart(out,'encoder_bracket',[-17 -94 17 -13],3.2,'Encoder support envelope','6061_aluminum','#8A99A8');
boxpart(out,'encoder_head',[-16 -16 16 16],1.6,'AS5047P encoder board envelope','fiberglass','#21665B');
boxpart(out,'encoder_ic',[-2.8 -2.8 2.8 2.8],1.0,'Encoder IC and face','plastic','#172B39');
annulus(out,'angle_magnet',5.50,0,3.0,'Angle magnet envelope','steel','#354657');
% Section-thickness references. The hole directions match the brake shaft.
a=(30:60:330)*pi/180;
bulkhead(out,'brake_mount',74,38,6,[65*cos(a)',65*sin(a)',3.2*ones(6,1)],'Brake reaction mount');
bulkhead(out,'rear_shaft_mount',61,21.10,6,zeros(0,3),'Rear input bearing support');
bulkhead(out,'front_shaft_mount',61,24.10,6,zeros(0,3),'Front input bearing support');
% PCD 120, 16 clearances from the representative reducer installation.
a=(0:15)*2*pi/16;
bulkhead(out,'fixed_spline_mount',75,55.15,5,[60*cos(a)',60*sin(a)',3.3*ones(16,1)],'Fixed spline reaction bracket');
bulkhead(out,'output_mount',69,31.12,8,zeros(0,3),'Output bearing support');
annulus(out,'motor_clamp',64,57.56,6.0,'Isolated split-clamp envelope','6061_aluminum','#677D90');
annulus(out,'rear_input_bearing',21.05,10.05,6,'Rear shaft bearing envelope','steel','#98A8B4');
annulus(out,'front_input_bearing',24.05,12.05,6,'Front shaft bearing envelope','steel','#98A8B4');
annulus(out,'output_bearing',31.05,22.07,8,'Output bearing envelope','steel','#98A8B4');
annulus(out,'rotor_carrier',28.755,12.015,35.36,'Motor rotor carrier concept','titanium','#748CA3');
annulus(out,'output_spindle',22,13.50,23.5,'Hollow output spindle envelope','titanium','#566E83');
annulus(out,'output_pilot',15.96,12.50,2.50,'Output pilot Ø31.92 reference','titanium','#566E83');
a=(0:7)*pi/4;
holes=[25*cos(a)',25*sin(a)',5.10*ones(8,1)];
round_part(out,'output_flange',36,12.5,6.0,holes,'Output adapter concept','titanium','#5E7489');
shaft(out);
saddle(out);
% External bench MCU and dump-resistor envelopes share the fixture drawing.
boxpart(out,'nucleo_board',[103 -89 173 -87.4],82.5,'NUCLEO-G474RE bench module envelope','fiberglass','#277568');
boxpart(out,'nucleo_standoffs',[109 -94 116 -89],7,'Bench module support envelope','6061_aluminum','#7491A2');
boxpart(out,'nucleo_usb',[108 -87.4 121 -81],10,'ST-LINK USB envelope','steel','#70818F');
boxpart(out,'nucleo_soc',[127 -87.4 142 -85.8],15,'STM32G474 package envelope','plastic','#1C3442');
boxpart(out,'dump_body',[196 -91 237 -70],74,'68 ohm RH100 resistor body envelope','6061_aluminum','#B48B41');
boxpart(out,'dump_foot',[191 -94 242 -91],80,'Dump resistor heatsink contact envelope','6061_aluminum','#B68D45');
assembly_file('actuator_160.assembly','actuator_160',false);
assembly_file('actuator_160_exploded.assembly','actuator_160_exploded',true);
fprintf('Wrote 160:1 assembly, exploded presentation state and integration parts.\n');

function f = new_part(out,name)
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

function bulkhead(out,name,w,inner,depth,holes,label)
    f=new_part(out,name);
    top=max(inner+9,35);
    if ~isempty(holes); top=max(top,max(holes(:,2))+max(holes(:,3))+7); end
    fprintf(f,'    sketch profile on origin.xy {\n');
    polygon(f,[-w -94;w -94;w top-9;w-9 top;-w+9 top;-w top-9],'e');
    circ(f,'register',0,0,inner);
    drill(f,holes);
    fprintf(f,'    }\n    feature body = extrude(profile = sketch.profile, distance = %.6f mm, mode = new)\n',depth);
    finish(f,name,label,'6061_aluminum','#A3B4C0');
end

function saddle(out)
    f=new_part(out,'motor_saddle');
    fprintf(f,'    sketch blank on origin.xy {\n');
    polygon(f,[-58 -94;58 -94;58 -37;-58 -37],'b');
    fprintf(f,'    }\n    feature body = extrude(profile = sketch.blank, distance = 6 mm, mode = new)\n    sketch seat on origin.xy {\n');
    circ(f,'clearance',0,0,64.12);
    fprintf(f,'    }\n    feature clear = extrude(profile = sketch.seat, distance = 6 mm, mode = cut)\n');
    finish(f,'motor_saddle','Motor cold saddle envelope','6061_aluminum','#849CAD');
end

function shaft(out)
    f=new_part(out,'stepped_shaft');
    step = [0 4.85 17;17 9.95 87.5;104.5 12.00 55.5;160 6.95 40.3];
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
    finish(f,'stepped_shaft','Stepped input shaft envelope','steel','#526C82');
end

function assembly_file(filename, name, explode)
    f=fopen(filename,'w'); assert(f>0);
    fprintf(f,'runmat 0.7\nstd 1\nassembly %s {\n',name);
    % Coaxial divisions keep the housing feet at the bench base in assembly.
    brake_shift = -48*explode;
    motor_shift = 48*explode;
    gear_shift = 114*explode;
    occurrence(f,'part','fixture_base','integration','frame',[0 0 -86]);
    occurrence(f,'part','encoder_bracket','integration','encoder_support',[0 0 -32.1-82*explode]);
    occurrence(f,'part','encoder_head','integration','encoder',[0 0 -28.9-82*explode]);
    occurrence(f,'part','encoder_ic','integration','encoder_chip',[0 0 -27.3-82*explode]);
    occurrence(f,'part','angle_magnet','integration','angle_magnet',[0 0 -25.5-82*explode]);
    occurrence(f,'part','brake_mount','integration','brake_support',[0 0 -6+brake_shift]);
    occurrence(f,'assembly','brake_applied','../../brake-mechanical/cad','parking_brake',[0 0 brake_shift]);
    occurrence(f,'part','rear_input_bearing','integration','bearing_rear',[0 0 75+brake_shift]);
    occurrence(f,'part','rear_shaft_mount','integration','bearing_rear_support',[0 0 75+brake_shift]);
    occurrence(f,'part','stepped_shaft','integration','input_shaft',[0 0 -22.5],0,89*explode);
    occurrence(f,'part','rotor_carrier','integration','carrier',[-110*explode 0 90+motor_shift],0,46*explode);
    occurrence(f,'assembly','tbm11526c','motor','motor',[0 0 83+motor_shift]);
    occurrence(f,'part','motor_clamp','integration','rear_clamp',[0 0 92+motor_shift]);
    occurrence(f,'part','motor_clamp','integration','front_clamp',[0 0 109+motor_shift]);
    occurrence(f,'part','motor_saddle','integration','rear_saddle',[0 0 92+motor_shift]);
    occurrence(f,'part','motor_saddle','integration','front_saddle',[0 0 109+motor_shift]);
    occurrence(f,'part','front_input_bearing','integration','bearing_front',[0 0 132+motor_shift]);
    occurrence(f,'part','front_shaft_mount','integration','bearing_front_support',[0 0 132+motor_shift]);
    occurrence(f,'assembly','reducer_160','reducer','strain_wave',[0 0 150+gear_shift]);
    occurrence(f,'part','fixed_spline_mount','integration','reaction_mount',[0 0 169+gear_shift]);
    occurrence(f,'part','output_pilot','integration','pilot',[0 0 200.5+gear_shift+36*explode]);
    occurrence(f,'part','output_flange','integration','flange',[0 0 203+gear_shift+36*explode]);
    occurrence(f,'part','output_spindle','integration','load_output',[0 0 209+gear_shift+36*explode]);
    occurrence(f,'part','output_bearing','integration','bearing_output',[0 0 212+gear_shift+36*explode]);
    occurrence(f,'part','output_mount','integration','bearing_output_support',[0 0 212+gear_shift+36*explode]);
    occurrence(f,'assembly','controller_module','controller','controller',[109+34*explode -94+14*explode 181],-90);
    occurrence(f,'part','nucleo_standoffs','integration','logic_support_a',[0 0 -75]);
    occurrence(f,'part','nucleo_standoffs','integration','logic_support_b',[49 0 -75]);
    occurrence(f,'part','nucleo_standoffs','integration','logic_support_c',[0 0 -9]);
    occurrence(f,'part','nucleo_standoffs','integration','logic_support_d',[49 0 -9]);
    occurrence(f,'part','nucleo_board','integration','bench_logic',[0 0 -79]);
    occurrence(f,'part','nucleo_usb','integration','programming_port',[0 0 -76]);
    occurrence(f,'part','nucleo_soc','integration','bench_mcu',[0 0 -31]);
    for j=1:2
        location=[0 0 -78];
        if j==2; location=[58 0 -78]; end
        occurrence(f,'part','dump_foot','integration',['dump_foot_' num2str(j)],location);
        occurrence(f,'part','dump_body','integration',['dump_resistor_' num2str(j)],location+[0 0 3]);
    end
    fprintf(f,'}\n');
    assert(fclose(f)==0);
end

function occurrence(f,kind,part,folder,name,p,rot,extra_y)
    if nargin<7; rot=0; end
    if nargin<8; extra_y=0; end
    p(2)=p(2)+extra_y;
    fprintf(f,'    use %s %s from "%s" as %s {\n',kind,part,folder,name);
    fprintf(f,'        placement = { placement = offset, offset = { translation = [%.6f mm, %.6f mm, %.6f mm]',p);
    if rot~=0
        fprintf(f,', rotation = { rotation = axis_angle, axis = [1, 0, 0], angle = %.6f deg }',rot);
    end
    fprintf(f,' } }\n    }\n');
end
