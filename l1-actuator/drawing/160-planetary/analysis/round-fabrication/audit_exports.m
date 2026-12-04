function audit_exports(board_dir,export_dir)
% From this directory use audit_exports('../../electronics','path/to/review-export').
% A data-consistency check. Release also requires native DRC and engineering review.
layout=fileread(fullfile(board_dir,'controller.circuit.layout'));
sch=fileread(fullfile(board_dir,'controller.circuit'));
ipc=fileread(fullfile(export_dir,'netlist','controller.ipc'));
pos=fileread(fullfile(export_dir,'assembly','controller-pos.csv'));
bom=fileread(fullfile(export_dir,'assembly','controller-bom.csv'));
buy=fileread(fullfile(board_dir,'bom.tsv'));
parts=regexp(sch,'(?s)part "([^"]+)" = \{.*?pins = \[(.*?)\]','tokens');
pin_keys={}; pin_values={};
for k=1:numel(parts)
    spec=parts{k};
    pins=regexp(spec{2},'name = (\w+), pad = "(\w+)"','tokens');
    for j=1:numel(pins)
        p=pins{j}; pin_keys{end+1}=sprintf('%s/%s',spec{1},p{1}); pin_values{end+1}=p{2};
    end
end
refs=regexp(sch,'component (\w+) = \{ part = "([^"]+)"','tokens');
ref_names={}; ref_parts={};
for k=1:numel(refs)
    row=refs{k}; ref_names{end+1}=row{1}; ref_parts{end+1}=row{2};
end
logical={};
nets=regexp(sch,'connect = \[net\.(\w+), ([^\]]+)\]','tokens');
for k=1:numel(nets)
    net=nets{k}; pins=regexp(net{2},'(\w+)\.(\w+)','tokens');
    for j=1:numel(pins)
        p=pins{j}; ix=find(strcmp(ref_names,p{1})); assert(numel(ix)==1);
        ip=find(strcmp(pin_keys,sprintf('%s/%s',ref_parts{ix},p{2}))); assert(numel(ip)==1);
        logical{end+1}=sprintf('%s/%s/%s',p{1},pin_values{ip},net{1});
    end
end
placed=regexp(layout,'(?m)^    footprint (\w+) = \{ package = "?([^", ]+)"?, at = \[([-\d.]+), ([-\d.]+)\]([^\n]+)','tokens');
coords=regexp(pos,'(?m)^([\w]+),[^,]*,([^,]+),([-\d.]+),([-\d.]+),([-\d.]+),(top|bottom)','tokens');
orders=regexp(bom,'(?m)^([\w]+),1,[^,]*,[^,]+,("[^"]+"|[^,]+),[^\n]+','tokens');
names={}; order_names={}; order_mpns={};
for k=1:numel(coords); p=coords{k}; names{end+1}=p{1}; end
for k=1:numel(orders); p=orders{k}; order_names{end+1}=p{1}; order_mpns{end+1}=strrep(p{2},'"',''); end
same_entries(ref_names,names); same_entries(ref_names,order_names);
purchase=regexp(buy,'(?m)^(\w+)\t[^\t\n]+\t([^\t\n]+)\t','tokens');
buy_names={};
for k=1:numel(purchase)
    v=purchase{k};
    if strcmp(v{1},'Reference'); continue; end
    j=find(strcmp(order_names,v{1})); assert(numel(j)==1);
    assert(strcmp(v{2},regexprep(order_mpns{j},'~BR$','')));
    buy_names{end+1}=v{1};
end
same_entries(ref_names,buy_names);
physical={}; via_count=0; max_delta=0; bot=0;
for k=1:numel(placed)
    row=placed{k}; p=coords{find(strcmp(names,row{1}))}; tail=row{5};
    % Native centroid export uses the lower left of the profile bounding box.
    % Both the board and Gerber use the circle centre (0,0).
    max_delta=max(max_delta,max(abs([69+str2double(row{3})-str2double(p{3}),69+str2double(row{4})-str2double(p{4})])));
    ang=regexp(tail,'rotation = ([-\d.]+)','tokens','once'); a=0;
    if ~isempty(ang); a=str2double(ang{1}); end
    assert(abs(mod(a-str2double(p{5})+180,360)-180)<0.001);
    back=contains(tail,'side = bottom'); bot=bot+back;
    assert(back==strcmp(p{6},'bottom') && strcmp(row{2},p{2}));
    ref_ix=find(strcmp(ref_names,row{1})); order_ix=find(strcmp(order_names,row{1}));
    if ~strcmp(ref_parts{ref_ix},order_mpns{order_ix})
        error(sprintf('%s schematic MPN %s differs from export %s',row{1},ref_parts{ref_ix},order_mpns{order_ix}));
    end
    body=regexp(tail,'pads = \{([^}]+)\}','tokens','once');
    maps=regexp(body{1},'"(\w+)" = (\w+)','tokens');
    for j=1:numel(maps)
        m=maps{j}; physical{end+1}=sprintf('%s/%s/%s',row{1},m{1},m{2});
    end
end
assert(numel(placed)==numel(refs) && max_delta<0.00006);
records=regexp(ipc,'(?m)^3\d\d(\w+)\s+(\w+)\s*-([\w]*)\s','tokens');
exported={};
for k=1:numel(records)
    p=records{k};
    if strcmp(p{2},'VIA'); via_count=via_count+1;
    else; exported{end+1}=sprintf('%s/%s/%s',p{2},p{3},p{1}); end
end
same_entries(logical,physical); same_entries(physical,exported);
all_vias=regexp(layout,'(?m)^    via ','match'); assert(via_count==numel(all_vias));
fprintf('Schematic chosen parts and symbol pins, layout pads and IPC-D-356 assignments agree on %d pads, %d references. Via records %d.\n',numel(logical),numel(refs),via_count);
fprintf('Centroid XY = design XY + (69,69) mm. After translation maximum residual %.5f mm; packages, rotations, sides (%d bottom) and native BOM agree.\n',max_delta,bot);
% Parse copper order, exported file function and actual profile loops, including cutouts.
layers={'F','In1','In2','In3','In4','B'};
job=fileread(fullfile(export_dir,'gerber','controller.gbrjob'));
for k=1:6
    base=['controller-' layers{k} '_Cu.gbr']; assert(contains(job,base));
    g=fileread(fullfile(export_dir,'gerber',base));
    assert(contains(g,['TF.FileFunction,Copper,L' num2str(k) ',']) && contains(g,'M02*'));
end
edge=fileread(fullfile(export_dir,'gerber','controller-Edge_Cuts.gbr'));
assert(contains(edge,'%FSLAX46Y46*%') && contains(edge,'%MOMM*%'));
rings=regexp(edge,'(?m)^X(-?\d+)Y(-?\d+)D02\*\n((?:X-?\d+Y-?\d+D01\*\n)+)','tokens');
diam=zeros(1,numel(rings)); edge_error=0;
for k=1:numel(rings)
    a=rings{k}; seq=regexp(a{3},'X(-?\d+)Y(-?\d+)D01','tokens');
    xy=zeros(numel(seq),2);
    for j=1:numel(seq); v=seq{j}; xy(j,:)=[str2double(v{1}),str2double(v{2})]*1e-6; end
    assert(max(abs(xy(end,:)-1e-6*[str2double(a{1}) str2double(a{2})]))<1e-6);
    center=(max(xy)+min(xy))/2;
    r=sqrt(sum((xy-center).^2,2));
    diam(k)=2*max(r); edge_error=max(edge_error,max(r)-min(r));
end
assert(numel(rings)==13 && abs(max(diam)-138)<0.001 && sum(abs(diam-3.2)<0.001)==6 && sum(abs(diam-5.4)<0.001)==6 && edge_error<0.001);
drill=fileread(fullfile(export_dir,'drill','controller-PTH-1-6.drl'));
tag=regexp(drill,'(T\d+)C1\.475','tokens','once'); assert(~isempty(tag));
group=regexp(drill,['(?m)^' char(tag{1}) '\r?\n((?:X[-\d.]+Y[-\d.]+\r?\n)+)'],'tokens','once');
assert(~isempty(group) && numel(regexp(group{1},'X','match'))==40);
fprintf('Six copper layers, 13 closed Gerber profile contours: one 138 mm edge, six 3.2 mm and six 5.4 mm openings; 40 nominal 1.475 mm press-fit PTH drill records.\n');
end

function same_entries(a,b)
assert(numel(a)==numel(b));
for i=1:numel(a)
    assert(sum(strcmp(a,a{i}))==1 && sum(strcmp(b,a{i}))==1);
end
end
