% Mirrored hard-commutation energy allocation; all raw energies were solved by
% the RunMat SPICE engine at 54 V, including active FET six-microsecond on time.
current=[.01 2.858 5.716 8.574 11.432 15.589 16.971];drivers={'static54','slow','mild08','coupon15'};
ff=fopen('bridge-loss.csv','w');fprintf(ff,'driver,phase_Ipk_A,min_three_phase_W,mean_three_phase_W,max_three_phase_W,worst_single_switch_W\n');
fp=fopen('population-results.csv','w');fprintf(fp,'case,VDSpeak_V,offVGSmax_V,offVGSmin_V,rawpeak_A,CSApeak_V,VGS_2us,VGS_4us,terminal_uJ,terminal_W_at20k,failed_screens\n');
files=dir('population');
for j=1:numel(files)
    n=files(j).name;if n(1)=='.'||~files(j).isdir,continue;end
    [v,errs]=read_measure(['population/' n '/result.json'],{'drain_peak','offgate_max','offgate_min','rawpeak','csa_peak','two_us_VGS','four_us_VGS','avg_terminal_power'});
    v(4)=v(4)/.01;uJ=v(8)*9.8;fprintf(fp,'%s,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%d\n',n,v(1:7),uJ,.02*uJ,errs);
end
fclose(fp);
for j=1:numel(drivers)
    en=zeros(size(current));
    for k=1:numel(current)
        n=sprintf('bridge/%s_%02d/result.json',drivers{j},k);
        [v,ignore]=read_measure(n,{'avg_terminal_power','onstate','two_us_VGS','four_us_VGS','rawpeak','csa_peak'});
        % subtract modeled six-microsecond channel-conduction contribution;
        % thermal analysis adds own I^2R FET conduction across full PWM.
        en(k)=max(0,9.8*v(1)-6*current(k)*v(2));
        if k==5,fprintf('%s, VGS @2/4us %.3f/%.3f V; ON voltage %.3f V at 11.432 A.\n',drivers{j},v(3:4),v(2));end
    end
    assert(all(diff(en)>0));
    for Ipk=[10.322 11.432 15.589 16.971]
        th=(0:359)'*pi/180;I=abs(Ipk*cos(th+[0 -2*pi/3 2*pi/3]));
        P=zeros(size(I));
        for p=1:3
           P(:,p)=interp1(current,en,max(I(:,p),current(1)),'linear')*.02;
        end
        allP=sum(P,2);fprintf(ff,'%s,%.3f,%.4f,%.4f,%.4f,%.4f\n',drivers{j},Ipk,min(allP),mean(allP),max(allP),max(max(P)));
    end
end
fclose(ff);
function [vals,err]=read_measure(path,names)
    res=jsondecode(fileread(path));ms=res.measurements;vals=NaN(size(names));err=res.errors;
    for m=1:numel(ms)
       if iscell(ms),a=ms{m};else,a=ms(m);end
       c=find(strcmp(names,a.name),1);if ~isempty(c),vals(c)=a.value;end
    end
    assert(all(isfinite(vals)));
end
