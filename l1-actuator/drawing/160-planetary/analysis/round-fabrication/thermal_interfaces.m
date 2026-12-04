% Exact nominal first-order conduction upper/lower bounds from integration CAD.
% Heat passes between the upright drain tab and the vertical film: neither
% mold nor air is treated as copper. All SI calculations via mm conversion.
% Radius of tab screw opening 1.85, centre z31.85. Common film ends at 33.
rad=1.85; upper=33-31.85; clipped=rad^2*acos(upper/rad)-upper*sqrt(rad^2-upper^2);
hole=pi*rad^2-clipped; contact=9.8*(33-28)-hole;
fprintf('Tab-film gross 49.00 mm2, area removed by hole %.3f => effective planar overlap %.3f mm2.\n',hole,contact);
for kfilm=[1 3 6]
    fprintf('Conditional film k=%.1f W/(m K), 0.6mm pad => >=%.3f K/W per tab before contacts.\n',kfilm,600/(kfilm*contact));
end
for kal=[130 167 200]
    A=pi*2.3^2;
    fprintf('Two solid 4.6 mm posts, L17mm, k%.0f: >=%.3f K/W shared per half bridge, one post %.3f.\n',kal,17000/(2*kal*A),17000/(kal*A));
end
for A=[64 35 28]
    fprintf('Underboard A%.0f mm2: 6.5mm Al alloy k167 + 0.5mm dielectric k1/3/6 => %.3f/%.3f/%.3f K/W before PCB and contact.\n',A,(6500/167+500/1)/A,(6500/167+500/3)/A,(6500/167+500/6)/A);
end
