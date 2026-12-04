% Compare exactly the same locked ±U-phase peaks using the two spatial maps.
addpath('../../../../analysis/thermal');
energies=readmatrix('event-energies.csv');I=220/(160*.75*.2268);
for test=1:2
    if test==1;load('sheet.mat');else;load('artwork.mat');end
    for theta=[0 180]
        ph=sqrt(2)*I*cosd(theta+[0;-120;120]);ms=ph.^2+(54/(3*156e-6*20000)/2)^2;
        watts=.025*interp1(energies(:,1),energies(:,5),max(energies(1,1),abs(ph)),'linear');
        source=zeros(6,2);
        for k=1:3
            a=[2*k-1 2*k];p=ph(k)>=0;
            cond=.0045*.557*ms(k);dead=2*400e-9*1.3*abs(ph(k))*20000;
            source(a,1)=cond+watts(k)*[p;1-p]+dead*[1-p;p];source(a,2)=.008*cond;
        end
        r=round_point(d,9,1,theta,45,1,source,1,20000);
        fprintf('Map %d, theta %.0f: FET %.3f, shunt %.3f, driver %.3f, cap %.3f, PCB %.3f, plate %.3f C, heat %.3f W. Hot lamina x/y %.1f/%.1f, closure %.3g W.\n',test,theta,r(3:9),r(14),r(15),r(17));
    end
end
