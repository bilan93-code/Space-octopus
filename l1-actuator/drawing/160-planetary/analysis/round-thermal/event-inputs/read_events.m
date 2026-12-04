% Pull switching energy from 21 solved native circuits; exclude 6 us on-time.
current=[.01 2.858 5.716 8.574 11.432 15.589 16.971];drivers={'static54','slow','mild08','coupon15'};
data=zeros(7,5);data(:,1)=current';
for id=1:numel(drivers)
    for k=1:length(current)
        p=sprintf('../../round-power/bridge/%s_%02d/result.json',drivers{id},k);
        a=jsondecode(fileread(p));m=a.measurements;on=NaN;power=NaN;
        for j=1:numel(m)
            if iscell(m);s=m{j};else;s=m(j);end
            if strcmp(s.name,'avg_terminal_power');power=s.value;end
            if strcmp(s.name,'onstate');on=s.value;end
        end
        data(k,1+id)=max(0,9.8*power-6*current(k)*on);
    end
    assert(all(diff(data(:,id+1))>0));
end
writematrix(data,'../event-energies.csv');
