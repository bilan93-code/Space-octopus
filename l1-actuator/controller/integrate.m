% Rebuild the single-laminate controller from the rev A motor and brake blocks.
% Run in this folder. Both blocks retain their own connector designators and
% return domains. The harness bonds supplies at the specified star point.
write_text('land_patterns.circuit',fileread('../pcb/land_patterns.circuit'));
write_text('packages.circuit',fileread('../brake/packages.circuit'));
main_s = fileread('../pcb/drive.circuit');
brake_s = fileread('../brake/brake_driver.circuit');
main_l = fileread('../pcb/drive.circuit.layout');
brake_l = fileread('../brake/brake_driver.circuit.layout');
nl = sprintf('\n');
brake_s = regexprep(brake_s,'\<GND\>', 'GND_BRAKE');
brake_l = regexprep(brake_l,'\<GND\>', 'GND_BRAKE');

% Some identical orderable parts have different pin names and lands in each
% localized library. Keep an alias for the brake pin definition and the exact
% purchase MPN in the consolidated BOM.
parts = regexp(brake_s,'(?m)^    part "([^"]+)"','tokens');
for i = 1:numel(parts)
    id = char(parts{i}{1});
    if contains(main_s,['    part "' id '"'])
        brake_s = strrep(brake_s,['"' id '"'],['"' id '~BR"']);
    end
end
main_parts = strfind(main_s,'    sheet main {');
brake_parts = strfind(brake_s,'    part "');
brake_sheet = strfind(brake_s,'    sheet main {');
assert(numel(main_parts)==1 && numel(brake_sheet)==1 && ~isempty(brake_parts));
brake_decls = brake_s(brake_parts(1):brake_sheet-1);
main_s = strrep(main_s,'circuit drive {','circuit controller {');
main_s = strrep(main_s,'use "./land_patterns.circuit"',sprintf('use "./land_patterns.circuit"\nuse "./packages.circuit"'));
main_s = strrep(main_s,'    sheet main {',[brake_decls '    sheet main {']);
% Both source circuits contain a single flat sheet and finish with its close
% followed by the circuit close. Individual component names are unique.
main_end = regexp(main_s,'\n    \}\s*\}\s*$','start');
brake_end = regexp(brake_s,'\n    \}\s*\}\s*$','start');
assert(numel(main_end)==1 && numel(brake_end)==1);
brake_body = brake_s(brake_sheet+length('    sheet main {'):brake_end-1);
write_text('controller.circuit',[main_s(1:main_end-1),brake_body,nl,'    }',nl,'}',nl]);

% Keep the motor tab heatsink on the outer edge, put brake power below the
% drive. Existing dimensions are in mm. Negotiate tolerances as one stack.
ms = section(main_l,0,78,true);
bs = section(brake_l,13.5,0,false);
header = main_l(1:strfind(main_l,'    outline =')-1);
header = strrep(header,'use circuit drive','use circuit controller');
header = strrep(header,'layout drive {','layout controller {');
bounds = '    outline = [[0, 0], [137, 0], [137, 158], [0, 158]]';
copper_layers = regexp(header,'layer "([^"]+\.Cu)" = \{ kind = copper','tokens');
names = cell(1,numel(copper_layers));
for i = 1:numel(names); names{i} = char(copper_layers{i}{1}); end
mounting = mounting_pair(char(strjoin(names,', ')));
silk = { ...
    '    text "L1 JOINT   ENGINEERING A" = { layer = F.SilkS, at = [34, 77], size = 1.1, thickness = 0.18 }', ...
    '    text "MOTOR DRIVE" = { layer = F.SilkS, at = [92, 80], size = 1.0, thickness = 0.15 }', ...
    '    text "SPRING BRAKE" = { layer = F.SilkS, at = [87, 74], size = 1.0, thickness = 0.15 }', ...
    '    text "J1   BUS +" = { layer = F.SilkS, at = [3, 149.4], size = 1.0, thickness = 0.15 }', ...
    '    text "J2   BUS -" = { layer = F.SilkS, at = [3, 128], size = 1.0, thickness = 0.15 }', ...
    '    text "J3 U" = { layer = F.SilkS, at = [42, 139.3], size = 1.0, thickness = 0.15 }', ...
    '    text "J4 V" = { layer = F.SilkS, at = [68, 139.3], size = 1.0, thickness = 0.15 }', ...
    '    text "J5 W" = { layer = F.SilkS, at = [94, 139.3], size = 1.0, thickness = 0.15 }' };
write_text('controller.circuit.layout',[header,bounds,nl,ms,bs,mounting,char(strjoin(silk,nl)),nl,'}',nl]);
fprintf('Rebuilt the unified schematic and 137 x 158 mm PCB.\n');

function result = section(s,dx,dy,is_main)
    % Local pad, courtyard, paste and drill geometry must retain its datum.
    % Only board-space features move. Sync metadata is recalculated by the
    % stock RunMat checker against the combined circuit.
    nl = sprintf('\n');
    outline_idx = strfind(s,'    outline =');
    assert(numel(outline_idx)==1);
    s = s(outline_idx:end);
    s = regexprep(s,'(?sm)^    sync \{.*?^    \}\r?\n','');
    rows = strsplit(s,nl,'CollapseDelimiters',false);
    out = cell(1,numel(rows)); count = 0;
    for j = 1:numel(rows)
        row = char(rows{j});
        include = ~isempty(strtrim(row)) && ~strcmp(row,'}') && ~startsWith(row,'    outline =');
        if ~is_main && startsWith(row,'    limits ='); include=false; end
        if include
            if ~isempty(regexp(row,'^    (footprint|cutout|keepout|pour|track|via|silk|graphic|text|label|hole)\s','once'))
                row = translate(row,dx,dy);
            end
            count = count+1;
            out{count} = row;
        end
    end
    assert(count > 30);
    result = [char(strjoin(out(1:count),nl)),nl];
end
function row = translate(row,dx,dy)
    [starts,ends,~,~,tokens]=regexp(row,'\[\s*(-?[0-9.]+)\s*,\s*(-?[0-9.]+)\s*\]');
    for k=numel(starts):-1:1
        n=tokens{k};
        x=str2double(n{1})+dx; y=str2double(n{2})+dy;
        row=[row(1:starts(k)-1),sprintf('[%.5f, %.5f]',x,y),row(ends(k)+1:end)];
    end
end
function out = mounting_pair(layers)
    % Additional supports in the unused side margins of the brake area.
    nl=sprintf('\n'); out='';
    for side=[1 2]
        x=4.5+(side-1)*128; y=4.5;
        for radius=[1.6 4.35]
            points=cell(1,48);
            for k=1:48
                a=2*pi*(k-1)/48;
                points{k}=sprintf('[%.5f, %.5f]',x+radius*cos(a),y+radius*sin(a));
            end
            corners=char(strjoin(points,', '));
            if radius<2
                out=[out,'    cutout = [',corners,']',nl];
            else
                out=[out,sprintf('    keepout BR_M3_%d = { layers = [%s], tracks = true, vias = true, pours = true, outline = [',side,layers),corners,'] }',nl];
            end
        end
    end
end
function write_text(name,s)
    f=fopen(name,'w'); assert(f>=0);
    fprintf(f,'%s',s); fclose(f);
end
