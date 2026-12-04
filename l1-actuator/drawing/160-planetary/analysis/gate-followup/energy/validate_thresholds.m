% Reinsert the exact per-angle threshold into the original spatial model.
load('sheet.mat');evt=readmatrix('event-energies.csv');s=readmatrix('batched.csv');v=s(1:2:end,:);out=zeros(4,20);
z=readmatrix('sweep-summary.csv');
for cas=1:4
 fs=v(cas,1);eta=v(cas,2);ang=v(cas,3);row=v(cas,4);pk=v(cas,5);aa=v(cas,6);
 assert(abs(aa-z(cas,6))<1e-8 && abs(ang-z(cas,3))<1e-8);normal=double(eta>.7);
 [~,~,~,se,shape]=edge_inputs(eta,fs,ang,evt);rise=1.25*fs*1e-6*shape*aa;
 factors=[1 1.01 .98];rel=zeros(3,1);lim=[100 82 125 105 125 85 95]-2;
 for j=1:3
    src=se;src(:,1)=src(:,1)+rise*factors(j);
    r=round_point(d,9,1,ang,45,1,src,normal,fs);[rel(j),gid]=max(r(1:7)-lim);
    if j==1;vals=r(1:7);err=r(17);group=gid;end
 end
 assert(abs(rel(1))<1e-7 && rel(2)>0 && rel(3)<0 && err<1e-8);
 out(cas,:)=[fs eta pk ang row group aa z(cas,7) .98*aa rel' vals err];
 fprintf('True threshold at %.0f Hz eta %.2f angle %.0f: scale %.7f; 4deg %.7f; raw/101/98%% relative to target-2K %.9f/%.4f/%.4f K; balance %.3g W.\n',fs,eta,ang,aa,z(cas,7),rel(1),rel(2),rel(3),err);
end
writematrix(out,'summary.csv');
