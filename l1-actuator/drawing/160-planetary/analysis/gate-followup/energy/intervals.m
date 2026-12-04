load('sheet.mat');evt=readmatrix('event-energies.csv');
p=19+(1:30);ids=[1:3 6 7:12 13:15 16 p(24:26)];
H=d.H;Hb=H(1:d.nb,:)*d.Kport;
lim=[100*ones(3,1);82;125*ones(6,1);105*ones(3,1);125;85*ones(3,1);95*ones(d.nb,1)]-2;
if ~exist('interval_step','var');interval_step=2;end
n=360/interval_step;iv=zeros(4,8);release=zeros(24,7);ix=0;
cas_f=[12000 12000 20000 20000];cas_e=[.75 .65 .75 .65];
for c=1:4
    fs=cas_f(c);eta=cas_e(c);pk=sqrt(2)*220/(160*eta*.2268);
    [~,~,~,source]=edge_inputs(eta,fs,0,evt);
    [~,~,~,G,qbase,bbase,cap,Rc]=round_point(d,9,1,0,45,1,source,double(eta>.7),fs);
    found=Inf;
    for ia=1:n
        ang=(ia-1)*interval_step;
        [q,b,shape]=interval_inputs(eta,fs,ang,evt,qbase,bbase,interval_step/2);
        M=G-diag(b);dS=zeros(49,1);dS(7:12)=1.25*fs*1e-6*shape;
        [~,chol_status]=chol((M+M')/2);assert(chol_status==0);
        X=M\[q+b*20 dS];
        T=[X(ids,:);Hb*X(p,:)];T(:,1)=T(:,1)+45;T(15:17,1)=T(15:17,1)+Rc*cap;
        assert(min(T(:,2))>0);
        [a,k]=min((lim-T(:,1))./T(:,2));
        if a<found;found=a;worst=ang;loc=k;upperbase=T(k,1);uppergain=T(k,2);end
    end
    safe=.98*found;
    iv(c,:)=[fs eta worst loc pk found safe lim(loc)-upperbase-uppergain*safe];
    fprintf('All-angle interval bound fs %.0f Hz, eta %.2f, cell %.0f±%.1f deg, constraint %.0f, Ipk %.7f, interval %.7f, publish %.7f, upper-bound spare after reserves %.5f K.\n',fs,eta,worst,interval_step/2,loc,pk,found,safe,iv(c,8));
    knots=[.01 2.858 5.716 8.574 min(11.432,pk) pk];
    for cur=knots
        en=interp1(evt(:,1),evt(:,5),cur,'linear');
        ea=safe*max(18,en);eq=safe*(12+.10*en);
        ix=ix+1;release(ix,:)=[fs eta cur ea eq ea/2 eq/2];
    end
end
writematrix(iv,'interval-verification.csv');writematrix(release,'release-curves.csv');
