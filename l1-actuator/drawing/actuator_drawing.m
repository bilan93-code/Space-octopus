% L1 joint integration drawing. Generate both A3 vector sheets with RunMat.
% Run in this directory. The PDF and SVG share drawing geometry and lettering.
% Axial brake stations are read from the applied B0 assembly. The board plan
% reads connector/transistor coordinates directly from the unified layout.
brake = fileread('../brake-mechanical/cad/brake_applied.assembly');
layout = fileread('../controller/controller.circuit.layout');
assert(contains(layout,'[[0, 0], [137, 0], [137, 158], [0, 158]]'));
pages = cell(1,2);
for page=1:2
    pages{page}=tempname();
    sf=fopen(sprintf('actuator-sheet-%d.svg',page),'w');
    pf=fopen(pages{page},'w');
    assert(sf>=0 && pf>=0);
    f=[sf,pf];
    fprintf(sf,'<svg xmlns="http://www.w3.org/2000/svg" width="420mm" height="297mm" viewBox="0 0 1120 792"><title>Earth-Moon L1 actuator integration, sheet %d</title>',page);
    fprintf(pf,'q 1.063 0 0 -1.063 0 841.896 cm\n');
    frame(f,page);
    if page==1
        mechanics(f,brake);
    else
        controller(f,layout);
    end
    fprintf(sf,'</svg>');
    fprintf(pf,'Q\n');
    fclose(sf); fclose(pf);
end
write_pdf(pages,'actuator-assembly.pdf');
for i=1:numel(pages)
    delete(pages{i});
end

function frame(f,p)
    rect(f,0,0,1120,792,'white','none',0);
    rect(f,24,20,1072,752,'none','line',1);
    line(f,42,53,1077,53,'line',0.8);
    txt(f,42,42,11,'PROJECT ENGINEERING     /     EARTH-MOON L1 ROBOTIC JOINT','sub',true);
    txt(f,830,42,11,'MECHANICAL + ELECTRICAL INTEGRATION','sub',true);
    if p==1
        txt(f,42,89,29,'Actuator assembly and torque path','ink',true);
        txt(f,43,112,13,'Coaxial section through the joint. Brake shown applied. Reference dimensions in mm.','sub',false);
    else
        txt(f,42,89,29,'Controller, harness and thermal interface','ink',true);
        txt(f,43,112,13,'Top view of the single motor-and-brake PCB. Connector centres and transistor rows follow the unified engineering layout.','sub',false);
    end
    line(f,42,129,1077,129,'line',0.9);
    line(f,42,729,1077,729,'line',0.9);
    txt(f,43,749,12,'L1-JOINT-IA-001','ink',true);
    txt(f,218,749,11,'REV A    /    2026-12-03','sub',false);
    txt(f,451,749,11,'ENGINEERING INTEGRATION    /    GROUND PROTOTYPE','sub',true);
    txt(f,905,749,11,sprintf('A3   /   NTS   /   %d OF 2',p),'sub',true);
end

function mechanics(f,brake)
    txt(f,45,152,11,'A   /   LONGITUDINAL SECTION','sub',true);
    txt(f,688,152,11,'B   /   INTERFACE REGISTER','sub',true);
    line(f,665,144,665,579,'line',0.7);
    % Common scale for component diameter and axial depth. Machine axis is x.
    x=99; y=365; k=2.36;
    zb=0; zm=83; zg=150;
    body=64.38; motorL=44.39; gearL=53;
    dim(f,x+k*zb,x+k*(zb+body),192,'64.38  body');
    dim(f,x+k*zm,x+k*(zm+motorL),192,'44.39 max');
    dim(f,x+k*zg,x+k*(zg+gearL),192,'53  ref.');
    txt(f,103,170,12,'SPRING BRAKE','ink',true);
    txt(f,291,170,12,'FRAMELESS MOTOR','ink',true);
    txt(f,449,170,12,'120:1 REDUCER','ink',true);
    % Solid and schematic part cross-sections taken about the common axis.
    zarm=zpos(brake,'moving_iron'); zdisc=zpos(brake,'disc'); zhub=zpos(brake,'hub');
    zwind=zpos(brake,'winding'); zdiap=zpos(brake,'diaphragm');
    for side=[-1 1]
        % Dashed shaft outlines identify conceptual customer-designed hardware.
        section(f,x,y,k,side,-6,0,65,10,'adapter');
        section(f,x,y,k,side,65,0,zm+motorL,11.5,'adapter');
        section(f,x,y,k,side,zm+4,11.5,zm+39,28.76,'adapter');
        section(f,x,y,k,side,zm+motorL,0,zg+20,7,'adapter');
        % B0 brake, nominal applied geometry, reaction fixed to housing.
        section(f,x,y,k,side,0,24,10,71,'station');
        section(f,x,y,k,side,10,24,40,34,'station');
        section(f,x,y,k,side,10,49,40,55,'station');
        section(f,x,y,k,side,10,55,23.88,71,'station');
        section(f,x,y,k,side,zwind,35.74,zwind+27.36,47.26,'winding');
        section(f,x,y,k,side,zarm,23.5,zarm+10,70.5,'iron');
        section(f,x,y,k,side,50.38,29,52.38,48,'liner');
        section(f,x,y,k,side,zdisc,21.5,zdisc+3,50,'rotor');
        section(f,x,y,k,side,55.38,29,57.38,48,'liner');
        section(f,x,y,k,side,57.38,23.5,64.38,71,'station');
        section(f,x,y,k,side,zhub,10,zhub+17,16,'rotor');
        section(f,x,y,k,side,zhub+17,10,zhub+20,20,'rotor');
        section(f,x,y,k,side,zdiap,13,zdiap+0.40,28,'rotor');
        prevz=24.6; prevr=61;
        for j=1:75
            a=j/75; z=24.6+15*a; r=61+3.3*sin(2*pi*7*a);
            line(f,x+prevz*k,y+side*prevr*k,x+z*k,y+side*r*k,'sub',0.8);
            prevz=z; prevr=r;
        end
        % Motor's published boundary dimensions. Internal radial split symbolic.
        section(f,x,y,k,side,zm,47,zm+motorL,56.15,'winding');
        section(f,x,y,k,side,zm+(motorL-26.3)/2,51,zm+(motorL+26.3)/2,57.52,'station');
        section(f,x,y,k,side,zm+4.5,28.76,zm+4.5+35.36,44,'rotor');
        % Symbolic strain-wave cross section; A and B bound the module.
        section(f,x,y,k,side,zg,55,zg+10,67.5,'station');
        section(f,x,y,k,side,zg+1,49,zg+gearL-4,52,'faintrot');
        section(f,x,y,k,side,zg+gearL-5,20,zg+gearL,52,'faintrot');
        section(f,x,y,k,side,zg+gearL,20,zg+gearL+9,37,'adapter');
        section(f,x,y,k,side,zg+2,7,zg+15,21,'rotor');
        section(f,x,y,k,side,zg+2,36,zg+12,49,'iron');
        section(f,x,y,k,side,zg+3,21,zg+11,36,'rotor');
    end
    % Encoder symbolic, shaft-end and outboard of brake.
    rect(f,x-35,y-10,15,20,'logic','ink',0.8);
    rect(f,x-19,y-5,6,10,'rotor','ink',0.7);
    dash(f,49,y,632,y,'sub',0.7);
    txt(f,46,345,10,'ENC','sub',true);
    % Output bearing race blocks are schematic. The external bearing selection is open.
    for sign=[-1 1]
        ry=y+sign*44*k-9;
        rect(f,573,ry,13,18,'white','sub',0.8);
        line(f,573,ry,586,ry+18,'sub',0.8);line(f,586,ry,573,ry+18,'sub',0.8);
    end
    line(f,578,277,578,316,'sub',1); line(f,578,414,578,453,'sub',1);
    txt(f,595,258,10,'OUTPUT','sub',true);
    txt(f,595,272,10,'FLANGE','sub',true);
    arrow(f,579,365,635,365,'out',2.4);
    txt(f,579,386,12,'220 N m','out',true);
    % Dimension reference from rear mount. Overall measured quote is withheld.
    line(f,x,y+k*71+4,x,551,'line',0.6);
    txt(f,51,551,10,'Z0','sub',true);
    txt(f,145,553,11,'Motor and gear spacing, shaft steps and bearings are schematic.','sub',false);
    legendchip(f,52,566,'station','Fixed iron');legendchip(f,155,566,'winding','Coils');legendchip(f,229,566,'rotor','Rotating parts');legendchip(f,355,566,'adapter','Schematic shaft / adaptor');
    row(f,689,181,'01','Brake on input shaft'); 
    bodytext(f,715,203,{'B0 body OD 142. Six M5 on dia. 130. Rear face Z0.', ...
        'Hub bore dia. 20 H7, 6 mm key. Disc OD 100 x 3.', ...
        'Two optical ports on dia. 126 at 45 and 225 degrees.', ...
        'Allow screw heads to Z -10.62 and probes to Z +73.80.'});
    row(f,689,271,'02','Motor rotor and stator');
    bodytext(f,715,293,{'TBM2G-11526C. Stator OD 114.96 to 115.04.', ...
        'Field mounting dia. 57.52 to 57.55. Field length', ...
        '35.36 +/-0.08. Allow 3.3 beyond A for solder/heat', ...
        'stakes where fitted, plus 0.25 min local clearance.'});
    row(f,689,361,'03','Fixed circular spline / moving flexspline');
    bodytext(f,715,383,{'CSG-40-120-2A-GR. Circular spline datum dia. A', ...
        '135 h6, axial B 53 (+0/-0.6). Standard input bore', ...
        'dia. 14 H7 / 5 mm key. Ground-reference gearset.'});
    row(f,689,451,'04','Shaft, bearings and load');
    bodytext(f,715,473,{'Design the stepped input shaft and rotor carrier for', ...
        'the three different mounting interfaces. Support', ...
        'arm loads with dedicated output bearings. Confirm', ...
        'fits, runout, thrust, preload and encoder alignment.'});
    line(f,43,577,1077,577,'line',0.8);
    txt(f,44,602,12,'TORQUE AND REACTION','ink',true);
    txt(f,44,625,13,'Drive','out',true);
    txt(f,102,625,13,'Motor rotor > input shaft > wave generator > flexspline > output flange. The fixed spline reacts torque into the housing.','ink',false);
    txt(f,44,650,13,'Park','out',true);
    txt(f,102,650,13,'Load back-drives the gear to the brake hub. Clamped rotor transfers torque through both liners to the brake housing and arm base.','ink',false);
    txt(f,44,675,13,'Size','out',true);
    txt(f,102,675,13,'220 N m from zero to 1 rpm. With 120:1 and 0.75 transfer, motor demand is 2.444 N m. Installed brake proof target is 4.889 N m.','ink',false);
    txt(f,44,704,11,'Sources   Kollmorgen TBM2G Selection Guide, p. 50. Harmonic Drive CSG/CSF component set, Fig. 040-1 and Table 041-1. B0 applied assembly.','sub',false);
end

function controller(f,layout)
    txt(f,45,152,11,'C   /   PCB AND SPREADER CONTACTS','sub',true);
    txt(f,542,152,11,'D   /   ACTUATOR AND BENCH CONNECTIONS','sub',true);
    line(f,516,144,516,572,'line',0.7);
    X=86; Y=523; k=2.1;
    % Board from +Z, native x right, y up.
    rect(f,X,Y-158*k,137*k,158*k,'board','ink',1.7);
    pads=[34 138 116 147;64 111 83 123;46 49 107 65];
    for j=1:3
        r=pads(j,:);
        rect(f,X+k*r(1),Y-k*r(4),k*(r(3)-r(1)),k*(r(4)-r(2)),'thermal','heat',0.7);
    end
    for px=[4.5,132.5]
        for py=[4.5,82.5,153.5]
            circ(f,X+k*px,Y-k*py,3.8,'white','ink',1);
        end
    end
    dash(f,X+2,Y-k*78,X+k*137-2,Y-k*78,'line',0.7);
    dim(f,X,X+k*137,175,'137');
    line(f,65,Y,65,Y-158*k,'sub',0.8);
    line(f,59,Y,72,Y,'sub',0.9);line(f,59,Y-158*k,72,Y-158*k,'sub',0.9);
    txt(f,38,Y-78*k,12,'158','sub',true);
    for j=1:6
        [px,py]=foot(layout,sprintf('Q%d',j));
        rect(f,X+k*px-7,Y-k*py-3,14,6,'rotor','ink',0.6);
    end
    line(f,X+k*38,Y-k*157,X+k*111,Y-k*157,'heat',2.4);
    txt(f,396,201,11,'Isolated','heat',true);txt(f,396,216,11,'tab clamp','heat',true);
    line(f,393,208,355,208,'heat',0.8);line(f,355,208,X+k*110,Y-k*157,'heat',0.8);
    % Connector symbols reflect centres only. Shapes are diagrammatic.
    power={'J1','J2','J3','J4','J5'};
    for j=1:numel(power)
        nm=power{j};[px,py]=foot(layout,nm);
        circ(f,X+k*px,Y-k*py,6.3,'white','ink',1.25);
        txt(f,X+k*px+6,Y-k*py+5,9,nm,'ink',true);
    end
    conn={'J6','J7','J8','J9','J10','BR_J1','BR_J2','BR_J3','BR_J4','BR_J5','BR_J6','BR_J7','BR_J8','BR_J9'};
    for j=1:numel(conn)
        nm=conn{j};[px,py]=foot(layout,nm);
        rect(f,X+k*px-3,Y-k*py-3,6,6,'logic','sub',0.65);
    end
    txt(f,115,300,13,'MOTOR DRIVE','sub',true);txt(f,116,317,10,'48 V three-phase bridge','sub',false);
    txt(f,144,447,13,'BRAKE DRIVE','sub',true);txt(f,144,464,10,'24 V spring-release chopper','sub',false);
    txt(f,394,269,11,'A  Shunts','heat',true);line(f,391,265,366,265,'heat',0.7);line(f,366,265,327,Y-k*142,'heat',0.7);
    txt(f,394,306,11,'B  Gate IC','heat',true);line(f,391,301,346,301,'heat',0.7);line(f,346,301,252,Y-k*117,'heat',0.7);
    txt(f,394,403,11,'C  Brake','heat',true);line(f,391,398,335,398,'heat',0.7);line(f,335,398,303,Y-k*57,'heat',0.7);
    txt(f,89,548,11,'(0,0) lower left. Six 3.2 mm openings. Coordinates in mm.','sub',false);
    txt(f,89,566,10,'Hole centres x = 4.5 / 132.5 and y = 4.5 / 82.5 / 153.5.','sub',false);
    row(f,542,179,'01','Motor power and feedback');
    bodytext(f,568,201,{'42-54 V regenerative DC on J1/J2. J3/J4/J5 carry U/V/W.', ...
        'J6 = regulated +12 V. J7 = external MCU, PWM, SPI and sensing.', ...
        'J8 = absolute rotor encoder. J9 = motor temperature. J10 = interlock.'});
    row(f,542,270,'02','Spring brake and travel witnesses');
    bodytext(f,568,292,{'BR_J1 = fused 24 V, BR_J2 = winding, BR_J3 = dump resistors.', ...
        'BR_J4 = DC stop contact, BR_J5 = manual arm, BR_J6 = MCU.', ...
        'BR_J7 = dry contact travel proof A/B. BR_J8 = +12 V gate power.', ...
        'BR_J9 = thermal/stop clear. Prove load transfer at the output.'});
    row(f,542,379,'03','Heat flow and attachment');
    bodytext(f,568,401,{'Winding > mounted stator > housing > regulated baseplate.', ...
        'Brake coil/yoke and fixed gear housing need conduction paths.', ...
        'Power-device tabs > insulated clamp > plate. Isolate each drain', ...
        'tab and mounting screw. Test insulation after assembly.'});
    row(f,542,490,'04','Reference boundary');
    bodytext(f,568,512,{'Plate -20 to +45 C. Motor winding hotspot target <=100 C.', ...
        'At +45 C the baseline model predicts a brake coil at 86.4 C in', ...
        'powered hold and 87.8 C in motion. Verify the improved thermal', ...
        'path keeps it below 85 C before continuous operation.'});
    line(f,43,583,1077,583,'line',0.8);
    txt(f,44,606,12,'PROPOSED INSULATED UNDERSIDE CONTACTS','ink',true);
    txt(f,44,630,12,'A  Shunts','heat',true);txt(f,132,630,12,'x 34-116, y 138-147  |  0.90 W/K','ink',false);
    txt(f,405,630,12,'B  Gate IC','heat',true);txt(f,490,630,12,'x 64-83, y 111-123  |  0.30 W/K','ink',false);
    txt(f,745,630,12,'C  Brake','heat',true);txt(f,817,630,12,'x 46-107, y 49-65  |  0.45 W/K','ink',false);
    txt(f,44,654,12,'Per-region conductance targets from the board heat-spreading model. Verify contact force, tolerances, underside clearance and dielectric withstand.','ink',false);
    txt(f,44,676,12,'Select plate envelope, thickness, coolant/spacecraft interface and structural mounting after coupled thermal and mechanical tests. Board thickness nominal 1.80 mm.','ink',false);
    txt(f,44,704,11,'Sources   Unified controller layout and pin maps. Board spreading analysis. B0 brake optical travel and latch wiring. All interface temperatures refer to measured contact sites.','sub',false);
end

function z=zpos(text,name)
    v=regexp(text,['as ',name,'\s*\{[^\n]*\n[^\n]*translation = \[[-0-9.]+ mm, [-0-9.]+ mm, ([-0-9.]+) mm\]'],'tokens','once');
    assert(~isempty(v));z=str2double(v{1});
end
function [x,y]=foot(text,name)
    v=regexp(text,['footprint ',name,' = \{[^\n]*?at = \[([-0-9.]+), ([-0-9.]+)\]'],'tokens','once');
    assert(~isempty(v));x=str2double(v{1});y=str2double(v{2});
end
function section(f,x,y,k,s,z0,r0,z1,r1,c)
    a=y+k*s*r0;b=y+k*s*r1;
    rect(f,x+k*z0,min(a,b),(z1-z0)*k,abs(b-a),c,'ink',0.55);
end
function legendchip(f,x,y,c,s)
    rect(f,x,y-7,10,7,c,'sub',0.5);txt(f,x+14,y,10,s,'sub',false);
end
function bodytext(f,x,y,parts)
    for i=1:numel(parts)
        txt(f,x,y+17*(i-1),12.8,parts{i},'ink',false);
    end
end
function row(f,x,y,n,s)
    txt(f,x,y,11,n,'out',true);
    txt(f,x+26,y,15,s,'ink',true);
end
function dim(f,a,b,y,s)
    line(f,a,y,b,y,'sub',0.75);line(f,a,y-5,a,y+5,'sub',0.9);line(f,b,y-5,b,y+5,'sub',0.9);
    txt(f,0.5*(a+b)-2.65*length(s),y-6,11,s,'sub',false);
end
function arrow(f,x1,y1,x2,y2,c,w)
    line(f,x1,y1,x2,y2,c,w);a=atan2(y2-y1,x2-x1);
    for sign=[-1,1]
        line(f,x2,y2,x2-8*cos(a+sign*0.52),y2-8*sin(a+sign*0.52),c,w);
    end
end
function dash(f,a,b,c,d,col,w)
    dx=c-a;dy=d-b;l=hypot(dx,dy);n=ceil(l/9);
    for i=1:n
        u=(i-1)*9/l;v=min(1,u+5/l);
        line(f,a+u*dx,b+u*dy,a+v*dx,b+v*dy,col,w);
    end
end
function [svg,pdf]=paint(key)
    c=[255 255 255];
    if strcmp(key,'white');c=[255 255 255];end
    if strcmp(key,'ink');c=[29 46 58];end
    if strcmp(key,'sub');c=[74 93 105];end
    if strcmp(key,'line');c=[174 188 193];end
    if strcmp(key,'station');c=[120 153 165];end
    if strcmp(key,'iron');c=[154 177 186];end
    if strcmp(key,'winding');c=[229 171 105];end
    if strcmp(key,'liner');c=[241 209 151];end
    if strcmp(key,'rotor');c=[176 101 66];end
    if strcmp(key,'faintrot');c=[218 154 119];end
    if strcmp(key,'adapter');c=[228 221 209];end
    if strcmp(key,'logic');c=[155 180 201];end
    if strcmp(key,'board');c=[229 239 234];end
    if strcmp(key,'thermal');c=[230 207 153];end
    if strcmp(key,'heat');c=[121 80 37];end
    if strcmp(key,'out');c=[155 77 44];end
    svg=sprintf('#%02X%02X%02X',c(1),c(2),c(3));
    pdf=sprintf('%.4f %.4f %.4f',c(1)/255,c(2)/255,c(3)/255);
    if strcmp(key,'none');svg='none';end
end
function rect(f,x,y,w,h,fill,stroke,sw)
    [fc,fp]=paint(fill);[sc,sp]=paint(stroke);
    fprintf(f(1),'<rect x="%.3f" y="%.3f" width="%.3f" height="%.3f" fill="%s" stroke="%s" stroke-width="%g"/>',x,y,w,h,fc,sc,sw);
    op='B';if strcmp(fill,'none');op='S';end;if strcmp(stroke,'none');op='f';end
    fprintf(f(2),'%s rg %s RG %.3f w %.3f %.3f %.3f %.3f re %s\n',fp,sp,sw,x,y,w,h,op);
end
function circ(f,x,y,r,fill,stroke,sw)
    [fc,fp]=paint(fill);[sc,sp]=paint(stroke);
    fprintf(f(1),'<circle cx="%.3f" cy="%.3f" r="%.3f" fill="%s" stroke="%s" stroke-width="%g"/>',x,y,r,fc,sc,sw);
    t=r*0.55228475; 
    fprintf(f(2),'%s rg %s RG %.3f w %.3f %.3f m ',fp,sp,sw,x+r,y);
    fprintf(f(2),'%.3f %.3f %.3f %.3f %.3f %.3f c ',x+r,y+t,x+t,y+r,x,y+r);
    fprintf(f(2),'%.3f %.3f %.3f %.3f %.3f %.3f c ',x-t,y+r,x-r,y+t,x-r,y);
    fprintf(f(2),'%.3f %.3f %.3f %.3f %.3f %.3f c ',x-r,y-t,x-t,y-r,x,y-r);
    fprintf(f(2),'%.3f %.3f %.3f %.3f %.3f %.3f c h B\n',x+t,y-r,x+r,y-t,x+r,y);
end
function line(f,x1,y1,x2,y2,c,sw)
    [sc,sp]=paint(c);
    fprintf(f(1),'<path d="M%.3f %.3fL%.3f %.3f" fill="none" stroke="%s" stroke-width="%g"/>',x1,y1,x2,y2,sc,sw);
    fprintf(f(2),'%s RG %.3f w %.3f %.3f m %.3f %.3f l S\n',sp,sw,x1,y1,x2,y2);
end
function txt(f,x,y,sz,s,c,bold)
    [sc,sp]=paint(c); weight='normal';font='F1';
    if bold;weight='bold';font='F2';end
    xml=strrep(strrep(strrep(s,'&','&amp;'),'<','&lt;'),'>','&gt;');
    safe=strrep(strrep(strrep(s,char(92),[char(92),char(92)]),'(',[char(92),'(']),')',[char(92),')']);
    fprintf(f(1),'<text x="%.3f" y="%.3f" fill="%s" font-family="Helvetica,Arial,sans-serif" font-size="%g" font-weight="%s">%s</text>',x,y,sc,sz,weight,xml);
    fprintf(f(2),'%s rg BT /%s %g Tf 1 0 0 -1 %.3f %.3f Tm (%s) Tj ET\n',sp,font,sz,x,y,safe);
end
function write_pdf(pages,filename)
    a=fileread(pages{1});b=fileread(pages{2});
    media='[0 0 1190.56 841.896]';
    pagehdr=['<< /Type /Page /Parent 2 0 R /MediaBox ',media,' /Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> /Contents '];
    obj={ '<< /Type /Catalog /Pages 2 0 R >>', ...
        '<< /Type /Pages /Count 2 /Kids [5 0 R 7 0 R] >>', ...
        '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>', ...
        '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>', ...
        [pagehdr,'6 0 R >>'], ...
        [sprintf('<< /Length %d >>\nstream\n',length(a)),a,'endstream'], ...
        [pagehdr,'8 0 R >>'], ...
        [sprintf('<< /Length %d >>\nstream\n',length(b)),b,'endstream'] };
    f=fopen(filename,'wb');assert(f>=0);fprintf(f,'%%PDF-1.4\n');p=zeros(1,numel(obj));offset=length(sprintf('%%PDF-1.4\n'));
    for n=1:numel(obj)
        p(n)=offset;record=sprintf('%d 0 obj\n%s\nendobj\n',n,obj{n});fprintf(f,'%s',record);offset=offset+length(record);
    end
    xr=offset;fprintf(f,'xref\n0 9\n0000000000 65535 f \n');
    for n=1:numel(p)
        fprintf(f,'%010d 00000 n \n',p(n));
    end
    fprintf(f,'trailer\n<< /Size 9 /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n',xr);fclose(f);
end
