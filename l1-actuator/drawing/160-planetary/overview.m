% Rebuild the review plate from native RunMat CAD renderings.
% The three raster panes preserve the meshes exported by the assembly.
f=fopen('export/actuator_planetary_overview.svg','w');
assert(f>0);
fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1800" height="1120" viewBox="0 0 1800 1120">\n');
fprintf(f,'<rect width="1800" height="1120" fill="#ffffff"/>\n');
fprintf(f,'<g font-family="Inter,DejaVu Sans,sans-serif" fill="#183244">\n');
fprintf(f,'<text x="54" y="58" font-size="18" font-weight="650" fill="#405d6c">EARTH–MOON L1  /  JOINT INTEGRATION</text>\n');
fprintf(f,'<text x="54" y="112" font-size="54" font-weight="700">160:1 planetary actuator</text>\n');
fprintf(f,'<text x="56" y="148" font-size="22" fill="#45606c">Kollmorgen TBM2G-11526C · circular rear controller · 220 N&#183;m output target</text>\n');
rule(f,168);
panel(f,'export/actuator_planetary_exploded.png',54,219,1040,638);
panel(f,'export/actuator_planetary_rear_pcb.png',1132,219,614,289);
panel(f,'export/planetary_stage3.png',1132,620,614,248);
fprintf(f,'<text x="54" y="203" font-size="20" font-weight="700">Axial stack · exploded</text>\n');
fprintf(f,'<text x="1132" y="203" font-size="20" font-weight="700">Rear controller · cover removed</text>\n');
fprintf(f,'<text x="1132" y="541" font-size="18">Ø138 mm circular PCB with 156 placed packages</text>\n');
fprintf(f,'<text x="1132" y="569" font-size="16" fill="#526772">PCB copper routing and fabrication checks are pending.</text>\n');
fprintf(f,'<text x="1132" y="605" font-size="20" font-weight="700">Planetary output stage · fixed ring</text>\n');
fprintf(f,'<text x="1132" y="901" font-size="18">30-tooth sun, three 66-tooth planets, 162-tooth ring</text>\n');
fprintf(f,'<text x="1132" y="929" font-size="16" fill="#526772">Three reductions in series: 5 × 5 × 6.4 = 160</text>\n');
fprintf(f,'<text x="54" y="886" font-size="16" font-weight="700" fill="#526772">REAR</text>\n');
fprintf(f,'<text x="1092" y="886" font-size="16" font-weight="700" text-anchor="end" fill="#526772">OUTPUT</text>\n');
blocks={'Round PCB','Encoder','Spring brake','Frameless motor','Planetary gearbox','Output'};
widths=[166 132 166 171 182 124];
x=54;
for i=1:numel(blocks)
    fprintf(f,'<rect x="%d" y="904" width="%d" height="45" rx="5" fill="#edf3f6"/>\n',x,widths(i));
    fprintf(f,'<text x="%.2f" y="933" text-anchor="middle" font-size="16" font-weight="650">%s</text>\n', ...
        x+widths(i)/2,blocks{i});
    x=x+widths(i)+13;
end
rule(f,1000);
fprintf(f,'<text x="54" y="1043" font-size="18" font-weight="650">3D INTEGRATION DRAWING</text>\n');
fprintf(f,'<text x="54" y="1073" font-size="17" fill="#45606c">Nominal envelopes for fit and discussion. See the STEP and A3 sheets for detail.</text>\n');
fprintf(f,'<text x="1746" y="1043" font-size="18" text-anchor="end" fill="#45606c">Output direction along +Z</text>\n');
fprintf(f,'</g></svg>\n');
assert(fclose(f)==0);

function rule(f,y)
    fprintf(f,'<line x1="54" x2="1746" y1="%d" y2="%d" stroke="#adbfcc"/>\n',y,y);
end

function panel(f,file,x,y,w,h)
    in=fopen(file,'rb'); assert(in>0,file);
    bytes=fread(in,Inf,'*uint8')';
    assert(fclose(in)==0);
    assert(all(bytes(1:8)==uint8([137 80 78 71 13 10 26 10])));
    pow=256.^[3 2 1 0];
    pw=sum(double(bytes(17:20)).*pow);
    ph=sum(double(bytes(21:24)).*pow);
    scale=min(w/pw,h/ph);
    sw=pw*scale; sh=ph*scale;
    fprintf(f,'<rect x="%g" y="%g" width="%g" height="%g" fill="#f7f6f2"/>\n',x,y,w,h);
    fprintf(f,'<image x="%.3f" y="%.3f" width="%.3f" height="%.3f" xlink:href="data:image/png;base64,', ...
        x+(w-sw)/2,y+(h-sh)/2,sw,sh);
    fprintf(f,'%s"/>\n',encode64(bytes));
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
