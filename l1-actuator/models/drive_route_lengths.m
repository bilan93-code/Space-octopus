% From the project root: runmat --offline models/drive_route_lengths.m
% Count the native layout's segment centerlines. Branched nets include all
% branches. Vertical via length, pad metal and package bond wires are excluded.
layout_path = 'pcb/drive.circuit.layout';
if exist(layout_path, 'file') ~= 2
    layout_path = '../pcb/drive.circuit.layout';
end
net_names = {'DRV_UH','DRV_UL','DRV_VH','DRV_VL','DRV_WH','DRV_WL', ...
             'G_UH','G_UL','G_VH','G_VL','G_WH','G_WL', ...
             'KS_U_P','KS_U_N','KS_V_P','KS_V_N','KS_W_P','KS_W_N'};
length_mm = zeros(size(net_names));
tracks = zeros(size(net_names));
vias = zeros(size(net_names));
lines = splitlines(string(fileread(layout_path)));
for row = 1:numel(lines)
    line = char(strip(lines(row)));
    if strncmp(line, 'track ', 6) || strncmp(line, 'via ', 4)
        for n = 1:numel(net_names)
            track_prefix = ['track ' net_names{n} ' ='];
            via_prefix = ['via ' net_names{n} ' ='];
            if strncmp(line, track_prefix, length(track_prefix))
                from = strfind(line, 'from = [');
                to = strfind(line, 'to = [');
                start_xy = sscanf(line(from + 8:end), '%f, %f');
                end_xy = sscanf(line(to + 6:end), '%f, %f');
                assert(numel(start_xy) == 2 && numel(end_xy) == 2)
                length_mm(n) = length_mm(n) + norm(end_xy - start_xy);
                tracks(n) = tracks(n) + 1;
            elseif strncmp(line, via_prefix, length(via_prefix))
                vias(n) = vias(n) + 1;
            end
        end
    end
end
assert(all(tracks > 0))
fprintf('Net           copper mm   segments   vias\n')
for n = 1:numel(net_names)
    fprintf('%-10s %12.2f %10d %6d\n', net_names{n}, length_mm(n), tracks(n), vias(n))
end
