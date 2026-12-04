% Reinsert the actual published simultaneous raw pairs at the near-limiting
% 10-degree center into the full case-9 electrothermal solve.
load('sheet.mat');v=readmatrix('common-envelope.csv');ev=readmatrix('event-energies.csv');
out=zeros(4,13);
for j=1:4
 fs=v(j,1);eta=v(j,2);angle=v(j,3);scale=v(j,7);
 [~,~,~,src,shape]=edge_inputs(eta,fs,angle,ev);se=src;se(:,1)=se(:,1)+1.25*fs*1e-6*shape*scale;
 r=round_point(d,9,1,angle,45,1,se,double(eta>.7),fs);
 lim=[100 82 125 105 125 85 95]-2;
 spare=min(lim-r(1:7));assert(spare>0 && r(17)<1e-8);
 out(j,:)=[fs eta angle scale r(1:7) spare r(17)];
 fprintf('Delivered energy curve %.0f Hz eta %.2f at %.0f deg: PCB %.4f FET %.4f driver %.4f K extra headroom %.4f, closure %.3g W.\n',fs,eta,angle,r(7),r(3),r(5),spare,r(17));
end
writematrix(out,'release-validation.csv');
