% Exact distributed injection on the cold plate below three new high-side
% shunts, using both actual 3.4×2.1 mm copper pads in each reservation.
shxy=[-34 47;9 47;-9 -24];Psh=zeros(nt,3);
for j=1:3
  v=coverage(X,Y,h,shxy(j,:)+[0 1.76],3.4/2,2.1/2,0)+coverage(X,Y,h,shxy(j,:)-[0 1.76],3.4/2,2.1/2,0);v=v.*(dp>0);v=v/sum(v(:));
  Psh(nb+1:nt-1,j)=v(ip);
end
He=K\Psh;A=d.Kport*(W'*He);F=He-H*A;
d.ginj=A;d.badd=F(1:nb,:);d.padd=F(nb+1:nt-1,:);d.shsample=Psh(nb+1:nt-1,:)';
assert(max(max(abs(K*He-Psh)))<1e-8);
