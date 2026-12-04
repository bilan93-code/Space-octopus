% Opposed sleeve/face-pad set around two EXISTING Ø5.4 mm thermal-post clearances.
% Each tube surrounds the existing Ø4.6 mm post; XY slip controls differ from Z support.
guide('guide_lower',6.9); guide('guide_upper',8.1); guide('guide_face',0.10);
f=fopen('guide_kit.assembly','w');fprintf(f,'runmat 0.7\nstd 1\nassembly guide_kit {\n');
for j=1:2
 x=(2*j-3)*6; inst(f,'guide_lower',sprintf('lower_%d',j),x,5); inst(f,'guide_face',sprintf('lower_face_%d',j),x,11.9); inst(f,'guide_face',sprintf('upper_face_%d',j),x,13.8); inst(f,'guide_upper',sprintf('upper_%d',j),x,13.9);
end
fprintf(f,'}\n');fclose(f);
f=fopen('guide_all.assembly','w');fprintf(f,'runmat 0.7\nstd 1\nassembly guide_all {\n');
xy=[-24 27.5;-12 27.5;12 27.5;24 27.5;-6 6.5;6 6.5];
for j=1:6
 x=xy(j,1);y=xy(j,2); set_at(f,'guide_lower',sprintf('lower_%d',j),x,y,5); set_at(f,'guide_face',sprintf('lower_face_%d',j),x,y,11.9);set_at(f,'guide_face',sprintf('upper_face_%d',j),x,y,13.8);set_at(f,'guide_upper',sprintf('upper_%d',j),x,y,13.9);
end
fprintf(f,'}\n');fclose(f);
s=fileread('round_restrained.assembly');s=strrep(s,'assembly round_restrained {','assembly round_guided {');s=strrep(s,'    use assembly restraint_kit as restraint','    use assembly restraint_kit as restraint\n    use assembly guide_kit as guides');s=strrep(s,'\n',sprintf('\n'));f=fopen('round_guided.assembly','w');fprintf(f,'%s',s);fclose(f);
s=fileread('rear_restrained.assembly');s=strrep(s,'rear_restrained {','rear_guided {');s=strrep(s,'use assembly round_restrained','use assembly round_guided');f=fopen('rear_guided.assembly','w');fprintf(f,'%s',s);fclose(f);
s=fileread('round_guided.assembly');s=strrep(s,'assembly round_guided','assembly round_supported');s=strrep(s,'guide_kit as guides','guide_all as guides');f=fopen('round_supported.assembly','w');fprintf(f,'%s',s);fclose(f);
s=fileread('rear_guided.assembly');s=strrep(s,'rear_guided {','rear_supported {');s=strrep(s,'use assembly round_guided','use assembly round_supported');f=fopen('rear_supported.assembly','w');fprintf(f,'%s',s);fclose(f);
function set_at(f,p,n,x,y,z)
 fprintf(f,'    use part %s as %s { placement = { placement = offset, offset = { translation = [%.2f mm, %.2f mm, %.5f mm] } } }\n',p,n,x,y,z);
end
function guide(name,h)
 if strcmp(name,'guide_face'); style='color = "#B99D69"'; else; style='material = "material.PEEK"';end
 f=fopen([name '.part'],'w'); fprintf(f,'runmat 0.7\nstd 1\npart %s {\n    sketch plan on origin.xy {\n        outer = circle(center = [0 mm, 0 mm], radius = 3.0 mm)\n        inner = circle(center = [0 mm, 0 mm], radius = 2.45 mm)\n    }\n    feature body = extrude(profile = sketch.plan, distance = %.6f mm, mode = new)\n    output %s = { body = feature.body.body, %s }\n}\n',name,h,name,style);fclose(f);
end
function inst(f,p,n,x,z)
 fprintf(f,'    use part %s as %s { placement = { placement = offset, offset = { translation = [%.2f mm, 6.50 mm, %.5f mm] } } }\n',p,n,x,z);
end
