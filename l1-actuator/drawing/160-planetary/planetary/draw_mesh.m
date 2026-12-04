% Exact sketch-edge coordinates read from generated native CAD parts, mm.
function path=read_teeth(name)
    f=fopen([name,'.part'],'r'); assert(f>=0); path='';
    while ~feof(f)
        line=fgetl(f);
        if ischar(line)
            t=strtrim(line);
            if startsWith(t,'tooth')
                v=sscanf(t,'tooth%d = line(start = [%f mm, %f mm],');
                if numel(v)==3
                    if v(1)==1; cmd='M'; else; cmd='L'; end
                    path=[path sprintf('%s%.6f %.6f',cmd,v(2),v(3))];
                end
            end
        end
    end
    fclose(f); assert(length(path)>500); path=[path 'Z'];
end
sun=read_teeth('s3_sun'); planet=read_teeth('s3_planet'); ring=read_teeth('s3_ring');
f=fopen('stage3-mesh.svg','w'); assert(f>=0);
fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="760" viewBox="0 0 1280 760"><rect width="1280" height="760" fill="#faf8f3"/><g font-family="Arial,sans-serif" fill="#202c35"><text x="46" y="58" font-size="35" font-weight="bold">Output-stage planetary mesh</text><text x="47" y="92" font-size="19">30-tooth sun, three 66-tooth planets, 162-tooth fixed ring · module 0.80 mm · 20° pressure angle</text>');
fprintf(f,'<defs><g id="mesh" stroke="#283944" stroke-width=".104" stroke-linejoin="round"><path fill="#667d8c" fill-rule="evenodd" d="M75 0A75 75 0 1 1-75 0A75 75 0 1 1 75 0Z%s"/>',ring);
for i=0:7
    a=i*2*pi/8; fprintf(f,'<circle cx="%.5f" cy="%.5f" r="2.75" fill="#faf8f3"/>',71*cos(a),71*sin(a));
end
fprintf(f,'<path d="%s" fill="#cb6945"/>',sun);
for i=0:2
    a=i*2*pi/3; x=38.4*cos(a); y=38.4*sin(a);
    fprintf(f,'<g transform="translate(%.6f %.6f)"><path d="%s" fill="#dfb35f"/><circle r="12" fill="#faf8f3"/></g>',x,y,planet);
end
fprintf(f,'</g><clipPath id="detail"><rect x="800" y="157" width="396" height="246"/></clipPath></defs><g transform="translate(359 405) scale(3.75 -3.75)"><use href="#mesh"/><circle cx="12" cy="0" r="6.8" fill="none" stroke="#a83128" stroke-width=".6"/></g>');
fprintf(f,'<rect x="800" y="157" width="396" height="246" fill="#ede9df"/><g clip-path="url(#detail)"><g transform="translate(660 280) scale(28 -28)"><use href="#mesh"/></g></g><rect x="800" y="157" width="396" height="246" fill="none" stroke="#a83128" stroke-width="2"/><path d="M431 402L713 285H798" fill="none" stroke="#a83128" stroke-width="2"/>');
fprintf(f,'<text x="800" y="442" font-size="20" font-weight="bold">Sun-to-planet engagement</text><text x="800" y="479" font-size="18">The 26 mm face width runs into the page.</text><text x="800" y="510" font-size="18">Planet centres lie on a 76.8 mm pitch circle.</text><text x="800" y="541" font-size="18">The fixed ring carries eight housing holes.</text><text x="800" y="572" font-size="18">The carrier turns once per 6.4 sun turns.</text><text x="800" y="622" font-size="17">Both preceding stages reduce speed by 5:1.</text><text x="800" y="653" font-size="20" font-weight="bold">Overall reduction 160:1</text><text x="46" y="735" font-size="15">Native CAD sketch edges · carrier and bearing hardware removed in this transverse service view · untoleranced prototype geometry</text></g></svg>');
fclose(f);
