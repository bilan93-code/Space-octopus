% Run in drawing/160 after native glTF export. Adds viewer colors only.
% The binary geometry chunk and all accessor, transform and scene values
% remain byte-for-byte unchanged.
color_glb('export/actuator_160.glb','export/actuator_160_color.glb');
color_glb('export/actuator_160_exploded.glb','export/actuator_160_exploded_color.glb');

function color_glb(source,target)
    f=fopen(source,'rb'); assert(f>0,source);
    header=fread(f,3,'uint32')';
    chunk=fread(f,2,'uint32')';
    assert(isequal(header(1:2),[1179937895 2]) && chunk(2)==1313821514);
    description=char(fread(f,chunk(1),'*uint8')');
    remainder=fread(f,Inf,'*uint8');
    assert(fclose(f)==0);
    data=jsondecode(description);
    [locations,ends]=regexp(description,'"material":[0-9]+','start','end');
    assert(numel(locations)==numel(data.meshes) && numel(data.meshes)==numel(data.nodes));
    [palette,labels]=appearance();
    cursor=1;
    segments=cell(1,2*numel(locations)+1);
    for j=1:numel(locations)
        assert(numel(data.meshes(j).primitives)==1 && data.nodes(j).mesh==j-1);
        assert(strcmp(data.meshes(j).name,data.nodes(j).name));
        entry=color_for(char(data.meshes(j).name));
        segments{2*j-1}=description(cursor:locations(j)-1);
        segments{2*j}=sprintf('"material":%d',numel(data.materials)+entry-1);
        cursor=ends(j)+1;
    end
    segments{end}=description(cursor:end);
    revised=[segments{:}];
    close=strfind(revised,'],"meshes":');
    assert(numel(close)==1 && ~isempty(strfind(revised(1:close),'"materials":[')));
    additions=cell(1,size(palette,1));
    for j=1:size(palette,1)
        additions{j}=sprintf([',{"name":"%s","pbrMetallicRoughness":{' ...
            '"baseColorFactor":[%.5f,%.5f,%.5f,1],"metallicFactor":%.4f,"roughnessFactor":%.4f}}'], ...
            labels{j},palette(j,:));
    end
    revised=[revised(1:close-1) additions{:} strip(revised(close:end),'right')];
    revised=[revised repmat(' ',1,mod(-length(revised),4))];
    final=jsondecode(revised);
    assert(numel(final.materials)==numel(data.materials)+size(palette,1));
    assert(numel(final.meshes)==numel(data.meshes));
    f=fopen(target,'wb'); assert(f>0,target);
    fwrite(f,[header(1:2),20+length(revised)+numel(remainder),length(revised),chunk(2)],'uint32');
    fwrite(f,uint8(revised),'uint8');
    fwrite(f,remainder,'uint8');
    assert(fclose(f)==0);
    fprintf('%s: %d occurrences, %d added colors.\n',target,numel(data.meshes),size(palette,1));
end

function [p,names]=appearance()
    names={'Plate aluminum','Brake iron','Winding copper','Friction ceramic', ...
           'Fastener steel','Motor laminations','Shaft steel','Fixed reducer spline', ...
           'Output flexspline','PCB solder mask','Molded packages','Connector brass', ...
           'Aluminum capacitor','Thermal interface','Dump resistor housing','Machined supports'};
    % Linear RGB then metallic and roughness. Colors identify display groups.
    p=[0.35 0.41 0.48 0.32 0.71;
       0.19 0.29 0.36 0.30 0.52;
       0.68 0.28 0.11 0.30 0.54;
       0.68 0.62 0.49 0.02 0.70;
       0.65 0.70 0.75 0.50 0.48;
       0.11 0.18 0.24 0.32 0.60;
       0.19 0.27 0.34 0.41 0.42;
       0.28 0.42 0.48 0.32 0.56;
       0.45 0.56 0.64 0.48 0.42;
       0.03 0.24 0.18 0.01 0.59;
       0.04 0.065 0.09 0.02 0.62;
       0.62 0.42 0.16 0.42 0.45;
       0.32 0.49 0.56 0.26 0.46;
       0.65 0.71 0.56 0.04 0.62;
       0.70 0.38 0.10 0.26 0.56;
       0.50 0.58 0.64 0.32 0.56];
end

function index=color_for(name)
    index=16;
    if strcmp(name,'frame'); index=1; return; end
    if strncmp(name,'parking_brake/',14)
        item=name(15:end);
        index=5;
        if any(strcmp(item,{'stator','moving_iron','front_reaction'})); index=2; end
        if strcmp(item,'winding'); index=3; end
        if any(strcmp(item,{'moving_pad','fixed_pad'})); index=4; end
        if strcmp(item,'former'); index=11; end
        return
    end
    if strncmp(name,'motor/',6)
        index=6;
        if contains(name,'winding'); index=3; end
        if contains(name,'termination'); index=10; end
        if contains(name,'rotating'); index=7; end
        return
    end
    if strncmp(name,'strain_wave/',12)
        index=9;
        if endsWith(name,'fixed_ring'); index=8; end
        if contains(name,'input_hub'); index=7; end
        return
    end
    if strncmp(name,'controller/',11)
        item=name(12:end);
        index=11;
        if strcmp(item,'board'); index=10; return; end
        if strcmp(item,'ground_cold_plate'); index=1; return; end
        if ~isempty(regexp(item,'^J[1-5]$|_pin[0-9]+$','once')); index=12; return; end
        if ~isempty(regexp(item,'^CB[1-3]$','once')); index=13; return; end
        if contains(item,'_lid') || contains(item,'_tab') || strncmp(item,'post_',5) || contains(item,'clamp')
            index=5;
        end
        if strncmp(item,'film_',5) || strncmp(item,'shoe_',5); index=14; end
        if ~isempty(regexp(item,'^(BR_)?C[F0-9]','once')) && index==11; index=14; end
        return
    end
    if any(strcmp(name,{'encoder','bench_logic'})); index=10; end
    if any(strcmp(name,{'encoder_chip','bench_mcu'})); index=11; end
    if any(strcmp(name,{'input_shaft','angle_magnet','carrier','pilot','flange','load_output'})); index=7; end
    if strncmp(name,'dump_',5); index=15; end
end
