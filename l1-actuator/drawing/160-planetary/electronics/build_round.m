% Rebuild the populated integration envelope from the unified controller ECAD.
% The file is run in drawing/160-planetary/electronics. Lengths are millimetres.
layout=fileread('controller.circuit.layout');
assert(contains(layout,'outline = [[69.00000, 0.00000]'));
rows=regexp(layout,'(?m)^\s*footprint ([A-Za-z0-9_]+) = \{ package = "?([^",]+)"?, at = \[([-0-9.]+), ([-0-9.]+)\]([^\n]*)','tokens');
assert(numel(rows)==156);
nl=sprintf('\n'); base=5; bottom=12; top=13.8;
chip='#242D36';metal='#BAC6CC';board='#205C51';brass='#C29E62';blue='#225375';tan='#BFAA88';

allparts={};
centres=[63*cosd((0:60:300)') 63*sind((0:60:300)')];
qxy=[-24 20;-12 20;12 20;24 20;-6 -1;6 -1]; bridge=[-18 20;18 20;0 -1];
mounts='';boss_holes='';
for j=1:6
    mounts=[mounts,circle(sprintf('mount_%d',j),centres(j,1),centres(j,2),1.6)];
    boss_holes=[boss_holes,circle(sprintf('post_%d',j),qxy(j,1),qxy(j,2)+7.5,2.7)];
end
make('round_laminate',[circle('perimeter',0,0,69),mounts,boss_holes],1.8,board);
make('round_plate',[circle('outside',0,0,71),mounts],5,'#A7B7C2');
make('standoff',[circle('outer',0,0,3.8),circle('screw',0,0,1.6)],7,'#B7BEC1');
make('rail_post',circle('outer',0,0,2.3),17,'#A5B5B8');
make('rail',box('plan',-11.35,3.52,11.35,10.0),11.5,'#A5B5B8');
make('tab_dielectric',box('outline',-4.9,0,4.9,0.6),10.5,'#799F9C');
allparts{end+1}=place('round_plate','ground_cold_plate',0,0,0,0,0);
allparts{end+1}=place('round_laminate','board',0,0,bottom,0,0);
for j=1:6
    allparts{end+1}=place('standoff',sprintf('post_%d',j),centres(j,1),centres(j,2),base,0,0);
    allparts{end+1}=place('rail_post',sprintf('thermal_post_%d',j),qxy(j,1),qxy(j,2)+7.5,base,0,0);
end
for j=1:3
    allparts{end+1}=place('rail',sprintf('bridge_clamp_%d',j),bridge(j,1),bridge(j,2),22,0,0);
end
% Distributed isolated contacts under three low-side shunts, driver, brake shunt.
contact_ref={'RS1','RS2','RS3','U1','BR_RS1'};
for j=1:numel(contact_ref)
    rr=regexp(layout,['footprint ',contact_ref{j},' = \{[^\n]*?at = \[([-0-9.]+), ([-0-9.]+)\]'],'tokens','once');
    xx=str2double(rr{1});yy=str2double(rr{2}); w=5;d=7;
    if j==4;w=8;d=8;end
    if j==5;w=7;d=4;end
    shoe=['contact_shoe_',contact_ref{j}];film=['contact_film_',contact_ref{j}];
    make(shoe,centred(w,d),6.5,'#A9B6BF');make(film,centred(w,d),0.5,'#92B1AE');
    allparts{end+1}=place(shoe,shoe,xx,yy,5,0,0);allparts{end+1}=place(film,film,xx,yy,11.5,0,0);
end
% Maximum installed envelopes for the Ø16 x 40 nominal capacitors.
make('cap_sleeve',circle('od',0,0,8.0),39.2,'#304B55');
make('cap_bung',circle('od',0,0,7.3),2,chip);
make('cap_lid',circle('od',0,0,7.85),0.8,metal);
make('terminal',[centred(9,9),circle('m4_thread_envelope',0,0,2)],10.5,'#BBC4C6');
make('fet_mould',box('outline',-5.335,-1.91,5.335,2.92),10.4,chip);
make('fet_tab',[box('outline',-5.10,0,5.10,6.50),circle('mount',0,3.85,1.85)],1.35,metal);
make('fet_pin',centred(0.8,0.5),3.8,metal);
make('mating_pin',centred(0.64,0.64),5.5,brass);
make('kk_contact',centred(1,1),6.5,brass);
make('kk_body',[box('external',-2.1,-3.75,6.06,3.75),box('cavity',-1.45,-2.62,5.41,2.62)],8.5,'#E1DAC5');
make('kk_floor',box('base',-1.45,-2.62,5.41,2.62),2,'#E1DAC5');
% Bodies for resistor/capacitor and IC package groups, all with origin at centre.
proto={'r0805','c0805','r0603','c1210','r2512','smb','qfn','tssop','so8','sot','dip14','dip8','vom','rectifier'};
dims=[2 1.25 .55;2 1.25 1.25;1.6 .8 .45;3.2 2.5 2.5;6.35 3.18 .89;5.6 3.94 2.61;6 6 .8;4.4 4.85 1.2;3.9 4.9 1.6;1.6 2.9 1.1;6.4 18.9 4;6.4 9.8 4;4.6 4.1 2.1;9.5 5.2 5.2];
for j=1:numel(proto)
    color=chip;
    if startsWith(proto{j},'c');color=tan;end
    if strcmp(proto{j},'r2512');color='#959695';end
    make(proto{j},centred(dims(j,1),dims(j,2)),dims(j,3),color);
end
% Headers from the generated circuit footprint library have centred origins;
% brake H2/H3/H9 use the centre of pin 1. Pin order follows the native pads.
heads=[1 2;1 3;1 6;1 9;2 15];
for j=1:size(heads,1)
    nrow=heads(j,1);ncol=heads(j,2);
    make(sprintf('header_%dx%d',nrow,ncol),centred(ncol*2.54,nrow*2.54),2.5,blue);
end
for j=1:numel(rows)
    t=rows{j};ref=char(t{1});pkg=char(t{2});x=str2double(t{3});y=str2double(t{4});rest=char(t{5});
    r=regexp(rest,'rotation = ([-0-9.]+)','tokens','once');a=0;
    if ~isempty(r);a=str2double(r{1});end
    z=top;
    if strcmp(pkg,'RADIAL16_P7_5')
        allparts{end+1}=place('cap_bung',[ref,'_seat'],x,y,top,0,0);
        allparts{end+1}=place('cap_sleeve',ref,x,y,top+2,0,0);
        allparts{end+1}=place('cap_lid',[ref,'_lid'],x,y,top+41.2,0,0);
    elseif strcmp(pkg,'REDCUBE7460307')
        allparts{end+1}=place('terminal',ref,x,y,top,a,0);
    elseif contains(pkg,'TO220')
        assert(a==0);
        allparts{end+1}=place('fet_mould',ref,x,y,top+3.8,0,0);
        allparts{end+1}=place('fet_tab',[ref,'_tab'],x,y+2.92,top+14.2,90,1);
        for n=1:3
            allparts{end+1}=place('fet_pin',sprintf('%s_lead%d',ref,n),x+2.54*(n-2),y,top,0,0);
        end
        if ~startsWith(ref,'BR_')
            allparts{end+1}=place('tab_dielectric',[ref,'_insulator'],x,y+2.92,22.5,0,0);
        end
    elseif strcmp(pkg,'KK2')
        allparts{end+1}=place('kk_body',ref,x,y,z,0,0);
        allparts{end+1}=place('kk_floor',[ref,'_floor'],x,y,z,0,0);
        for n=1:2
            allparts{end+1}=place('kk_contact',sprintf('%s_pin%d',ref,n),x+3.96*(n-1),y,z+2,0,0);
        end
    elseif startsWith(pkg,'H') || startsWith(pkg,'PinHeader')
        if startsWith(pkg,'H')
            nr=1;nc=str2double(pkg(2:end));mx=x+(nc-1)*1.27;my=y;
        else
            v=regexp(pkg,'PinHeader_([0-9]+)x([0-9]+)','tokens','once');
            nr=str2double(v{1});nc=str2double(v{2});mx=x;my=y;assert(a==90);
        end
        allparts{end+1}=place(sprintf('header_%dx%d',nr,nc),ref,mx,my,z,0,0);
        for col=1:nc
            for row=1:nr
                allparts{end+1}=place('mating_pin',sprintf('%s_pin%d',ref,(col-1)*nr+row),mx+(col-(nc+1)/2)*2.54,my+(row-(nr+1)/2)*2.54,z+2.5,0,0);
            end
        end
    else
        kind='';
        if strcmp(pkg,'BR0805') || contains(pkg,'0805')
            kind='r0805';if startsWith(ref,'C') || startsWith(ref,'BR_C');kind='c0805';end
        elseif contains(pkg,'0603');kind='r0603';
        elseif contains(pkg,'1210');kind='c1210';
        elseif contains(pkg,'2512');kind='r2512';
        elseif startsWith(pkg,'SMB');kind='smb';
        elseif startsWith(pkg,'WQFN');kind='qfn';
        elseif startsWith(pkg,'TSSOP');kind='tssop';
        elseif startsWith(pkg,'SOT');kind='sot';
        elseif strcmp(pkg,'SO8');kind='so8';
        elseif strcmp(pkg,'DIP14');kind='dip14';
        elseif strcmp(pkg,'DIP8');kind='dip8';
        elseif strcmp(pkg,'VOM4');kind='vom';
        elseif strcmp(pkg,'DO201');kind='rectifier';
        end
        assert(~isempty(kind));
        if contains(rest,'side = bottom');z=bottom-dims(strcmp(proto,kind),3);end
        allparts{end+1}=place(kind,ref,x,y,z,a,0);
    end
end
out=['runmat 0.7',nl,'std 1',nl,'assembly round_controller {',nl,char(strjoin(allparts,nl)),nl,'}',nl];
f=fopen('round_controller.assembly','w');assert(f>=0);fprintf(f,'%s',out);fclose(f);
fprintf('156 ECAD positions mapped to %d placed mechanical occurrences.\n',numel(allparts));
function sketch=centred(sx,sy)
    sketch=box('outline',-sx/2,-sy/2,sx/2,sy/2);
end
function s=box(id,x0,y0,x1,y1)
    xy=[x0 y0;x1 y0;x1 y1;x0 y1;x0 y0];
    lines=cell(1,4);
    for n=1:4
        lines{n}=sprintf('        %s_%d = line(start = [%.5f mm, %.5f mm], end = [%.5f mm, %.5f mm])\n',id,n,xy(n,1),xy(n,2),xy(n+1,1),xy(n+1,2));
    end
    s=char(strjoin(lines,''));
end
function s=circle(id,x,y,r)
    s=sprintf('        %s = circle(center = [%.5f mm, %.5f mm], radius = %.5f mm)\n',id,x,y,r);
end
function make(name,sketch,h,color)
    f=fopen([name,'.part'],'w');assert(f>=0);
    fprintf(f,'runmat 0.7\nstd 1\npart %s {\n    sketch plan on origin.xy {\n%s    }\n',name,sketch);
    fprintf(f,'    feature body = extrude(profile = sketch.plan, distance = %.6f mm, mode = new)\n',h);
    fprintf(f,'    output %s = { body = feature.body.body, color = "%s" }\n}\n',name,color);fclose(f);
end
function s=place(p,ref,x,y,z,a,axisx)
    axis='0, 0, 1';if axisx;axis='1, 0, 0';end
    rot='';if a~=0;rot=sprintf(', rotation = { rotation = axis_angle, axis = [%s], angle = %.5f deg }',axis,a);end
    s=sprintf('    use part %s as %s {\n        placement = { placement = offset, offset = { translation = [%.5f mm, %.5f mm, %.5f mm]%s } }\n    }',p,ref,x,y,z,rot);
end
