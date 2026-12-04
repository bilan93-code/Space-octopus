% Exact-in-the-model segment intersection and separation of emitted CAD
% profiles at the assembled phase. Narrow every full edge pair by a safe
% bounding-box expansion, then test crossing and endpoint-to-segment distance.
function p=vertices(name)
    f=fopen([name,'.part'],'r'); assert(f>=0); p=zeros(1800,2); n=0;
    while ~feof(f)
        row=fgetl(f);
        if ischar(row)
            t=strtrim(row);
            if startsWith(t,'tooth')
                q=sscanf(t,'tooth%d = line(start = [%f mm, %f mm],');
                if numel(q)==3; n=n+1; p(n,:)=[q(2) q(3)]; end
            end
        end
    end
    fclose(f); p=p(1:n,:); assert(n>100);
end
function d=point_segment(x,y,ax,ay,vx,vy)
    a=max(0,min(1,((x-ax).*vx+(y-ay).*vy)./(vx.^2+vy.^2)));
    d=(x-ax-a.*vx).^2+(y-ay-a.*vy).^2;
end
function [dist,count]=compare_edges(A,B)
    n=size(B,1); Be=B([2:end 1],:); vx=Be(:,1)-B(:,1); vy=Be(:,2)-B(:,2);
    bx0=min(B(:,1),Be(:,1)); bx1=max(B(:,1),Be(:,1));
    by0=min(B(:,2),Be(:,2)); by1=max(B(:,2),Be(:,2));
    best=1; count=0; N=size(A,1);
    for j=1:N
        k=mod(j,N)+1; ax=A(j,1); ay=A(j,2); ex=A(k,1); ey=A(k,2);
        dx=ex-ax; dy=ey-ay; lim=sqrt(best);
        keep=bx0<=max(ax,ex)+lim & bx1>=min(ax,ex)-lim & by0<=max(ay,ey)+lim & by1>=min(ay,ey)-lim;
        if any(keep)
            xx=B(keep,1); yy=B(keep,2); u=vx(keep); v=vy(keep);
            o1=dx*(yy-ay)-dy*(xx-ax); o2=dx*(yy+v-ay)-dy*(xx+u-ax);
            o3=u.*(ay-yy)-v.*(ax-xx); o4=u.*(ey-yy)-v.*(ex-xx);
            count=count+sum((o1.*o2<0)&(o3.*o4<0));
            best=min([best;point_segment(ax,ay,xx,yy,u,v);point_segment(ex,ey,xx,yy,u,v);point_segment(xx,yy,ax,ay,dx,dy);point_segment(xx+u,yy+v,ax,ay,dx,dy)]);
        end
    end
    dist=sqrt(best);
end
for stage=1:3
    id=sprintf('s%d_',stage); s=vertices([id,'sun']); p=vertices([id,'planet']); r=vertices([id,'ring']);
    d=37.5; if stage==3; d=38.4; end
    for j=0:2
        a=j*2*pi/3; pj=p+[d*cos(a),d*sin(a)];
        [se,cs]=compare_edges(pj,s); [ie,ci]=compare_edges(pj,r);
        fprintf('S%d planet%d direct absolute CAD edge separation, sun %.6f mm, ring %.6f mm; crossing counts %d/%d.\n',stage,j+1,se,ie,cs,ci);
        assert(se>0 && ie>0 && cs==0 && ci==0);
    end
end
