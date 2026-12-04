function [g,viaG]=route_shoes()
% Proposed routing: count only identified EP/phase-return barrels. Resin
% filling and copper caps have no solid-barrel conductivity credit.
area=[35 35 35 64 28]*1e-6;drill=[.35 .35 .35 .25 0]*.001;
count=[8 8 8 12 0];t=.000025;L=.0018;
copper_area=count.*pi.*((drill/2+t).^2-(drill/2).^2);
viaG=390*copper_area/L;
core=.25*(area-copper_area)/L; % lateral entry/spreading still uncertain
rshoe=(.0065/167+.0005/3)./area;
g=1./(1./(viaG+core)+rshoe+2); % 2 K/W extra contacts per site
end
