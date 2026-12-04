% Run in drawing/160/reducer. Sizes from CSG/CSF component catalog, Fig 040-1,
% Tables 041-1, 054-1, 056-1, 057-1. Local input end z=0. Distances mm.
% Internal non-contact shapes, including ellipse sizes, are illustrative.
function f=startpart(name)
    f=fopen([name,'.part'],'w'); assert(f>=0);
    fprintf(f,'runmat 0.7\nstd 1\npart %s {\n',name);
end
function finish(f,name)
    fprintf(f,'    output %s = { body = feature.body.body }\n}\n',name); fclose(f);
end
function key=plane(f,name,z)
    key=['plane.',name];
    fprintf(f,'    feature %s = plane.offset(base = origin.xy, distance = %.6f mm)\n',name,z);
end
function sketch(f,name,base)
    fprintf(f,'    sketch %s on %s {\n',name,base);
end
function circle(f,name,x,y,r)
    fprintf(f,'        %s = circle(center = [%.6f mm, %.6f mm], radius = %.6f mm)\n',name,x,y,r);
end
function ellipse(f,name,a,b)
    fprintf(f,'        %s = ellipse(center = [0 mm, 0 mm], major = %.6f mm, minor = %.6f mm, angle = 0 deg)\n',name,a,b);
end
function holes(f,prefix,n,pcd,d,a0)
    for i=1:n
        a=(a0+360*(i-1)/n)*pi/180;
        circle(f,sprintf('%s%d',prefix,i),pcd/2*cos(a),pcd/2*sin(a),d/2);
    end
end
function strip(f,x1,y1,x2,y2,n)
    fprintf(f,'        k%d = line(start = [%.6f mm, %.6f mm], end = [%.6f mm, %.6f mm])\n',n,x1,y1,x2,y2);
end
function close_extrude(f,name,sk,t,mode)
    fprintf(f,'    }\n    feature %s = extrude(profile = sketch.%s, distance = %.6f mm, mode = %s)\n',name,sk,t,mode);
end
function annulus(f,a,b)
    circle(f,'outer',0,0,a); circle(f,'inner',0,0,b);
end
% Fixed ring placed z2 in assembly, local z=0...17...21. R51.2 land is a
% smooth clearance placeholder for the deformed tooth engagement zone.
f=startpart('circular_spline');
sketch(f,'mount','origin.xy'); annulus(f,67.5,51.2); holes(f,'bolt',16,120,6.6,0);
close_extrude(f,'body','mount',17,'new');
q=plane(f,'mount_shoulder',17); sketch(f,'pilot',q); annulus(f,55,51.2);
close_extrude(f,'output_pilot','pilot',4,'add'); finish(f,'circular_spline');
% Flexspline input lip, compliant cup, diaphragm and output boss. The output
% flange rotates with the flexspline; the mating load-side shaft is external.
f=startpart('flexspline_cup');
sketch(f,'shell','origin.xy'); annulus(f,50.75,49.0);
close_extrude(f,'body','shell',45.5,'new');
q=plane(f,'diaphragm_face',45.5); sketch(f,'diaphragm',q);
annulus(f,50.75,16); holes(f,'output',8,50,11,0); close_extrude(f,'web','diaphragm',1.5,'add');
q=plane(f,'boss_face',47); sketch(f,'boss',q); annulus(f,32,16); holes(f,'output',8,50,11,0);
close_extrude(f,'boss_land','boss',4,'add'); finish(f,'flexspline_cup');
% H1 keyed through-hub; X is measured to the opposite side of the 14 mm
% bore, so the keyway roof is 16.3 - 7 = 9.3 mm from shaft centre.
f=startpart('wave_generator');
sketch(f,'hub','origin.xy'); annulus(f,16,7); close_extrude(f,'body','hub',29.7,'new');
q=plane(f,'cam_face',7); sketch(f,'cam',q); ellipse(f,'outer',44.65,43.25); circle(f,'bore',0,0,7);
close_extrude(f,'elliptic_cam','cam',11,'add');
sketch(f,'keyway','origin.xy'); strip(f,-2.5,5,2.5,5,1); strip(f,2.5,5,2.5,9.3,2);
strip(f,2.5,9.3,-2.5,9.3,3); strip(f,-2.5,9.3,-2.5,5,4);
close_extrude(f,'key_cut','keyway',29.7,'cut'); finish(f,'wave_generator');
% Bearing envelope has a shared boundary with the input cam. The actual
% flexible races and rolling elements and wave-generator Oldham parts are
% integrated by the component supplier.
f=startpart('wave_bearing');
sketch(f,'ring','origin.xy'); ellipse(f,'outer',48.8,47.4); ellipse(f,'inner',44.65,43.25);
close_extrude(f,'body','ring',11,'new'); finish(f,'wave_bearing');
% Buyer clamp ring (Table 054-1). Bounding OD68/t7; inner diameter model
% choice. A simple straight envelope represents the radius-relieved land.
f=startpart('output_clamp_envelope');
sketch(f,'clamp','origin.xy'); annulus(f,34,16.2); holes(f,'bolt',8,50,11,0);
close_extrude(f,'body','clamp',7,'new'); finish(f,'output_clamp_envelope');
% Input references and output limits; exact open face matches supplier's
% installation requirement to place the flexspline lip level with the ring.
fprintf('Generated five component models. Input hub 0–29.7 mm; circular spline 2–23; flexspline 2–53; output clamp 40.5–47.5.\n');
