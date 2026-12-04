% Reproducible model plot, transient CSV, cold and angle refinement checks.
clear
c=[45 .20 2.13 12 .50 2 2 1 7 .75 1];
Hfile=fopen('transient.csv','w');
fprintf(Hfile,'minute,mode,max_winding_C,coil_C,max_FET_C,max_shunt_C,PCB_C,driver_C,plate_C\n');
[T,M,rhs,q25,b,C,G]=solve_point(0,0,c);
fine=T; coarse=T; data=zeros(121,8);
data(1,:)=[0,max(T(1:3)),T(6),max(T(7:12)),max(T(13:15)),T(16),T(17),T(18)];
fprintf(Hfile,'0,0,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f\n',data(1,2),data(1,3),data(1,4),data(1,5),data(1,6),data(1,7),data(1,8));
minute=0; first_hot_min=-1; conv_err=0;
for mode=[1 2 0]
    [Teq,M,rhs,q25,b,C,G]=solve_point(mode,60,c);
    H=diag(C); A1=((H+M)\H)^60;
    H=diag(C/2); A2=((H+M)\H)^30;
    count=30;
    if mode==0; count=60; end
    for j=1:count
        fine=Teq+A1*(fine-Teq);
        coarse=Teq+A2*(coarse-Teq);
        conv_err=max(conv_err,max(abs(fine-coarse)));
        minute=minute+1;
        V=[minute,max(fine(1:3)),fine(6),max(fine(7:12)),max(fine(13:15)),fine(16),fine(17),fine(18)];
        data(minute+1,:)=V;
        fprintf(Hfile,'%d,%d,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f\n',minute,mode,V(2),V(3),V(4),V(5),V(6),V(7),V(8));
        if fine(6)>=85 && first_hot_min<0; first_hot_min=minute; end
    end
end
fclose(Hfile);
fprintf('Remote 45 C, +0.20 K/W. First 1-minute sample reaching 85 C brake earliest actuation = %.0f min. Time marching max discrepancy at sample times, dt=1 vs dt=2 s: %.4f K.\n',first_hot_min,conv_err);
% Plot using SVG authored in RunMat so the figure is portable and editable.
fp=fopen('transient.svg','w');
fprintf(fp,'<svg xmlns="http://www.w3.org/2000/svg" width="950" height="470" viewBox="0 0 950 470"><rect width="950" height="470" fill="white"/><g font-family="Arial,sans-serif" fill="#192d3e"><text x="70" y="34" font-size="21">Predicted actuator temperature during a two-hour duty sequence</text><text x="70" y="60">45 °C remote sink, 0.20 K/W plate interface, 7 K/W brake coil to shared housing</text>');
xs=70; ys=367; width=820; height=253;
for val=40:10:100
    y=ys-(val-40)*height/60;
    fprintf(fp,'<path d="M%.1f,%.1f h820" stroke="#dce1e4"/><text x="36" y="%.1f">%d</text>',xs,y,y+4,val);
end
for minute=0:15:120
    x=xs+width*minute/120;
    fprintf(fp,'<text x="%.1f" y="393" text-anchor="middle">%d</text>',x,minute);
end
for minute=[30 60]
    x=xs+width*minute/120;
    fprintf(fp,'<path d="M%.1f,112 v255" stroke="#82929c" stroke-dasharray="3,4"/>',x);
end
y=ys-(85-40)*height/60;
fprintf(fp,'<path d="M70,%.1f h820" stroke="#c04b32" stroke-dasharray="6,4"/><text x="817" y="%.1f" font-size="12" fill="#a33a26">85 °C trip*</text>',y,y-5);
fprintf(fp,'<text x="70" y="99" font-size="14">Motor hold</text><text x="287" y="99" font-size="14">Motion</text><text x="508" y="99" font-size="14">Spring parking</text>');
colors={'#176089','#b44122','#327949','#61477c'};
names={'Motor hotspot','Brake coil','MOSFET hotspot','Local plate'};
series=[2 3 4 8];
for line=1:4
    fprintf(fp,'<polyline fill="none" stroke="%s" stroke-width="2.6" points="',colors{line});
    for j=1:size(data,1)
        fprintf(fp,'%.2f,%.2f ',xs+width*data(j,1)/120,ys-(data(j,series(line))-40)*height/60);
    end
    fprintf(fp,'"/><path d="M%.1f,421 h24" stroke="%s" stroke-width="3"/><text x="%.1f" y="426" font-size="14">%s</text>',75+(line-1)*180,colors{line},104+(line-1)*180,names{line});
end
fprintf(fp,'<text x="809" y="421" font-size="14">Time (min)</text><text x="30" y="92" font-size="13">°C</text><text x="70" y="454" font-size="13">* Earliest allowable thermostat trip. Curves beyond it project uninterrupted operation for design review.</text></g></svg>');
fclose(fp);
% Independent angle refinement. Sector thermal parameters vary slowly over
% electrical angle. Cold steady properties remain an extrapolation.
for boundary=[45 -20]
    cfg=c; cfg(1)=boundary;
    maxwd=-999; maxcoil=-999; thmax=0;
    for theta=0:1:359
        [T,M,rhs,q25,b,C,G]=solve_point(1,theta,cfg);
        if max(T(1:3))>maxwd; maxwd=max(T(1:3)); thmax=theta; end
        maxcoil=max(maxcoil,T(6));
    end
    fprintf('1-degree refinement at %.0f C remote sink: hottest winding %.3f C at %d electrical deg; coil %.3f C.\n',boundary,maxwd,thmax,maxcoil);
end
