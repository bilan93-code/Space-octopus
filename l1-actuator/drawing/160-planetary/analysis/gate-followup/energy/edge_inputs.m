function [phase,ms,dlo,src,shape,hard]=edge_inputs(eta,fs,ang,evt)
phase=sqrt(2)*220/(160*eta*.2268)*cosd(ang+[0;-120;120]);
ms=phase.^2+(54/(3*156e-6*fs)/2)^2;
v=phase*(.083*1.1*(1+.00393*75)/2);
dlo=.5-(v-(max(v)+min(v))/2)/42;
src=zeros(6,2);shape=zeros(6,1);hard=zeros(6,1);
event=interp1(evt(:,1),evt(:,5),max(evt(1,1),abs(phase)),'linear');
for k=1:3
    a=[2*k-1 2*k];
    h=[phase(k)>=0;phase(k)<0];hard(a)=h;
    cond=.0045*ms(k)*.557;diode=2*400e-9*1.3*abs(phase(k))*fs;
    src(a,1)=cond+diode*(1-h);src(a,2)=.008*cond;
    shape(a)=h*max(18,event(k))+(1-h)*(12+.10*event(k));
end
end
