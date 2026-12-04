% Native concept components in mm. Run from this directory.
outline=[-68 -5;-58 -5;-45 11;-34 23;-24 26;28 22;38 11;57 -5;68 -5;68 3;38 56;34 59;-34 59;-38 56;-68 3];
cap=[-19 40;18 40;45 22]; mount=[63 0;31.5 54.5596;-31.5 54.5596;-63 0];
f=fopen('deck.part','w');fprintf(f,'runmat 0.7\nstd 1\npart deck {\n    sketch plate on origin.xy {\n');
for j=1:size(outline,1)
    k=mod(j,size(outline,1))+1;fprintf(f,'        edge_%d = line(start = [%.4f mm, %.4f mm], end = [%.4f mm, %.4f mm])\n',j,outline(j,1),outline(j,2),outline(k,1),outline(k,2));
end
for j=1:3; circle_out(f,sprintf('cap_%d',j),cap(j,:),9.5); end
for j=1:4; circle_out(f,sprintf('mount_%d',j),mount(j,:),1.65); end
circle_out(f,'relief_middle',[0,40],7.0);
fprintf(f,'    }\n    feature body = extrude(profile = sketch.plate, distance = 4 mm, mode = new)\n    output deck = { body = feature.body.body, material = "material.6061_aluminum" }\n}\n');fclose(f);
ring_part('pillar',3.8,1.6,36.2,'6061_aluminum'); ring_part('rod',1.48,0,57.4,'stainless_steel'); ring_part('head',2.75,0,3.0,'stainless_steel'); ring_part('nut',3.25,1.5,2.4,'stainless_steel');
ring_part('base_extension',9.40,8.56,6.90,'PEEK'); ring_part('removable_base_stop',9.40,7.50,0.90,'PEEK');
ring_part('lower_sleeve',9.40,8.56,26.50,'PEEK'); ring_part('lower_liner',8.55,8.05,4.50,'PEEK'); ring_part('sleeve_foot',10.4,8.56,1.0,'PEEK'); ring_part('sleeve',9.40,8.56,8.20,'PEEK'); ring_part('lip',9.40,7.25,1.2,'PEEK'); ring_part('fitted_liner',8.55,8.05,5.50,'PEEK'); ring_part('fitted_rim_pad',8.50,7.25,2.0,'PEEK'); ring_part('snap_ring',10.1,9.40,0.65,'PEEK');
f=fopen('restraint_kit.assembly','w');fprintf(f,'runmat 0.7\nstd 1\nassembly restraint_kit {\n'); add(f,'deck','deck',[0 0 50]);
for j=1:4
    add(f,'pillar',sprintf('upper_post_%d',j),[mount(j,:),13.8]); add(f,'rod',sprintf('tie_rod_%d',j),[mount(j,:),0]); add(f,'head',sprintf('underside_head_%d',j),[mount(j,:),-3]); add(f,'nut',sprintf('locking_nut_%d',j),[mount(j,:),54]);
end
for j=1:3
    add(f,'removable_base_stop',sprintf('lower_rim_stop_%d',j),[cap(j,:),14.70]);add(f,'base_extension',sprintf('lower_extension_%d',j),[cap(j,:),15.60]);
    add(f,'lower_sleeve',sprintf('lower_guide_%d',j),[cap(j,:),22.5]);add(f,'lower_liner',sprintf('lower_liner_%d',j),[cap(j,:),23.5]);add(f,'sleeve_foot',sprintf('capture_shoulder_%d',j),[cap(j,:),49]);add(f,'sleeve',sprintf('capture_body_%d',j),[cap(j,:),50]);add(f,'lip',sprintf('rim_stop_%d',j),[cap(j,:),58.20]);add(f,'snap_ring',sprintf('upper_retention_%d',j),[cap(j,:),54]);add(f,'fitted_liner',sprintf('liner_%d',j),[cap(j,:),49]);add(f,'fitted_rim_pad',sprintf('thickness_pad_%d',j),[cap(j,:),56.20]);
end
fprintf(f,'}\n');fclose(f);
area=0; for j=1:size(outline,1);k=mod(j,size(outline,1))+1;area=area+outline(j,1)*outline(k,2)-outline(k,1)*outline(j,2);end
area=abs(area)/2-pi*(3*9.5^2+4*1.65^2+7^2);al=2700e-9;steel=7800e-9;peek=1300e-9;
mp=pi*(3.8^2-1.6^2)*36.2*al; ms=pi*(1.48^2*57.4+2.75^2*3+(3.25^2-1.5^2)*2.4)*steel;
mb=pi*((9.4^2-7.5^2)*.90+(9.4^2-8.56^2)*6.90+(9.4^2-8.56^2)*26.5+(8.55^2-8.05^2)*4.5+(10.4^2-8.56^2)*1+(9.4^2-8.56^2)*8.2+(9.4^2-7.25^2)*1.2+(10.1^2-9.4^2)*.65+(8.55^2-8.05^2)*5.50+(8.5^2-7.25^2)*2.0)*peek;
fprintf('Deck net area %.1f mm2, deck %.2f g, four pillars %.2f g, fastener envelopes %.2f g, captures %.2f g, total %.2f g.\n',area,1000*area*4*al,4000*mp,4000*ms,3000*mb,1000*(area*4*al+4*mp+4*ms+3*mb));
function circle_out(f,name,xy,r)
 fprintf(f,'        %s = circle(center = [%.5f mm, %.5f mm], radius = %.5f mm)\n',name,xy(1),xy(2),r);
end
function ring_part(name,ro,ri,h,mat)
 f=fopen([name '.part'],'w');fprintf(f,'runmat 0.7\nstd 1\npart %s {\n    sketch plan on origin.xy {\n',name);circle_out(f,'outer',[0 0],ro);if ri>0;circle_out(f,'inner',[0 0],ri);end
 fprintf(f,'    }\n    feature body = extrude(profile = sketch.plan, distance = %.6f mm, mode = new)\n    output %s = { body = feature.body.body, material = "material.%s" }\n}\n',h,name,mat);fclose(f);
end
function add(f,part,ref,xyz)
 fprintf(f,'    use part %s as %s {\n        placement = { placement = offset, offset = { translation = [%.6f mm, %.6f mm, %.6f mm] } }\n    }\n',part,ref,xyz(1),xyz(2),xyz(3));
end
