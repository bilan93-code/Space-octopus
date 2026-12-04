% Combine both mesh sizes and both copper heat assignments per observable.
% Commissioning uses the one-sided pole error for ordinary hold/motion and
% the enforced 0.25 rpm transfer with the higher thermal contingency at take-up.
b=dlmread('thermal/commissioning.csv',',',1,0);
asym=[readmatrix('thermal/33nF-3mm-asymmetric-traces.csv');readmatrix('thermal/33nF-4mm-asymmetric-traces.csv')];
transfer=[readmatrix('thermal/33nF-fine-traces.csv');readmatrix('thermal/33nF-placed-traces.csv')];
f=fopen('operating-envelope.csv','w');fprintf(f,'adverse_mode,sink_C,event_current_A,FET_C,PCB_C,brake_C,conservative_local_heat_W,brake_margin_to_80C_K\n');
for mode=1:3
 id=2;profile=2;t=asym;crest=14.823;
 if mode==2;id=4;crest=14.165;end
 if mode==3;profile=3;t=transfer;crest=14.905;end
 for sink=[43 45]
  u=b(b(:,1)==id & b(:,2)==profile & b(:,3)==sink,:);r=t(t(:,1)==id & t(:,2)==profile & t(:,3)==sink,:);
  assert(size(u,1)==1 && size(r,1)==2);
  tj=max([u(6);r(:,9);r(:,10)]);pcb=max([u(10);r(:,7);r(:,8)]);br=max([u(5);r(:,11);r(:,12)]);
  assert(tj<123 && pcb<93 && br<80 && crest<=15);
  fprintf(f,'%d,%d,%.3f,%.4f,%.4f,%.4f,%.4f,%.4f\n',mode,sink,crest,tj,pcb,br,u(12),80-br);
 end
end
fclose(f);
