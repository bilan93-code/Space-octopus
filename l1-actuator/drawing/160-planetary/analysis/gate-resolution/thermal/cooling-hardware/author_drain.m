% Integrated copper insert inside 1.80mm carrier. Local (0,0) is drain PTH.
f=fopen('drain_insert.part','w');fprintf(f,'runmat 0.7\nstd 1\npart drain_insert {\n');
sk(f,'land','origin.xy',[-4 4;4 4;4 12;-4 12],0);
fprintf(f,'    feature base = extrude(profile = sketch.land, distance = 0.300 mm, mode = new)\n    feature p1 = plane.offset(base = origin.xy, distance = 0.300 mm)\n');
sk(f,'through','plane.p1',[-2.5 5.5;2.5 5.5;2.5 10.5;-2.5 10.5],0);
fprintf(f,'    feature boss = extrude(profile = sketch.through, distance = 0.300 mm, mode = add)\n    feature p2 = plane.offset(base = origin.xy, distance = 0.600 mm)\n');
v=[-.975 -1.30;.975 -1.30;.975 1.30;.80 1.30;.80 2.8;3.5 2.8;3.5 4;4 4;4 12;-4 12;-4 4;-3.5 4;-3.5 2.8;-.80 2.8;-.80 1.30;-.975 1.30];
sk(f,'collector','plane.p2',v,1);
fprintf(f,'    feature head = extrude(profile = sketch.collector, distance = 1.200 mm, mode = add)\n    output drain_insert = {body = feature.base.body,color = "#BC713B"}\n}\n');fclose(f);
function sk(f,n,plane,v,drill)
 fprintf(f,'    sketch %s on %s {\n',n,plane);
 for k=1:size(v,1);j=1+mod(k,size(v,1));fprintf(f,'        a%d = line(start=[%.4f mm, %.4f mm], end=[%.4f mm, %.4f mm])\n',k,v(k,:),v(j,:));end
 if drill;fprintf(f,'        lead = circle(center = [0 mm, 0 mm], radius = 0.70 mm)\n');end
 fprintf(f,'    }\n');
end
