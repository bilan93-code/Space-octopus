% Apply actual signed rail port current from the two complementary RunMat drivers.
% Rail current supplied to the model is zero during the unused carrier period.
% Absolute off-state bias and switching frequency are explicitly independent.
function analyze_rail_history(path,outfile,monitorfile)
  rows=0;
  mf=fopen(monitorfile,'w');
  fprintf(mf,'case,driver,frequency_Hz,network,filtered_pos_min_V,filtered_pos_max_V,filtered_neg_min_V,filtered_neg_max_V,span_min_V,span_max_V,max_terminal_pos_error_mV,max_terminal_neg_error_mV,monitor_pass,terminal_pass\n');
  th=dlmread('monitor-thresholds.csv',',',1,0);
  f=fopen(outfile,'w');
  fprintf(f,'case,driver,frequency_Hz,network,positive_min_mV,positive_max_mV,negative_min_mV,negative_max_mV,span_min_mV,span_max_mV,positive_draw_charge_nC,negative_received_charge_nC,positive_i_abs_A,negative_i_abs_A,largest_input_step_ns,KCL_residual_A\n');
    data=dlmread(['../clamp/waveforms/' path],',',1,0); assert(size(data,2)>=15);
    original_t=data(:,1)*1e-6; keep=[true;diff(original_t)>0]; data=data(keep,:); tx=data(:,1)*1e-6;
    assert(tx(1)==0 && all(diff(tx)>0)); n=65536;
    for fs=[12000 20000]
        t=(0:n-1)/(n*fs);
        for side=1:2
            qpos=data(:,2*side);qneg=data(:,2*side+1);
            % Interpolate events at the native adaptive timestamps and append
            % a continuous return to the initial DC conditions between tests.
            tm=[tx;tx(end)+50e-9;1/fs];xp=[qpos;qpos(1);qpos(1)];xn=[qneg;qneg(1);qneg(1)];
            p=-.00455-reshape(interp1(tm,xp,t,'linear'),1,[]);m=.00390+reshape(interp1(tm,xn,t,'linear'),1,[]);
            assert(all(isfinite(p)) && all(isfinite(m)));
            for corner=[5 6]
                [vp,vn,vspan,res]=rail_response(fs,corner,p,m);
                fprintf(f,'%s,%d,%d,%d,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.3f,%.3f,%.5f,%.5f,%.4f,%.6g\n',path,side,fs,corner,1000*min(vp),1000*max(vp),1000*min(vn),1000*max(vn),1000*min(vspan),1000*max(vspan),1e9*trapz(tx,max(0,qpos)),1e9*trapz(tx,max(0,qneg)),max(abs(qpos)),max(abs(qneg)),1e9*max(diff(tx)),res);
                sp=12.330; sn=-1.541; unc=.015;
                k=0:n-1; ix=find(k>n/2); k(ix)=k(ix)-n; s=1i*2*pi*fs*k;
                pf=real(ifft(fft(vp)./(1+s*1.72e-6)));nf=real(ifft(fft(vn)./(1+s*1.65e-6)));
                z=[sp+min(pf)-unc,sp+max(pf)+unc,sn+min(nf)-unc,sn+max(nf)+unc,sp-sn+min(vspan)-2*unc,sp-sn+max(vspan)+2*unc];
                pass=z(1)>th(1,3)&&z(2)<th(2,2)&&z(3)>th(3,3)&&z(4)<th(4,2)&&z(5)>th(5,3)&&z(6)<th(6,2);
                pl=sp+min(vp)-unc;ph=sp+max(vp)+unc;nl=sn+min(vn)-unc;nh=sn+max(vn)+unc;
                terminal=(pl>=12.15 && ph<=12.45 && nl>=-1.65 && nh<=-1.26);
                fprintf(mf,'%s,%d,%d,%d,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.5f,%.5f,%d,%d\n',path,side,fs,corner,z,1000*max(abs(vp)),1000*max(abs(vn)),pass,terminal);
                rows=rows+1;assert(res<1e-8);
            end
        end
    end
  fclose(f);fclose(mf);assert(rows==8);
end
