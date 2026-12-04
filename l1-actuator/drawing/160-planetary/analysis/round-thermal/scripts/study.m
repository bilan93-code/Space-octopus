% From this directory. Modes 0 spring park, 1 active locked, 2 moving 1 rpm.
addpath('../../../../analysis/thermal');
fprintf('case mesh mode: motor brake fet shunt driver cap board plate heat boardW housing gear rail; angles are electrical.\n');
out=fopen('temperatures.csv','w');
fprintf(out,'case,mesh_mm,sink_C,mode,angle_deg,winding_C,brake_C,fet_C,shunt_C,driver_C,capcore_C,board_C,plate_C,all_loss_W,board_loss_W,housing_C,gear_C,rail_C,hot_x_mm,hot_y_mm,node_residual_W,energy_residual_W,min_matrix_eigenvalue_W_per_K\n');
for h=[4 3]
    ids=[1 2 3 4];if h==3;ids=[1 3];end
    for ci=ids
        d=round_sheet(h,ci);map_hot=zeros(d.nt,1);ahot=0;cases=ci;if ci==1;cases=[1 5];end
        fprintf('Mesh %.1f case %d, %d cells, unit-heat spatial residual %.3g W, conservation %.3g W.\n',h,ci,d.nt,d.port_error,d.conservation);
        for id=cases
            sinks=45;if h==4 && any(id==[1 5]);sinks=[45 -20];end
            for sink=sinks
                for mode=[0 1 2]
                    angles=0;if mode==1;angles=0:10:350;end
                    if sink<0 && mode==1;angles=0:30:330;end
                    rows=zeros(numel(angles),18);max_field=-Inf;
                    for j=1:length(angles)
                        [row,map]=round_point(d,id,mode,angles(j),sink);
                        rows(j,:)=row;
                        fprintf(out,'%d,%g,%g,%d,%g',id,h,sink,mode,angles(j));fprintf(out,',%.9g',row);fprintf(out,'\n');
                        if h==3 && id==5 && mode==1 && row(7)>max_field
                            max_field=row(7);map_hot=map;ahot=angles(j);
                        end
                    end
                    v=max(rows,[],1);
                    fprintf('%d %g %g %d: ',id,h,sink,mode);fprintf('%.3f ',v(1:13));
                    fprintf('; energy residual %.3g W, min stability %.4g W/K\n',v(17),min(rows(:,18)));
                    if h==3 && id==5 && mode==1
                        ff=fopen('hot-map.csv','w');fprintf(ff,'x_mm,y_mm,layertemp_C,layer\n');
                        fprintf(ff,'%.4f,%.4f,%.6f,pcb\n',[d.x,d.y,map_hot(1:d.nb)]');
                        fprintf(ff,'%.4f,%.4f,%.6f,plate\n',[d.px,d.py,map_hot(d.nb+1:end-1)]');fclose(ff);
                        fprintf('Map uses electrical angle %.2f degrees.\n',ahot);
                    end
                end
            end
        end
    end
end
fclose(out);
