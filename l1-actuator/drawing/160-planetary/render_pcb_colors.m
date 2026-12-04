function colors=render_pcb_colors()
% The native GLB uses material colors; restore the actual PCB part color
% overrides from the source assembly, keyed by its physical reference names.
colors=struct(); part_rgb=struct();
root='electronics/'; assembly=[root 'round_controller.assembly'];
if ~exist(assembly,'file')
    return
end
rows=regexp(fileread(assembly),'use part ([A-Za-z0-9_]+) as ([A-Za-z0-9_]+)','tokens');
digits='0123456789ABCDEF';
for j=1:length(rows)
    row=rows{j}; part=char(row{1}); ref=lower(char(row{2}));
    if ~isfield(part_rgb,part)
        field=regexp(fileread([root part '.part']),'color = "#([A-Fa-f0-9]{6})"','tokens','once');
        if ~isempty(field)
            hex=upper(char(field{1})); rgb=zeros(1,3);
            for k=1:3
                hi=find(digits==hex(2*k-1),1)-1; lo=find(digits==hex(2*k),1)-1;
                rgb(k)=(16*hi+lo)/255;
            end
            part_rgb.(part)=rgb;
        end
    end
    if isfield(part_rgb,part)
        colors.(ref)=part_rgb.(part);
    end
end
end
