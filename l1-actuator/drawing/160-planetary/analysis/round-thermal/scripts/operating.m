% Torque-specific bank currents from the round inverter study. Case 6 adds
% targeted PCB sinks. See study.m for grid/angle/sensitivity convergence.
addpath('../../../../analysis/thermal');
f=fopen('operating.csv','w');
fprintf(f,'case,mesh_mm,sink_C,mode,angle_deg,winding_C,brake_C,fet_C,shunt_C,driver_C,capcore_C,board_C,plate_C,all_loss_W,board_loss_W,housing_C,gear_C,rail_C,hot_x_mm,hot_y_mm,node_residual_W,energy_residual_W,min_eig_W_per_K\n');
for h=[4 3]
    ids=[1 6];if h==3;ids=[1 6];end
    for si=ids
        d=round_sheet(h,si);hot=zeros(d.nt,1);ahot=0;cases=si;if si==1;cases=[1 5];end
        for id=cases
            sinks=45;if id==6 && h==4;sinks=[45 -20];end
            for sink=sinks;for mode=[0 1 2]
                angles=0;if mode==1;angles=0:10:350;end
                if mode==1 && h==3 && id==6;angles=0:5:355;end
                rows=zeros(numel(angles),18);tmax=-Inf;
                for j=1:numel(angles)
                    [row,map]=round_point(d,id,mode,angles(j),sink,1);
                    fprintf(f,'%d,%g,%g,%d,%g',id,h,sink,mode,angles(j));fprintf(f,',%.9g',row);fprintf(f,'\n');
                    rows(j,:)=row;
                    if h==3 && id==6 && mode==1 && row(7)>tmax
                        tmax=row(7);hot=map;ahot=angles(j);
                    end
                end
                v=max(rows,[],1);
                fprintf('Operating case %d, mesh %g, sink %g, mode %d: ',id,h,sink,mode);
                fprintf('%.3f ',v(1:13));fprintf('; residual %.3g W\n',v(17));
                if h==3 && id==6 && mode==1
                    ff=fopen('eco-map.csv','w');fprintf(ff,'x_mm,y_mm,temp_C,layer\n');
                    fprintf(ff,'%.4f,%.4f,%.6f,pcb\n',[d.x,d.y,hot(1:d.nb)]');
                    fprintf(ff,'%.4f,%.4f,%.6f,plate\n',[d.px,d.py,hot(d.nb+1:end-1)]');fclose(ff);
                    fprintf('ECO temperature map at %.1f degrees electrical.\n',ahot);
                end
            end;end
        end
    end
end
fclose(f);
for esr=[.047 .060 .120 .130]
    for bank=[1.7543 3.2061 5.5246]
        fprintf('Bank %.4f Arms, hypothetical ESR %.3f ohm, hottest can (40/50%% share): %.3f/%.3f W.\n',bank,esr,(bank*.4)^2*esr,(bank*.5)^2*esr);
    end
end
