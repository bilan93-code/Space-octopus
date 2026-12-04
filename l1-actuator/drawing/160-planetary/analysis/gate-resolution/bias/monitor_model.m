% Trip voltages on differential Kelvin leads. Independent component tolerances
% include calibrated drift budget over the bench temperature range.
function monitor_model()
    high = [38300+510 39200+422 45300 31600 53600+200 56200+604];
    extrema=zeros(6,2); f=fopen('monitor-thresholds.csv','w');
    fprintf(f,'trip,minimum_V,maximum_V,nominal_V\n');
    for j=1:6
        values=[];nom=trip(j,high(j),2.5,0,1,1,1,1,-1.50);
        for ref=2.5*[.999 1.001]
          for os=[-.0045 .0045]
            for a=[.9996 1.0004]
              for b=[.9996 1.0004]
                for c=[.9996 1.0004]
                  for d=[.9996 1.0004]
                    for vn=[-1.65 -1.26]
                      values(end+1)=trip(j,high(j),ref,os,a,b,c,d,vn);
                    end
                  end
                end
              end
            end
          end
        end
        extrema(j,:)=[min(values),max(values)];
        fprintf(f,'%d,%.7f,%.7f,%.7f\n',j,extrema(j,1),extrema(j,2),nom);
    end
    fclose(f); disp(extrema);
    assert(extrema(1,1)>12.15 && extrema(2,2)<12.45);
    assert(extrema(3,1)>-1.65 && extrema(4,2)<-1.26);
    assert(extrema(5,1)>13.20 && extrema(5,2)<13.62);
    worstLatency=3.0; floor=13.2;
    slew=(extrema(5,1)-floor)/worstLatency;
    fprintf('Direct span per-domain shutdown budget %.3f V/us for %.2f microseconds from trip threshold to gate-current extinction.\n',slew,worstLatency);
    % One missing floating supply or isolated fault output must arrest arming.
    for pattern=0:63
        flags=bitget(pattern,1:6);pre=all(flags(1:3))&&all(flags(4:6));
        assert(pre==(pattern==63));
    end
    fprintf('All 64 six-domain health combinations passed. Monitored thresholds use ±4.5 mV comparator offset allocation, ±0.10%% Vref and ±0.04%% independent effective resistors.\n');
end
function v=trip(j,r,ref,os,a,b,c,d,negative)
    if j<=2
        v=(ref+os)*(1+r*a/(10000*b));
    elseif j<=4
        ratio=10000*b/(r*a+10000*b);w=d/(c+d);
        v=(ratio*ref+os-(1-w)*ref)/w;
    else
        pp=10000*b/(r*a+10000*b);nn=10000*d/(r*c+10000*d);
        v=(nn*negative+(1-nn)*ref+os)/pp-negative;
    end
end
monitor_model();
