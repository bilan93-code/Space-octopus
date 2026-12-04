function [vpr,vnr,d,residual]=rail_response(fs,corner,p,m)
    n=numel(p);
    % Feed pair with a separate common source lead; milliohms and nH.
    % Each branch [effective C(uF), ESR(mOhm), full-loop ESL(nH)].
    pf=[14 12 4; .080 28 1.5]; nf=[15 11 3; .085 28 1.3];
    span=[1.05 15 1.4;.075 27 1.1];
    posR=.32;negR=.32;midR=.045;posL=260;negL=260;midL=70;
    if corner==2 || corner==3 || corner==5 || corner==6
        pf=[9 25 7;.055 50 2.2];nf=[10 23 6;.065 50 2];
        span=[.65 26 2.2;.055 46 1.8];
        posR=.60;negR=.60;midR=.080;posL=700;negL=700;midL=180;
    end
    if corner==3
        % As a negative control, omit both header-side reservoirs.
        pf=pf(2,:); nf=nf(2,:);
    end
    if corner==4
        % Sensitivity to short, tightly coupled on-tile high-frequency branches.
        pf=[15 9 2;.080 22 .7];nf=[16 9 2;.085 22 .6];
        span=[1.1 12 .8;.075 20 .6];
    end
    if corner==5 || corner==6
        % Two additional local capacitors at connector J2. Their complete
        % installed loop ESL is budgeted here, including common return.
        pf=[pf; .55 24 2.2]; nf=[nf; .82 24 2.2];
        if corner==6
            pf(end,3)=6; nf(end,3)=6;
        end
    end
    k=0:n-1; ix=find(k>n/2); k(ix)=k(ix)-n;
    s=1i*2*pi*fs*k;
    zpos=posR+s*posL*1e-9; zneg=negR+s*negL*1e-9; zm=midR+s*midL*1e-9;
    detz=zpos.*zneg+zm.*(zpos+zneg);
    yp=(zneg+zm)./detz;yn=(zpos+zm)./detz;ym=-zm./detz;
    ycross=capY(s,span);
    y11=yp+capY(s,pf)+ycross;y22=yn+capY(s,nf)+ycross;y12=ym-ycross;
    ip=fft(p);im=fft(m);
    det=y11.*y22-y12.^2;
    vp=(y22.*ip-y12.*im)./det;vn=(y11.*im-y12.*ip)./det;
    % Nyquist bin of a real sampled response has no resolved quadrature.
    vpr=real(ifft(vp));vnr=real(ifft(vn));d=vpr-vnr;
    residual=max(max(abs([y11.*vp+y12.*vn-ip; y12.*vp+y22.*vn-im])))/n;
end
function y=capY(s,parts)
    y=zeros(size(s));
    for a=1:size(parts,1)
        c=parts(a,1)*1e-6;r=parts(a,2)*1e-3;l=parts(a,3)*1e-9;
        y=y+s*c./(1+s*r*c+(s.^2)*l*c);
    end
end
