% Mechanical option. Run from this directory. Metal is attached to existing
% plate z5; dielectric z11.5..12 seats on the nominal PCB underside.
refs={'U2','U3','BR_U8','CB1','CB2','CB3'};layout=fileread('../../../electronics/controller.circuit.layout');
for style=1:2
    names={'logic','cap'};w=7;h=7;if style==2;w=12.4;h=9;end
    for z=[.5 6.5]
        suffix='shoe';color='#A9B6BF';if z==.5;suffix='dielectric';color='#93B6A9';end
        name=[names{style},'_',suffix];f=fopen([name,'.part'],'w');
        fprintf(f,'runmat 0.7\nstd 1\npart %s {\n    sketch plan on origin.xy {\n',name);
        x=[-w/2 w/2 w/2 -w/2 -w/2];y=[-h/2 -h/2 h/2 h/2 -h/2];
        for i=1:4
            fprintf(f,'        edge_%d = line(start = [%.4f mm, %.4f mm], end = [%.4f mm, %.4f mm])\n',i,x(i),y(i),x(i+1),y(i+1));
        end
        if style==2
            fprintf(f,'        lead_1 = circle(center = [-3.75 mm, 0 mm], radius = 2.1 mm)\n');
            fprintf(f,'        lead_2 = circle(center = [3.75 mm, 0 mm], radius = 2.1 mm)\n');
        end
        fprintf(f,'    }\n    feature body = extrude(profile = sketch.plan, distance = %.6f mm, mode = new)\n',z);
        fprintf(f,'    output %s = { body = feature.body.body, color = "%s" }\n}\n',name,color);fclose(f);
    end
end
f=fopen('additional_shoes.assembly','w');fprintf(f,'runmat 0.7\nstd 1\nassembly additional_shoes {\n');
for i=1:6
    a=regexp(layout,['footprint ' refs{i} ' = \{[^\n]*?at = \[([^\]]+)\]'],'tokens','once');assert(~isempty(a));
    xy=sscanf(a{1},'%f, %f');style='logic';if i>3;style='cap';end
    for j=[1 2]
        suffix='shoe';z=5;if j==2;suffix='dielectric';z=11.5;end
        fprintf(f,'    use part %s_%s as %s_%s {\n',style,suffix,refs{i},suffix);
        fprintf(f,'        placement = { placement = offset, offset = { translation = [%.4f mm, %.4f mm, %.4f mm] } }\n    }\n',xy(1),xy(2),z);
    end
    fprintf('%s: (%.3f,%.3f) mm\n',refs{i},xy);
end
fprintf(f,'}\n');fclose(f);
f=fopen('board_with_shoes.assembly','w');fprintf(f,'runmat 0.7\nstd 1\nassembly board_with_shoes {\n');
fprintf(f,'    use assembly round_controller from "../../../electronics" as controller {\n        placement = { placement = offset, offset = { translation = [0 mm, 0 mm, 0 mm] } }\n    }\n');
fprintf(f,'    use assembly additional_shoes as thermal_shoes {\n        placement = { placement = offset, offset = { translation = [0 mm, 0 mm, 0 mm] } }\n    }\n}\n');fclose(f);
net=12.4*9-2*pi*2.1^2;
clearance=2.1-hypot(1.2,1.2);
fprintf('Cap new relief Ø4.2 vs 2.4 square extremity, nominal %.3f mm radial metal-to-land corner clearance. Net shoe face %.2f mm2.\n',clearance,net);
assert(net>64 && clearance>.4);
