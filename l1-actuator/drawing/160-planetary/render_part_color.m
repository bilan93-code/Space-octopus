function c=render_part_color(name,material)
% Presentation colors distinguish the three gear parts and the electrical packages.
% The color groups are for identification, independent of final surface finishes.
name=lower(name); m=lower(char(material.name)); rgba=material.pbrMetallicRoughness.baseColorFactor;
c=double(reshape(rgba(1:3),1,3));
if strcmp(name,'sun') || contains(name,'sun_gear') || ~isempty(regexp(name,'[\/_]sun([0-9_\/]|$)','once'))
    c=[0.84 0.62 0.36];
elseif startsWith(name,'planet_') || contains(name,'planet_gear') || ~isempty(regexp(name,'[\/_]planet([0-9_\/]|$)','once'))
    c=[0.76 0.79 0.82];
elseif contains(name,'ring_gear') || ~isempty(regexp(name,'[\/_]ring([0-9_\/]|$)','once'))
    c=[0.34 0.46 0.55];
elseif ~isempty(regexp(name,'(rear_pcb|round_controller|controller|electronics|control_pcb)/','once')) && ~isempty(regexp(name,'/(br_)?(u|q|d|r)[0-9]+$','once'))
    c=[0.185 0.21 0.22];
elseif ~isempty(regexp(name,'(rear_pcb|round_controller|controller|electronics|control_pcb)/','once')) && ~isempty(regexp(name,'/(br_)?(c|cf|cb)[0-9]+$','once'))
    c=[0.64 0.59 0.44];
elseif contains(name,'carrier')
    c=[0.48 0.55 0.61];
elseif contains(name,'winding') || contains(name,'end_turn') || contains(m,'copper')
    c=[0.87 0.52 0.29];
elseif contains(name,'laminate') || contains(name,'substrate') || endsWith(name,'/board') || strcmp(name,'board') || contains(m,'solder mask')
    c=[0.075 0.37 0.28];
elseif contains(name,'connector') || contains(name,'contact_pin') || contains(name,'header_pin') || contains(m,'brass')
    c=[0.80 0.63 0.35];
elseif contains(name,'former') || contains(m,'plastic') || contains(m,'epoxy') || contains(m,'mold') || contains(name,'/ic_') || contains(name,'package')
    c=[0.17 0.21 0.24];
elseif contains(m,'alumin') || contains(name,'shell') || contains(name,'coolplate')
    c=[0.66 0.72 0.76];
elseif contains(name,'brake/stator') || contains(name,'moving_iron') || contains(name,'laminations')
    c=[0.27 0.34 0.39];
elseif contains(name,'shaft') || contains(name,'bearing') || contains(m,'steel') || strcmp(m,'design')
    c=[0.59 0.65 0.70];
end
end
