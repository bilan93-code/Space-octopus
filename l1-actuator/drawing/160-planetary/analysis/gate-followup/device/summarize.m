cases={'installed','installed_fine','installed_xfine','installed_low_vto','installed_low_vto_fine','installed_high_vto','installed_long','installed_long_low_vto','installed_slow','installed_vto060','installed_vto030','coupon','coupon_fine','coupon_long_rated','coupon_longweak','coupon_long20','coupon_long20_fine','coupon_long_miller','coupon_long_miller_low_vto','coupon_long_miller_vto030'};
vto=[1.65 1.65 1.65 1 1 2.5 1.65 1 1.65 .6 .3 1.65 1.65 1.65 1.65 1.65 1.65 1.65 1 .3];
n=length(cases);f=fopen('die-pin.csv','w');
fprintf(f,'case,VTO_off_V,timestep_limit_ns,die_max_V,die_min_V,pin_max_V,pin_min_V,active_die_max_V,active_die_min_V,active_pin_max_V,active_pin_min_V,MHI_edge_A,MHI_rising_A,MHI_falling_A,MHI_forward_uJ\n');
for k=1:n
    path=['cases/' cases{k} '/'];r=jsondecode(fileread([path 'result.json']));assert(r.passed && r.errors==0);
    keys={'die_edge_max','die_min','pin_edge_max','pin_min','active_die_max','active_die_min','active_pin_max','active_pin_min','MHI_edge_peak_A','MHI_during_rise_A','MHI_during_fall_A','MHI_mean_forward_W'};
    m=NaN(1,length(keys));
    for q=1:length(keys)
       for j=1:length(r.measurements)
          if strcmp(r.measurements(j).name,keys{q});m(q)=r.measurements(j).value;end
       end
    end
    m(12)=9.8*m(12);
    if strcmp(cases{k},'installed_xfine');step=.5;elseif contains(cases{k},'fine');step=1;else;step=2;end
    fprintf(f,'%s,%.2f,%.1f',cases{k},vto(k),step);fprintf(f,',%.9g',m);fprintf(f,'\n');
end
fclose(f);
