function rgb=render_part_color(name, material)
% Restore native part output colors for the flat occurrence names in this assembly.
persistent carrier_colors tile_colors;
if isempty(carrier_colors)
    carrier_colors=occurrence_colors('../carrier-power/mechanical/','power_tiles');
    tile_colors=occurrence_colors('../carrier-power/mechanical/','gate_tile_assy');
end
segments=strsplit(lower(name),'/'); key=char(segments{end});
if length(segments)>1
    rgb=tile_colors.(key);
else
    rgb=carrier_colors.(key);
end
end

function map=occurrence_colors(directory,assembly)
map=struct(); cached=struct();
pairs=regexp(fileread([directory assembly '.assembly']),'use part ([A-Za-z0-9_]+) as ([A-Za-z0-9_]+)','tokens');
digits='0123456789ABCDEF';
for index=1:length(pairs)
    fields=pairs{index}; part=char(fields{1}); ref=lower(char(fields{2}));
    if ~isfield(cached,part)
        field=regexp(fileread([directory part '.part']),'color\s*=\s*"#([0-9A-Fa-f]{6})"','tokens','once');
        assert(~isempty(field)); hex=upper(char(field{1})); c=zeros(1,3);
        for channel=1:3
            c(channel)=(16*(find(digits==hex(2*channel-1),1)-1)+find(digits==hex(2*channel),1)-1)/255;
        end
        cached.(part)=c;
    end
    map.(ref)=cached.(part);
end
end
