% Rotation sweep of actual piecewise-linear CAD flanks, independently
% interpreted from the dimensions and phasing frozen in build_planetary.m.
% Angles in radians, dimensions mm. Reduced to one representative planet
% by the exact divisibility proof printed for each equally spaced set.
function [t,r]=cellpoints(n,m,internal)
    a=20*pi/180; p=n*m/2; b=p*cos(a); iv=tan(a)-a;
    if internal
        s=linspace(p+1.25*m,p-m,4)'; al=acos(b./s);
        h=pi/(2*n)-iv+tan(al)-al-.02*m/p;
    else
        if p-1.25*m < b
            s=[p-1.25*m;linspace(b,p+m,4)'];
        else
            s=linspace(p-1.25*m,p+m,4)';
        end
        al=acos(min(1,b./s)); h=pi/(2*n)+iv-tan(al)+al-.02*m/p;
    end
    t=[-h;flipud(h);2*pi/n-h(1)]; r=[s;flipud(s);s(1)];
end
function rr=radius_at(q,rotation,n,t,r)
    q=mod(q-rotation-t(1),2*pi/n)+t(1);
    rr=zeros(size(q));
    for e=1:numel(r)-1
        if t(e+1)>t(e)+1e-12
            pick=q>=t(e) & q<t(e+1)+1e-13;
            v=q(pick);
            rr(pick)=r(e)*r(e+1)*sin(t(e+1)-t(e))./(r(e+1)*sin(t(e+1)-v)+r(e)*sin(v-t(e)));
        end
    end
    assert(min(rr)>0);
end
function [x,y]=perimeter(n,t,r,phase)
    % Chord samples give five samples per line, one endpoint included.
    v=t+phase; ux=r.*cos(v); uy=r.*sin(v);
    l=0:.2:.8; sx=ux(1:end-1)+(ux(2:end)-ux(1:end-1))*l;
    sy=uy(1:end-1)+(uy(2:end)-uy(1:end-1))*l;
    sx=sx(:); sy=sy(:); a=(0:n-1)*2*pi/n;
    mx=sx*cos(a)-sy*sin(a); my=sx*sin(a)+sy*cos(a);
    x=mx(:); y=my(:);
end
for stage=[1 2 3]
    if stage<3
        s=24; p=36; r=96; m=1.25; w=6+stage*6;
    else
        s=30; p=66; r=162; m=.80; w=26;
    end
    assert(r==s+2*p && mod(s+r,3)==0 && mod(s,3)==0 && mod(p,3)==0 && mod(r,3)==0);
    a=20*pi/180; rs=s*m/2; rp=p*m/2; rr=r*m/2; d=rs+rp;
    cext=(sqrt((rs+m)^2-(rs*cos(a))^2)+sqrt((rp+m)^2-(rp*cos(a))^2)-d*sin(a))/(pi*m*cos(a));
    cint=(sqrt((rp+m)^2-(rp*cos(a))^2)-sqrt((rr-m)^2-(rr*cos(a))^2)+d*sin(a))/(pi*m*cos(a));
    [ts,rsun]=cellpoints(s,m,false); [tp,rpl]=cellpoints(p,m,false); [tr,rring]=cellpoints(r,m,true);
    [xx,yy]=perimeter(p,tp,rpl,pi/p); [us,vs]=perimeter(s,ts,rsun,0);
    es=1e6; ei=1e6; ep=1e6;
    for ds=linspace(0,2*pi/s,121)
        dp=-s/p*ds; dr=-s/r*ds;
        x=d+xx*cos(dp)-yy*sin(dp); y=xx*sin(dp)+yy*cos(dp);
        mag=sqrt(x.^2+y.^2); theta=atan2(y,x);
        es=min(es,min(mag-radius_at(theta,ds,s,ts,rsun)));
        ei=min(ei,min(radius_at(theta,dr,r,tr,rring)-mag));
        % Reverse-query the sun samples in the planet frame, to check both
        % directions of the exterior mesh at thin chord corners.
        xx2=us*cos(ds)-vs*sin(ds)-d; yy2=us*sin(ds)+vs*cos(ds);
        ep=min(ep,min(sqrt(xx2.^2+yy2.^2)-radius_at(atan2(yy2,xx2),pi/p+dp,p,tp,rpl)));
    end
    fprintf('S%d %d/%d/%d m %.2f b %.0f: ratio %.5f, (Ns+Nr)/3 %.0f, center %.3f, planet tip-to-tip gap %.3f mm.\n',stage,s,p,r,m,w,1+r/s,(s+r)/3,d,sqrt(3)*d-2*(rp+m));
    fprintf('Nominal involute transverse contact ratio sun/planet %.4f, ring/planet %.4f. Full pitch backlash %.4f mm.\n',cext,cint,.08*m);
    fprintf('121 phase stations incl repeat, five points per chord. Minimum signed radial separation (mm), sun/planet %.5f, reverse %.5f, planet/ring %.5f (positive clear).\n',es,ep,ei);
    assert(min([es ep ei])>0 && min(cext,cint)>1);
end
fprintf('Fixed rings, two rigid interstage couplings, output and input rotate in same direction. Net ratio 5 x 5 x 6.4 = 160.\n');
