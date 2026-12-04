function [x,y,w]=disk_quad(r,x0,y0,nr,nt)
% Gauss radial rule and equally spaced angles integrate the polynomial disk forms.
j=(1:nr-1)'; beta=j./sqrt(4*j.^2-1); [v,l]=eig(diag(beta,1)+diag(beta,-1));
rad=r*(diag(l)+1)/2; wr=r*v(1,:)'.^2.*rad; angle=(0:nt-1)*2*pi/nt;
x=x0+reshape(rad*cos(angle),[],1); y=y0+reshape(rad*sin(angle),[],1); w=repmat(wr,nt,1)*(2*pi/nt);
end
