function [phi,omega,part]=eig_plate(K,M,L,C)
N=null(C); Kc=N'*K*N; Mc=N'*M*N; R=chol((Mc+Mc')/2); S=R'\(Kc/R); [U,V]=eig((S+S')/2); [lambda,order]=sort(diag(V));
assert(lambda(1)>0); omega=sqrt(lambda); phi=N*(R\U(:,order)); part=phi'*L;
end
