% Capture RunMat circuit measurements, retaining legitimate engineering failures.
keys={'drain_peak','lowgate_max','lowgate_min','offgate_max','offgate_min','on_gate','onstate','rawpeak','csa_peak','sampled_csa','avg_terminal_power'};
files=dir('cases'); n=0; gauge=zeros(3,5);
f=fopen('switch-results.csv','w'); assert(f>=0);
fprintf(f,'case,VDSpeak_V,activeVGSmax_V,activeVGSmin_V,offVGSmax_V,offVGSmin_V,onVGS_V,onVDS_V,raw_shunt_peak_A,CSApeak_V,sampledCSA_V,terminal_uJ,terminal_W_at20k,failed_screens\n');
for j=1:numel(files)
    name=files(j).name;
    if name(1)=='.' || ~files(j).isdir, continue; end
    result=jsondecode(fileread(['cases/' name '/result.json']));
    ms=result.measurements; vals=NaN(1,numel(keys));
    for k=1:numel(ms)
        if iscell(ms), m=ms{k}; else, m=ms(k); end
        ix=find(strcmp(keys,m.name),1);
        if ~isempty(ix), vals(ix)=m.value; end
    end
    assert(all(isfinite(vals)));
    vals(8)=vals(8)/.01; uJ=9.8*vals(11); per_leg=uJ*.02;
    fprintf(f,'%s,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%d\n',name,vals(1:10),uJ,per_leg,result.errors);
    ix=find(strcmp({'static54','mild08','mild08_longpeak'},name),1);
    if ~isempty(ix), gauge(ix,:)=[vals(1),vals(4),vals(5),vals(9),per_leg]; end
    n=n+1;
end
fclose(f); assert(n==48); assert(gauge(1,2)>1.65 && gauge(1,2)<1.70);
assert(all(gauge(:,1)<80));assert(all(gauge(2:3,2)<.5));assert(all(gauge(2:3,3)>-3));
assert(all(gauge(2:3,4)<2.74));assert(gauge(2,5)>1.9*gauge(1,5));
fprintf('%d completed native circuits. Baseline rebound %.4f V; -0.8 V candidate %.4f V, pessimistic high-current %.4f V.\n',n,gauge(1,2),gauge(2,2),gauge(3,2));
