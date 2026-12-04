% Periodic steady-state terminal voltages at a single floating gate driver.
% FFT superposition of the two supply loops and their common source return.
function rail_sweep()
    rows=[]; filt=[];
    for carrier=[12000 20000]
        for corner=1:6
            for profile=1:10
                result=rail_case(carrier,corner,profile,32768,0);
                rows=[rows; carrier,corner,profile,result(1:10)];
                if corner>=5;filt=[filt;carrier,corner,profile,result(11:16)];end
            end
        end
    end
    f=fopen('synthetic-monitor.csv','w');fprintf(f,'carrier_Hz,network,profile,pos_filtered_min,pos_filtered_max,neg_filtered_min,neg_filtered_max,span_min,span_max\n');
    for j=1:size(filt,1);fprintf(f,'%d,%d,%d,%.9f,%.9f,%.9f,%.9f,%.9f,%.9f\n',filt(j,:));end
    fclose(f);
    f=fopen('rail-sweep.csv','w');
    fprintf(f,'carrier_Hz,network,profile,pos_min_mV,pos_max_mV,neg_min_mV,neg_max_mV,span_min_mV,span_max_mV,source_pos_mean_mA,source_neg_mean_mA,KCL_residual_A,gate_charge_nC\n');
    for j=1:size(rows,1)
        fprintf(f,'%d,%d,%d,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.9g,%.6f\n',rows(j,:));
    end
    fclose(f);
    for corner=1:6
        sub=rows(rows(:,2)==corner,:);
        fprintf('Network %d: absolute positive / negative / span deviations %.3f / %.3f / %.3f mV, maximum KCL residual %.3g A.\n',corner,max(max(abs(sub(:,4:5)))),max(max(abs(sub(:,6:7)))),max(max(abs(sub(:,8:9)))),max(sub(:,12)));
    end
    a=rail_case(20000,2,3,32768,0); b=rail_case(20000,2,3,65536,0);
    fprintf('20k worst coincident profile, nominal resolution to twofold refinement: largest voltage-extrema difference %.4f mV.\n',max(abs(a(1:6)-b(1:6))));
    assert(max(abs(a(1:6)-b(1:6)))<2);
    assert(max(rows(:,12))<1e-8);
    final=rows(rows(:,2)==5 & rows(:,3)<=4,:); assert(max(max(abs(final(:,8:9))))<100);
    rail_case(20000,5,3,65536,1);
end
function r=rail_case(fs,corner,profile,n,record)
    t=(0:n-1)/(n*fs);
    % One 300nC on edge and one 300nC off edge each period. The additional
    % alternating quiet-gate pulse represents 65nC coupling into a supply.
    q=300e-9; iq=0.003;
    a=.16/fs; b=.63/fs;
    rise=35e-9; peak=.80;
    if profile==2 || profile==3;rise=16e-9;peak=1.1;end
    if profile>=5; q=650e-9;iq=.0035;rise=16e-9;peak=1.45; end
    if profile>=7;q=850e-9;peak=1.6;end
    if profile>=9;q=865e-9;end
    gatep=edge(t,a,rise,peak,q);gaten=edge(t,b,rise,peak,q);
    x=edge(t,a,16e-9,.65,65e-9)-edge(t,b,16e-9,.65,65e-9);
    p=-iq-.00105-gatep; m=iq+.00040+gaten;
    if profile==2;m=m+x;end
    if profile==3;p=p-.35*x;m=m+x;end
    if profile==6 || profile==8 || profile==10
        y=edge(t,a,16e-9,.85,90e-9)-edge(t,b,16e-9,.85,90e-9);p=p-.35*y;m=m+y;
    end
    if profile==4
        % Complete 54V transition, 50pF each from the switching domain to
        % chassis, with back-to-back perturbations on both local rails.
        cm=edge(t,a,5e-9,.05,50e-12*54)-edge(t,b,5e-9,.05,50e-12*54);
        p=p+cm; m=m+cm+x;
    end
    [vpr,vnr,d,residual]=rail_response(fs,corner,p,m);
    r=[1000*min(vpr),1000*max(vpr),1000*min(vnr),1000*max(vnr),1000*min(d),1000*max(d),-1000*mean(p),1000*mean(m),residual,1e9*sum(gatep)/(fs*n)];
    k=0:n-1;ix=find(k>n/2);k(ix)=k(ix)-n;s=1i*2*pi*fs*k;
    pf=real(ifft(fft(vpr)./(1+s*1.72e-6)));nf=real(ifft(fft(vnr)./(1+s*1.65e-6)));
    r=[r,min(pf),max(pf),min(nf),max(nf),min(d),max(d)];
    assert(abs(r(10)-q*1e9)<.38);
    if record
        f=fopen('rail-edge.csv','w');fprintf(f,'t_from_edge_ns,positive_mV,negative_mV,total_span_mV,positive_demand_A,negative_injection_A\n');
        v=find(t>a-50e-9 & t<a+1200e-9);
        for j=v;fprintf(f,'%.4f,%.6f,%.6f,%.6f,%.6f,%.6f\n',(t(j)-a)*1e9,vpr(j)*1000,vnr(j)*1000,d(j)*1000,-p(j),m(j));end
        fclose(f);
    end
end
function i=edge(t,start,rise,peak,q)
    % Linear rise/fall; a trapezoid's area is peak*(plateau+rise).
    v=t-start;plateau=q/peak-rise;
    i=peak*max(0,min(min(v/rise,ones(size(v))),(2*rise+plateau-v)/rise));
end
rail_sweep();
