function s = label75(groups,ids,methods,i)
    names={'operating','layout_grid','component_grid','energy_grid','zero_grid','rail_corner'};
    variations={'trap05','trap2','regularized'};
    s=sprintf('%s/s%03d',names{groups(i)},ids(i));
    if methods(i)>0
        s=[s '@' variations{methods(i)}];
    end
end
