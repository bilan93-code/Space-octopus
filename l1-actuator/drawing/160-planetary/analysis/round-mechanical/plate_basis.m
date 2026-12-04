function [b,bxx,byy,bxy,bx,by]=plate_basis(x,y,p,r)
% Complete polynomial trial space on the disk, in a well-scaled Chebyshev basis.
[tx,dx,ddx]=cheb1(x(:)/r,p); [ty,dy,ddy]=cheb1(y(:)/r,p);
n=(p+1)*(p+2)/2; ix=zeros(1,n); iy=zeros(1,n); j=0;
for degree=0:p
    for a=0:degree
        j=j+1; ix(j)=a+1; iy(j)=degree-a+1;
    end
end
b=tx(:,ix).*ty(:,iy); bxx=ddx(:,ix).*ty(:,iy)/r^2; byy=tx(:,ix).*ddy(:,iy)/r^2; bxy=dx(:,ix).*dy(:,iy)/r^2;
bx=dx(:,ix).*ty(:,iy)/r; by=tx(:,ix).*dy(:,iy)/r;
end
function [t,d,e]=cheb1(x,p)
 n=length(x); t=zeros(n,p+1); d=zeros(n,p+1); e=zeros(n,p+1); t(:,1)=1; t(:,2)=x; d(:,2)=1;
 for k=2:p
     t(:,k+1)=2*x.*t(:,k)-t(:,k-1);
     d(:,k+1)=2*t(:,k)+2*x.*d(:,k)-d(:,k-1);
     e(:,k+1)=4*d(:,k)+2*x.*e(:,k)-e(:,k-1);
 end
end
