% Hardware lookup, with physical device identity and electrical polarity.
v=readmatrix('common-envelope.csv');evt=readmatrix('event-energies.csv');a=(0:2:358)';n=numel(a);
out=zeros(4*6*n,10);
for c=1:4
 fs=v(c,1);eta=v(c,2);pk=v(c,5);scale=v(c,7);
 for j=1:6
  leg=ceil(j/2);offset=[0 -120 120];ph=pk*cosd(a+offset(leg));
  if mod(j,2)==1;hard=ph>=0;else;hard=ph<0;end
  en=interp1(evt(:,1),evt(:,5),max(evt(1,1),abs(ph)),'linear');
  pair=scale*(hard.*max(18,en)+(1-hard).*(12+.10*en));
  ii=(c-1)*6*n+(j-1)*n+(1:n);u=ones(n,1);
  out(ii,:)=[fs*u eta*u a j*u ph hard pair pair/2 pair/2 (fs*1.25e-6)*pair];
 end
end
writematrix(out,'published-angle-device.csv');
