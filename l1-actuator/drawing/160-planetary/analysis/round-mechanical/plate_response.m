function [cov,rmsdisp,rmsstrain,rmscan,basegrms]=plate_response(om,part,zeta,Bo,strain,Bcan,phi,g)
 freq=20:1:2000; sf=.16*ones(size(freq)); a=freq<50;sf(a)=.16*(freq(a)/50).^2;a=freq>800;sf(a)=.16*(800./freq(a)).^2;
 df=ones(size(freq));df(1)=.5;df(end)=.5; omf=2*pi*freq;
 % Modal covariance avoids any dense complex spatial-by-frequency product.
 % Real/imaginary transfer parts are summed in quadrature after correlation.
 detune=om.^2-omf.^2; loss=2*zeta*(om*omf); denom=detune.^2+loss.^2;
 hr=part.*detune./denom; hi=-part.*loss./denom; wt=sf.*df;
 cov=(hr.*wt)*hr'+(hi.*wt)*hi'; O=Bo*phi; S=strain*phi;
 rmsdisp=sqrt(max(sum((O*cov).*O,2),0))*g; rmsstrain=sqrt(max(sum((S*cov).*S,2),0))*g;
 A=Bcan*phi; ar=1+(A*hr).*(omf.^2); ai=(A*hi).*(omf.^2);
 rmscan=sqrt((ar.^2+ai.^2)*wt');
basegrms=sqrt(sum(sf.*df));
end
