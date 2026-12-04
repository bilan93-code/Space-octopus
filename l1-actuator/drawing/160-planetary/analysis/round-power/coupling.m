% Actual round-board projection: U2 TSSOP14 input pads against the two main W segments.
px=[15.175 15.175 15.175 15.175 20.825 20.825 20.825 20.825];py=[4 3.35 2.7 2.05 2.05 2.7 3.35 4];pins=[4 5 6 7 8 9 10 11];
f=fopen('phase-w-projection.csv','w');fprintf(f,'U2_pin,x_mm,y_mm,In3_centre_to_copper_edge_mm,B_centre_to_copper_edge_mm\n');
a=[12 1;12.5 0;20.3 9;25.1 9;26.3 9.8];z=[29.5 18.5;20.3 9;25.1 9;26.3 9.8;38.5 18.5];w=[3.2 2.6 2.6 2.6 2.6];d=zeros(8,2);
for k=1:8
    dd=zeros(1,size(a,1));for n=1:size(a,1)
        dir=z(n,:)-a(n,:);v=[px(k) py(k)]-a(n,:);param=max(0,min(1,dot(v,dir)/sum(dir.^2)));dd(n)=norm(v-param*dir)-w(n)/2;
    end
    d(k,:)=[dd(1),min(dd(2:end))];
    fprintf(f,'%d,%.4f,%.4f,%.4f,%.4f\n',pins(k),px(k),py(k),d(k,:));
end
fclose(f);assert(min(d(:,1))<0 && min(d(:,2))<0);
rth=3010*(16200+3010)/(2*3010+16200);fprintf('OC_HI and OC_LO nominal reference Rth %.1f ohm, bypass 1nF each, nominal RC %.3f us.\n',rth,rth*1e-3);
for cp=[.1 .5 1 5]
    kick=54*cp/(1000+cp);fprintf('%.1f pF coupling x54V edge: %.2f mV ideal reference kick, %.3f A at 50mV/A, IF the 1nF capacitor is effective at the input pin.\n',cp,kick*1000,kick/.05);
end
