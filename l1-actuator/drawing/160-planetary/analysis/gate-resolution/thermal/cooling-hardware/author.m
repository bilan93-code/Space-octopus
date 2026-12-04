% Native CAD author for one shunt thermal interface, local XY at shunt centre.
% Z=0 is the cold side of the 1.80 mm custom carrier. Positive Z faces leads.
names={'coin_plus','coin_minus','cap_AlN','bond_film','pedestal_Al'};
colors={'#BC713B','#BC713B','#E4DBBE','#AAB7A7','#A7B8BF'};
for i=1:5
 n=names{i};f=fopen([n '.part'],'w');fprintf(f,'runmat 0.7\nstd 1\npart %s {\n',n);
 if i<=2
  sign=3-2*i; % opposite force terminal is centre-inverted
  head=sign*[-1.70 .71;1.70 .71;1.70 2.81;1.235 2.81;1.235 4.655;.035 4.655;.035 2.81;-1.70 2.81];
  st=sign*[.035 1.315;1.235 1.315;1.235 4.655;.035 4.655];
  sketchloop(f,'head','origin.xy',head);fprintf(f,'    feature base = extrude(profile = sketch.head, distance = 0.600 mm, mode = new)\n');
  fprintf(f,'    feature step = plane.offset(base = origin.xy, distance = 0.600 mm)\n');sketchloop(f,'upright','plane.step',st);
  fprintf(f,'    feature stud = extrude(profile = sketch.upright, distance = 1.200 mm, mode = add)\n');body='base';
 else
  hh=[.4 .03 6.5];sketchloop(f,'contact','origin.xy',[-1.70 -1.05;1.70 -1.05;1.70 1.05;-1.70 1.05]);
  fprintf(f,'    feature base = extrude(profile = sketch.contact, distance = %.3f mm, mode = new)\n',hh(i-2));body='base';
 end
 fprintf(f,'    output %s = { body = feature.%s.body, color = "%s" }\n}\n',n,body,colors{i});fclose(f);
end
f=fopen('one_shunt.assembly','w');fprintf(f,'runmat 0.7\nstd 1\nassembly one_shunt {\n');
for k=1:2
 s=3-2*k;y=1.76*s;occ(f,names{k},names{k},0,0);
 occ(f,'bond_film',sprintf('film_board_%d',k),y,-.03);occ(f,'cap_AlN',sprintf('insulator_%d',k),y,-.43);
 occ(f,'bond_film',sprintf('film_plate_%d',k),y,-.46);occ(f,'pedestal_Al',sprintf('pedestal_%d',k),y,-6.96);
end
fprintf(f,'}\n');fclose(f);
function sketchloop(f,n,plane,v)
 fprintf(f,'    sketch %s on %s {\n',n,plane);
 for k=1:size(v,1)
  j=mod(k,size(v,1))+1;fprintf(f,'        e%d = line(start = [%.6f mm, %.6f mm], end = [%.6f mm, %.6f mm])\n',k,v(k,:),v(j,:));
 end
 fprintf(f,'    }\n');
end
function occ(f,p,n,y,z)
 fprintf(f,'    use part %s as %s {\n        placement = { placement = offset, offset = { translation = [0 mm, %.6f mm, %.6f mm] } }\n    }\n',p,n,y,z);
end
