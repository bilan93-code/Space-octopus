% Generate B0 native brake CAD, mm. Run from this folder using RunMat.
% XY is radial, +Z is from stationary back iron toward the reaction plate.
% Material assumptions and manufacturing details are in the mechanical review.
% Both configurations model direct contact at nominal, unworn dimensions.
f=make_part('pot_yoke');
profile(f,'back','origin.xy'); ring(f,71,24); bolt(f,'mount',6,65,30,2.75); bolt(f,'vent',6,61,0,0.9); bolt(f,'lead',2,41.5,15,1.3); bolt(f,'retainer',2,61,15,1.70); finish(f,'back','body',10,'new');
profile(f,'head_bores','origin.xy');bolt(f,'head',2,61,15,3.15);finish(f,'head_bores','recess_bolts',2.8,'cut');
zplane(f,'backtop',10);
profile(f,'inner','plane.backtop'); ring(f,34,24);finish(f,'inner','pole_i',30,'add');
profile(f,'outer','plane.backtop'); ring(f,55,49);finish(f,'outer','pole_o',30,'add');
zplane(f,'poletop',40);profile(f,'stop_seats','plane.poletop');bolt(f,'stop',3,53,60,1.25);finish(f,'stop_seats','socket',-1.20,'cut');
profile(f,'seat_base','plane.backtop');ring(f,71,55);bolt(f,'mount',6,65,30,2.75);bolt(f,'vent',6,61,0,0.9);bolt(f,'retainer',2,61,15,1.70);finish(f,'seat_base','seats',13.88,'add');
zplane(f,'spring_base',23.88);profile(f,'guide_seats','plane.spring_base');bolt(f,'guide',2,61,15,4);finish(f,'guide_seats','pin_bores',-12,'cut');
for i=0:5
    a=2*pi*i/6; x=61*cos(a); y=61*sin(a); nm=sprintf('cup%d',i);
    profile(f,nm,'plane.spring_base');circle(f,'rim',x,y,5.9);circle(f,'bore',x,y,5.2);finish(f,nm,sprintf('seat%d',i),3.0,'add');
end
end_part(f,'pot_yoke');
% Lower half of yoke guide hole leaves a steel floor for a press-fit pin.
for mode=1:2
    moving=(mode==1); if moving, nm='armature'; h=10; else, nm='reaction_plate'; h=7; end
    f=make_part(nm);profile(f,'face','origin.xy');
    if moving, ring(f,70.5,23.5);bolt(f,'mount_clear',6,65,30,4.45);bolt(f,'guide',2,61,15,4.075);
    else, ring(f,71,23.5);bolt(f,'mount',6,65,30,2.75);bolt(f,'optical_port',2,63,45,4.20);end
    % Keeper pilot holes show M2 tapped locations as tap drills. No thread solids.
    bolt(f,'keeper',6,51.8,30,0.8);bolt(f,'liner_key',3,49.10,0,0.80);finish(f,'face','body',h,'new');
    if moving
        zplane(f,'witness_plane',h);profile(f,'witness_rings','plane.witness_plane');
        for j=0:1, ang=(45+180*j)*pi/180; xx=63*cos(ang); yy=63*sin(ang);circle(f,sprintf('mark%d',j),xx,yy,3.40);circle(f,sprintf('land%d',j),xx,yy,2.90);end
        finish(f,'witness_rings','land_marks',-0.04,'cut');
    end
    end_part(f,nm);
end
% Alumina contact annulus carries a flange at its backing face. Retainer ID
% clears the active ceramic OD. The lip sits 0.55 mm below the running face.
for m=1:2
    if m==1, nm='liner_moving';baseOR=49.45;zstep=0.65;rupper=48;
    else,nm='liner_fixed';baseOR=48;zstep=1.35;rupper=49.45;end
    f=make_part(nm);profile(f,'lower','origin.xy');ring(f,baseOR,29);finish(f,'lower','body',zstep,'new');
    zplane(f,'step',zstep);profile(f,'upper','plane.step');ring(f,rupper,29);finish(f,'upper','flange',2-zstep,'add');
    zplane(f,'liner_top',2.1);profile(f,'drive_slots','plane.liner_top');bolt(f,'slot',3,49.10,0,0.95);finish(f,'drive_slots','edge_notches',-2.2,'cut');end_part(f,nm);
    if m==1,nm='keeper_moving';r0=49.65;r1=48.22;zs=0.8;else,nm='keeper_fixed';r0=48.22;r1=49.65;zs=0.65;end
    f=make_part(nm);profile(f,'base','origin.xy');ring(f,54, r0);bolt(f,'screw',6,51.8,30,1.1);finish(f,'base','body',zs,'new');
    zplane(f,'step',zs);profile(f,'lip','plane.step');ring(f,54,r1);bolt(f,'screw',6,51.8,30,1.1);finish(f,'lip','keeper',1.45-zs,'add');
    zplane(f,'keeper_top',1.55);profile(f,'pin_relief','plane.keeper_top');bolt(f,'relief',3,49.10,0,1.05);finish(f,'pin_relief','key_reliefs',-1.65,'cut');end_part(f,nm);
end
% The two flanged mating lands hold the rotating flexure; outer fasteners are
% inside the active track ID. Flexure is riveted from the front of the rotor.
f=make_part('rotor_disc');profile(f,'disc','origin.xy');ring(f,50,21.5);bolt(f,'outer_rivet',6,25.5,30,1.55);finish(f,'disc','body',3,'new');
profile(f,'diaphragm_relief','origin.xy');ring(f,24.10,21.2);finish(f,'diaphragm_relief','clear_web',0.30,'cut');end_part(f,'rotor_disc');
f=make_part('shaft_hub');profile(f,'stem','origin.xy');ring(f,16,10);finish(f,'stem','body',17,'new');
zplane(f,'flangebase',17);profile(f,'rivet_head_relief','plane.flangebase');bolt(f,'pocket',6,17,0,2.65);finish(f,'rivet_head_relief','head_pockets',-1,'cut');
profile(f,'flg','plane.flangebase');ring(f,20,10);bolt(f,'inner_rivet',6,17,0,1.55);finish(f,'flg','flange',3,'add');
zplane(f,'endface',20);profile(f,'web_relief','plane.endface');ring(f,20.1,19.40);finish(f,'web_relief','clear_web',-0.30,'cut');
profile(f,'keyway','plane.endface');rect_loop(f,'ks',-3,8,3,12.8);finish(f,'keyway','keycut',-20,'cut');end_part(f,'shaft_hub');
% The release-state web retains the same shaft mounting plane; its outer
% flange follows the rotor by 0.15 mm. This is a geometric deformation,
% not an elastic solution. The two constant-height ends hold the rivets.
for m=1:2
    if m==1, nm='rotor_flexure'; dz=0; else, nm='rotor_flexure_open'; dz=-0.15; end
    f=make_part(nm);profile(f,'web_profile','origin.zx');
    zz=[0,0,dz,dz,dz+.4,dz+.4,.4,.4,0];rr=[13,19.5,24,28,28,24,19.5,13,13];
    for i=1:8
        fprintf(f,'        w%d = line(start = [%.6f mm, %.6f mm], end = [%.6f mm, %.6f mm])\n',i,zz(i),rr(i),zz(i+1),rr(i+1));
    end
    fprintf(f,'    }\n    feature body = revolve(profile = sketch.web_profile, axis = origin.z, angle = 360 deg)\n');
    zplane(f,'upper',.5);profile(f,'slots','plane.upper');bolt(f,'inner',6,17,0,1.55);bolt(f,'outer',6,25.5,30,1.55);
    for i=0:2
        slot_loop(f,sprintf('in%d',i),20.1,1.0,120*i+4,120*i+94);
        slot_loop(f,sprintf('out%d',i),22.7,1.0,120*i+64,120*i+154);
    end
    finish(f,'slots','cutouts',-1,'cut');end_part(f,nm);
end
f=make_part('diaphragm_rivet');profile(f,'rear_head','origin.xy');circle(f,'head',0,0,2.4);finish(f,'rear_head','body',0.6,'new');
zplane(f,'zstem',0.60);profile(f,'stem','plane.zstem');circle(f,'shank',0,0,1.5);finish(f,'stem','shank',3.4,'add');
zplane(f,'ztail',4.00);profile(f,'front_head','plane.ztail');circle(f,'head',0,0,2.4);finish(f,'front_head','formed_head',0.6,'add');end_part(f,'diaphragm_rivet');
f=make_part('mount_screw_envelope');profile(f,'stem','origin.xy');circle(f,'shank',0,0,2.45);finish(f,'stem','body',75,'new');
zplane(f,'capbase',75);profile(f,'head','plane.capbase');circle(f,'cap',0,0,4.25);finish(f,'head','cap',5,'add');end_part(f,'mount_screw_envelope');
% Magnet is wound and insulated as one annular package; no individual turns.
f=make_part('winding_envelope');profile(f,'section','origin.xy');ring(f,47.26,35.74);finish(f,'section','body',27.36,'new');end_part(f,'winding_envelope');
f=make_part('winding_former');profile(f,'lower','origin.xy');ring(f,48.8,34.2);bolt(f,'lead',2,41.5,15,1.3);finish(f,'lower','body',0.35,'new');
zplane(f,'flange1',0.35);profile(f,'inner_wall','plane.flange1');ring(f,34.55,34.2);finish(f,'inner_wall','barrel',28.5,'add');
zplane(f,'flange2',28.85);profile(f,'upper','plane.flange2');ring(f,48.8,34.2);finish(f,'upper','rim',0.35,'add');end_part(f,'winding_former');
f=make_part('liner_key');profile(f,'pin','origin.xy');circle(f,'shaft',0,0,0.798);finish(f,'pin','body',3.05,'new');end_part(f,'liner_key');
% The optical head bounding solid is an adjustable M8x0.5 sleeve/pigtail
% interface; the face at Z53.80 references the confirmed optical standoff.
f=make_part('probe_carrier');profile(f,'barrel','origin.xy');circle(f,'od',0,0,3.98);finish(f,'barrel','body',20,'new');end_part(f,'probe_carrier');
f=make_part('probe_locknut');profile(f,'nut','origin.xy');radius=12/sqrt(3);
for k=0:5, a=k*pi/3; b=(k+1)*pi/3;fprintf(f,'        side%d = line(start = [%.6f mm, %.6f mm], end = [%.6f mm, %.6f mm])\n',k,radius*cos(a),radius*sin(a),radius*cos(b),radius*sin(b));end
circle(f,'bore',0,0,4);finish(f,'nut','body',3,'new');end_part(f,'probe_locknut');
f=make_part('tie_sleeve');profile(f,'section','origin.xy');ring(f,4.0,2.75);finish(f,'section','body',33.5,'new');end_part(f,'tie_sleeve');
f=make_part('anti_rotation_pin');profile(f,'stem','origin.xy');ring(f,3.998,0.50);finish(f,'stem','body',39.20,'new');
profile(f,'tap_pilot','origin.xy');circle(f,'tap_drill',0,0,1.25);finish(f,'tap_pilot','socket',8,'cut');end_part(f,'anti_rotation_pin');
f=make_part('guide_retention_screw');profile(f,'head','origin.xy');circle(f,'od',0,0,2.85);finish(f,'head','body',2.6,'new');
zplane(f,'shankbase',2.6);profile(f,'shoulder','plane.shankbase');circle(f,'od',0,0,1.48);finish(f,'shoulder','plain_shank',9.08,'add');
zplane(f,'threadbase',11.68);profile(f,'thread','plane.threadbase');circle(f,'root',0,0,1.225);finish(f,'thread','thread_envelope',6.92,'add');end_part(f,'guide_retention_screw');
f=make_part('travel_stop');profile(f,'stop','origin.xy');circle(f,'outside',0,0,1.246);finish(f,'stop','body',1.28,'new');end_part(f,'travel_stop');
% Keepers can take 6 x custom low-profile M2 screws on each face. Use a screw
% shank and a low head envelope. Final locking and head machining open.
f=make_part('keeper_fastener');profile(f,'stem','origin.xy');circle(f,'shaft',0,0,0.79);finish(f,'stem','body',4.45,'new');
zplane(f,'headbase',4.45);profile(f,'head','plane.headbase');circle(f,'headrim',0,0,1.8);finish(f,'head','head_shape',0.50,'add');end_part(f,'keeper_fastener');
f=make_part('keeper_fastener_reverse');profile(f,'head','origin.xy');circle(f,'headrim',0,0,1.8);finish(f,'head','body',0.50,'new');
zplane(f,'headtop',0.50);profile(f,'stem','plane.headtop');circle(f,'shaft',0,0,0.79);finish(f,'stem','shaft',4.45,'add');end_part(f,'keeper_fastener_reverse');
for m=1:2
    if m==1,springName='spring_set'; cellH=16.50; tag='brake_applied'; lift=0;
    else,springName='spring_open';cellH=16.20;tag='brake_released'; lift=.3;end
    make_spring(springName,cellH);
    f=fopen([tag '.assembly'],'w');fprintf(f,'runmat 0.7\nstd 1\nassembly %s {\n',tag);
    occ(f,'pot_yoke','stator',0,0,0);occ(f,'winding_envelope','winding',0,0,11.32);occ(f,'winding_former','former',0,0,10.4);
    occ(f,'shaft_hub','hub',0,0,31.98);occ(f,'rotor_disc','disc',0,0,52.38-lift/2);
    if m==1, web='rotor_flexure'; else, web='rotor_flexure_open';end
    occ(f,web,'diaphragm',0,0,51.98);
    occ(f,'armature','moving_iron',0,0,40.38-lift);occ(f,'liner_moving','moving_pad',0,0,50.38-lift);
    occ(f,'keeper_moving','moving_retainer',0,0,50.38-lift);occ(f,'liner_fixed','fixed_pad',0,0,55.38);
    occ(f,'keeper_fixed','fixed_retainer',0,0,55.93);occ(f,'reaction_plate','front_reaction',0,0,57.38);
    for i=0:5
        a=pi*i/3;occ(f,springName,sprintf('spring%d',i+1),61*cos(a),61*sin(a),23.88);
        occ(f,'diaphragm_rivet',sprintf('riveti%d',i+1),17*cos(a),17*sin(a),48.38);
        a=a+pi/6;occ(f,'diaphragm_rivet',sprintf('riveto%d',i+1),25.5*cos(a),25.5*sin(a),51.38-lift/2);
        occ(f,'mount_screw_envelope',sprintf('mount%d',i+1),65*cos(a),65*sin(a),-10.62);
        occ(f,'tie_sleeve',sprintf('sleeve%d',i+1),65*cos(a),65*sin(a),23.88);
        occ(f,'keeper_fastener',sprintf('moving_screw%d',i+1),51.8*cos(a),51.8*sin(a),47.38-lift);
        occ(f,'keeper_fastener_reverse',sprintf('fixed_screw%d',i+1),51.8*cos(a),51.8*sin(a),55.43);
    end
    for i=0:1
        oa=(45+180*i)*pi/180;ox=63*cos(oa);oy=63*sin(oa);occ(f,'probe_carrier',sprintf('optic%d',i+1),ox,oy,53.8);occ(f,'probe_locknut',sprintf('jam_back%d',i+1),ox,oy,54.38);occ(f,'probe_locknut',sprintf('jam_front%d',i+1),ox,oy,64.38);
    end
    for i=0:1, a=pi*(i+15/180);occ(f,'anti_rotation_pin',sprintf('guide%d',i+1),61*cos(a),61*sin(a),11.88);occ(f,'guide_retention_screw',sprintf('guide_screw%d',i+1),61*cos(a),61*sin(a),0.20);end
    for i=0:2, b=2*pi*i/3;occ(f,'liner_key',sprintf('movekey%d',i+1),49.1*cos(b),49.1*sin(b),47.88-lift);occ(f,'liner_key',sprintf('fixedkey%d',i+1),49.1*cos(b),49.1*sin(b),56.83); a=(2*i+1)*pi/3;occ(f,'travel_stop',sprintf('stop%d',i+1),53*cos(a),53*sin(a),38.8);end
    fprintf(f,'}\n');fclose(f);
end

function f=make_part(n)
f=fopen([n '.part'],'w');fprintf(f,'runmat 0.7\nstd 1\npart %s {\n',n);
end
function profile(f,n,plane)
fprintf(f,'    sketch %s on %s {\n',n,plane);
end
function circle(f,n,x,y,r)
fprintf(f,'        %s = circle(center = [%.6f mm, %.6f mm], radius = %.6f mm)\n',n,x,y,r);
end
function ring(f,outer,inner)
circle(f,'outer',0,0,outer);circle(f,'inner',0,0,inner);
end
function bolt(f,prefix,n,R,phase,r)
for i=0:n-1, a=2*pi*i/n+phase*pi/180;circle(f,sprintf('%s%d',prefix,i+1),R*cos(a),R*sin(a),r);end
end
function zplane(f,name,z)
fprintf(f,'    feature %s = plane.offset(base = origin.xy, distance = %.6f mm)\n',name,z);
end
function finish(f,prof,name,h,mode)
rev='';if h<0,rev=', reverse';end
fprintf(f,'    }\n    feature %s = extrude(profile = sketch.%s, distance = %.6f mm, mode = %s%s)\n',name,prof,abs(h),mode,rev);
end
function end_part(f,name)
fprintf(f,'    output %s = { body = feature.body.body }\n}\n',name);fclose(f);
end
function rect_loop(f,n,x0,y0,x1,y1)
xs=[x0,x1,x1,x0,x0];ys=[y0,y0,y1,y1,y0];
for i=1:4, fprintf(f,'        %s%d = line(start = [%.5f mm, %.5f mm], end = [%.5f mm, %.5f mm])\n',n,i,xs(i),ys(i),xs(i+1),ys(i+1));end
end
function slot_loop(f,prefix,R,w,low,high)
% Oblong arc slot transcribed as a closed, faceted profile. Small segments
% avoid depending on the sketcher's selection of a long or short arc.
angles=linspace(low,high,21)*pi/180;xx=[(R-w/2)*cos(angles),(R+w/2)*cos(fliplr(angles))];yy=[(R-w/2)*sin(angles),(R+w/2)*sin(fliplr(angles))];
xx=[xx,xx(1)];yy=[yy,yy(1)];for j=1:length(xx)-1
fprintf(f,'        %s_%d = line(start = [%.6f mm, %.6f mm], end = [%.6f mm, %.6f mm])\n',prefix,j,xx(j),yy(j),xx(j+1),yy(j+1));end
end
function occ(f,n,ref,x,y,z)
fprintf(f,'    use part %s as %s {\n        placement = { placement = offset, offset = { translation = [%.6f mm, %.6f mm, %.6f mm] } }\n    }\n',n,ref,x,y,z);
end
function make_spring(n,H)
% Loaded pitch wire centreline and normal sections. End grinding is a
% manufacturing process. Sixteen sections per turn define the loft.
f=make_part(n); d=1.8; R=7.8/2; N=7.75; np=round(N*16); pitch=(H-d)/N;
for i=0:np
 a=2*pi*i/16;cen=[R*cos(a),R*sin(a),d/2+pitch*i/16];pt1=cen+[cos(a),sin(a),0];pt2=cen+[sin(a)*pitch/(2*pi*R),-cos(a)*pitch/(2*pi*R),1];
 fprintf(f,'    feature s%d = plane.three_point(a = point(%.5f mm, %.5f mm, %.5f mm), b = point(%.5f mm, %.5f mm, %.5f mm), c = point(%.5f mm, %.5f mm, %.5f mm))\n',i,cen(1),cen(2),cen(3),pt1(1),pt1(2),pt1(3),pt2(1),pt2(2),pt2(3));
 fprintf(f,'    sketch w%d on plane.s%d {\n        p = circle(center = [0 mm, 0 mm], radius = 0.9 mm)\n    }\n',i,i);
end
fprintf(f,'    feature body = loft(profiles = [');for i=0:np,if i>0,fprintf(f,', ');end;fprintf(f,'sketch.w%d',i);end;fprintf(f,'])\n');end_part(f,n);
end
