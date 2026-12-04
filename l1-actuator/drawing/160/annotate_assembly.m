% Construct a self-contained color assembly plate from the exact mesh rendering.
% Invoke in drawing/160 after render_glb.m. Points are top-left image pixels.
raw_length = 1900;
raw_height = 1273;
picture = [24 180 1310];
scale = picture(3)/raw_length;
f=fopen('export/actuator_160_overview.svg','w');
assert(f>0);
fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1818" height="1180" viewBox="0 0 1818 1180">\n');
fprintf(f,'<rect width="1818" height="1180" fill="#ffffff"/>\n');
fprintf(f,'<g font-family="Inter,DejaVu Sans,sans-serif">\n');
fprintf(f,'<text x="54" y="58" font-size="18" font-weight="650" fill="#39556c">EARTH–MOON L1  /  JOINT INTEGRATION</text>\n');
fprintf(f,'<text x="54" y="117" font-size="54" font-weight="700" fill="#132c3d">160:1 actuator assembly</text>\n');
fprintf(f,'<text x="57" y="152" font-size="21" fill="#40596b">Kollmorgen TBM2G-11526C · 220 N&#183;m output target · 0–1 rpm</text>\n');
fprintf(f,'<line x1="54" x2="1764" y1="170" y2="170" stroke="#adbfcc"/>\n');
fprintf(f,'<image x="%.3f" y="%.3f" width="%.3f" height="%.3f" xlink:href="data:image/png;base64,', ...
    picture(1),picture(2),picture(3),raw_height*scale);
file=fopen('export/actuator_160.png','rb');
assert(file>0);
bytes=fread(file,Inf,'*uint8')';
assert(fclose(file)==0);
fprintf(f,'%s"/>\n',encode64(bytes));

% Numeric bubbles are offset from the matching positions on the rendered CAD.
anchors=[408 365;571 494;857 583;1042 638;1258 701;1404 458;831 166];
offsets=[-92 -39;-104 24;-36 -184;26 -165;129 59;114 -53;73 -67];
names={'Magnetic shaft encoder','Spring-applied friction brake','Frameless motor', ...
       '160:1 strain-wave reducer','Hollow output spindle','Motor and brake PCB','Cooling and bench modules'};
details1={'Absolute rotor-angle feedback', ...
          'Six springs apply a two-face brake.', ...
          'TBM2G-11526C with a stepped carrier.', ...
          'CSG-40 reference envelope.', ...
          'Dedicated output bearing support.', ...
          '137 × 158 mm EVT-A power stage.', ...
          'Cold plate and temperature contacts.'};
details2={'Encoder is behind the brake.', ...
          'A 24 V coil releases it for motion.', ...
          'Orange bands mark the stator windings.', ...
          'Ø135 × 53 mm, 160:1 reduction.', ...
          'Nominal flange and spindle assembly.', ...
          'Isolated clamp for the drive MOSFETs.', ...
          'Nucleo and two coil dump resistors.'};
for j=1:size(anchors,1)
    point=picture(1:2)+scale*anchors(j,:);
    label=point+offsets(j,:);
    fprintf(f,'<line x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f" stroke="#f8fbff" stroke-width="4"/>\n',point,label);
    fprintf(f,'<line x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f" stroke="#26495e" stroke-width="1.5"/>\n',point,label);
    fprintf(f,'<circle cx="%.2f" cy="%.2f" r="4" fill="#26495e" stroke="#fff" stroke-width="1.7"/>\n',point);
    bubble(f,label(1),label(2),j,16);
end
fprintf(f,'<line x1="1346" x2="1346" y1="207" y2="1028" stroke="#c6d2dd"/>\n');
fprintf(f,'<text x="1374" y="231" font-size="19" font-weight="700" fill="#39556c">COMPONENTS</text>\n');
for j=1:numel(names)
    y=282+(j-1)*106;
    bubble(f,1389,y-7,j,16);
    fprintf(f,'<text x="1416" y="%d" font-size="20" font-weight="700" fill="#132c3d">%s</text>\n',y,names{j});
    fprintf(f,'<text x="1416" y="%d" font-size="16" fill="#40596b">%s</text>\n',y+26,details1{j});
    fprintf(f,'<text x="1416" y="%d" font-size="16" fill="#40596b">%s</text>\n',y+48,details2{j});
end
fprintf(f,'<line x1="54" x2="1764" y1="1091" y2="1091" stroke="#adbfcc"/>\n');
fprintf(f,'<text x="54" y="1133" font-size="19" font-weight="650" fill="#39556c">3D INTEGRATION DRAWING</text>\n');
fprintf(f,'<text x="1764" y="1133" text-anchor="end" font-size="17" fill="#40596b">Nominal envelopes for fit and discussion · see STEP and A3 sheets for geometry</text>\n');
fprintf(f,'</g></svg>\n');
assert(fclose(f)==0);

function bubble(f,x,y,value,r)
    fprintf(f,'<circle cx="%.2f" cy="%.2f" r="%d" fill="#20495e" stroke="#fff" stroke-width="2"/>\n',x,y,r);
    fprintf(f,'<text x="%.2f" y="%.2f" text-anchor="middle" font-size="17" font-weight="700" fill="#ffffff">%d</text>\n',x,y+6,value);
end

function s=encode64(bytes)
    alphabet='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
    pad=mod(-numel(bytes),3);
    b=reshape(double([bytes zeros(1,pad,'uint8')]),3,[]);
    code=[floor(b(1,:)/4);mod(b(1,:),4)*16+floor(b(2,:)/16); ...
          mod(b(2,:),16)*4+floor(b(3,:)/64);mod(b(3,:),64)]+1;
    s=alphabet(code(:)');
    if pad>0; s=[s(1:end-pad) repmat('=',1,pad)]; end
end
