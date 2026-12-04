% Conservative bounding solids for the corrected fixed interstage sleeves.
% At the location of each stationary web the complete moving diameter and
% installed bearing envelope are bounded by R20 or R22. Elsewhere the
% envelope overbounds every carrier and stage gear at the overlapping Z.
for k=1:2
    if k==1; thick=[5.5 4.5 5]; radius=[67.7 20 67.7];
    else; thick=[7 6 7]; radius=[67.7 22 67.7]; end
    name=sprintf('assembly_contents_%d',k); f=fopen([name,'.part'],'w'); assert(f>=0);
    fprintf(f,'runmat 0.7\nstd 1\npart %s {\n',name); z=0;
    for j=1:3
        if j==1; q='origin.xy'; op='new'; fname='body';
        else
            fprintf(f,'    feature level%d = plane.offset(base = origin.xy, distance = %.6f mm)\n',j,z);
            q=sprintf('plane.level%d',j); op='add'; fname=sprintf('step%d',j);
        end
        fprintf(f,'    sketch cross%d on %s {\n        envelope = circle(center = [0 mm, 0 mm], radius = %.6f mm)\n    }\n',j,q,radius(j));
        fprintf(f,'    feature %s = extrude(profile = sketch.cross%d, distance = %.6f mm, mode = %s)\n',fname,j,thick(j),op);
        z=z+thick(j);
    end
    fprintf(f,'    output %s = { body = feature.body.body }\n}\n',name); fclose(f);
end
