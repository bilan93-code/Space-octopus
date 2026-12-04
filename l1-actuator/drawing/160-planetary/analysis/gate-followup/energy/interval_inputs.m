function [q,b,shape]=interval_inputs(eta,fs,ang,evt,q,b,halfwidth)
% Bound each source on the closed interval [ang-halfwidth,ang+halfwidth].
% Independent per-leg maxima need not coexist, so this gives an upper bound.
if nargin<8;halfwidth=1;end
[ph,~,dlo,~,~,~]=edge_inputs(eta,fs,ang,evt);
pk=sqrt(2)*220/(160*eta*.2268);
delta=2*pk*sind(halfwidth/2);mag=min(pk,abs(ph)+delta);
vperamp=.083*1.1*(1+.00393*75)/2;
dmax=dlo+(2*vperamp*delta)/42;
ms=mag.^2+(54/(3*156e-6*fs)/2)^2;
q(1:3)=ms*.083*1.1/2;b(1:3)=q(1:3)*.00393;
q(13:15)=ms.*dmax*.010;b(13:15)=q(13:15)*.000075;
e=interp1(evt(:,1),evt(:,5),max(evt(1,1),mag),'linear');
shape=zeros(6,1);
for k=1:3
    a=[2*k-1 2*k];
    high=[ph(k)>=-delta;ph(k)<=delta];quiet=[ph(k)<=delta;ph(k)>=-delta];
    cond=.0045*ms(k)*.557;diode=2*400e-9*1.3*mag(k)*fs;
    q(6+a)=cond+diode*quiet;b(6+a)=.008*cond;
    shape(a)=max(high*max(18,e(k)),quiet*(12+.10*e(k)));
end
end
