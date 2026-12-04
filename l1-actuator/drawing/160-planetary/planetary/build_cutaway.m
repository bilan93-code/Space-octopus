% Presentation-only sectional state. Remove the +Y half of stationary
% housings. All gear and carrier locations remain in the full bench datum.
function cutpart(name,width)
    src=fileread([name,'.part']); outname=[name,'_section'];
    idx=strfind(src,'    output '); assert(length(idx)==1);
    pre=strrep(src(1:idx-1),['part ' name ' {'],['part ' outname ' {']);
    post=strrep(src(idx:end),['output ' name ' ='],['output ' outname ' =']);
    f=fopen([outname,'.part'],'w'); fprintf(f,'%s',pre);
    fprintf(f,'    sketch service_section on origin.xy {\n');
    xy=[-80 .47; 80 .47; 80 81; -80 81];
    for n=1:4
        m=mod(n,4)+1;
        fprintf(f,'        edge%d = line(start = [%.6f mm, %.6f mm], end = [%.6f mm, %.6f mm])\n',n,xy(n,1),xy(n,2),xy(m,1),xy(m,2));
    end
    fprintf(f,'    }\n    feature inspection_cut = extrude(profile = sketch.service_section, distance = %.6f mm, mode = cut)\n%s',width,post); fclose(f);
end
function puttext(filename,body)
    f=fopen(filename,'w'); assert(f>=0); fprintf(f,'%s',body); fclose(f);
end
w=[12 18 26];
full=strrep(fileread('planetary_160.assembly'),'assembly planetary_160 {','assembly planetary_cutaway {');
for k=1:3
    gear=sprintf('s%d_ring',k); cutpart(gear,w(k));
    stage=sprintf('stage%d_mesh',k); cut=sprintf('stage%d_cut',k);
    text=strrep(fileread([stage '.assembly']),stage,cut);
    text=strrep(text,['use part ' gear ' as'],['use part ' gear '_section as']);
    puttext([cut '.assembly'],text); full=strrep(full,stage,cut);
end
cutpart('interstage_12',15); cutpart('interstage_23',20);
full=strrep(full,'use part interstage_12 as','use part interstage_12_section as');
full=strrep(full,'use part interstage_23 as','use part interstage_23_section as');
puttext('planetary_cutaway.assembly',full);
