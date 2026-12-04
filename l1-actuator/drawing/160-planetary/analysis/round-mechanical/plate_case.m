function plate_case(ci,m,can,lug,E,K,Mb,Lb,Bp,Dx,Dy,C,Cs,arealmass,ww,Bo,strain,x,y,g)
 mass=m; ef=1; zeta=.03; rotational=false;
 if any(ci==[2 5 6 7 9 10 11 12 13]); ef=.80; mass(can)=.020; mass(lug)=.014;zeta=.02;rotational=true;end
 if ci==3;ef=1.20; mass(can)=.010;mass(lug)=.004;zeta=.05;end
 kadd=0; if ci==4 || ci==5; kadd=1e6; elseif ci==6; kadd=.25e6; elseif ci==7; kadd=4e6; end
 if ci>=8; kadd=1e6; else; Cs=Cs(5:6,:);end
 if ci>=10; mass(can)=.20*mass(can);end % Design target: 80% of capacitor inertia transfers to independent retention.
 if ci==11 || ci==12; zeta=.05;end
 if ci==12; mass(lug)=.40*mass(lug);end % Independent terminal/cable supports take 60% of installed terminal loads.
 if ci==13; mass(lug)=.006;end % Fully cable-isolated terminal sensitivity at 2% damping, retain entire nominal terminal mass.
 M=Mb+Bp'*(mass.*Bp); L=Lb+Bp'*mass; km=ef*K+kadd*(Cs'*Cs);
 if rotational
   rotary=mass(can)*(.022^2+.04^2/12+.008^2/4); M=M+Dx(can,:)'*(rotary.*Dx(can,:))+Dy(can,:)'*(rotary.*Dy(can,:));
 end
 total=arealmass*sum(ww)+sum(mass);fprintf('\nCASE %d E=%.1f GPa, damping=%.1f%%, board-coupled %.1f g, rigid-can rotation=%d.\n',ci,ef*E/1e9,100*zeta,1000*total,rotational);
 if kadd>0;fprintf('%d existing thermal-post sites, %.2f MN/m transverse stiffness each.\n',size(Cs,1),kadd/1e6);end
 for P=[6 8 10 12]
   nb=(P+1)*(P+2)/2; idx=1:nb; [phi,om,part]=eig_plate(km(idx,idx),M(idx,idx),L(idx),C(:,idx)); q=phi*((20*g)*part./(om.^2));
   eq=km(idx,idx)*q-20*g*L(idx); react=-(C(:,idx)'\eq); rguide=kadd*Cs(:,idx)*q; assert(abs((sum(react)+sum(rguide))/(20*g*total)-1)<5e-6);
   fprintf('p=%2d f1..3 %.2f %.2f %.2f Hz, |w|20g %.4f mm, off-feature strain %.1f ue, max mount reaction %.2f N.\n',P,om(1)/(2*pi),om(2)/(2*pi),om(3)/(2*pi),1000*max(abs(Bo(:,idx)*q)),1e6*max(abs(strain(:,idx)*q)),max(abs(react)));
 end
 [cov,rmsdisp,rmsstrain,rmscan,basegrms]=plate_response(om,part,zeta,Bo(:,idx),strain(:,idx),Bp(can,idx),phi,g);
 fprintf('20-2000 Hz base %.2f grms: max relative 3sigma %.3f mm, off-feature directional strain 3sigma %.0f ue; local normal can accel 1sigma %.1f/%.1f/%.1f g. Effective mass <=2kHz %.1f%%.\n',basegrms,3000*max(rmsdisp),3e6*max(rmsstrain),rmscan(1),rmscan(2),rmscan(3),100*sum(part(om<2*pi*2000).^2)/total);
 [~,ii]=max(rmsstrain); ns=length(x); loc=mod(ii-1,ns)+1; dirs=[0,90,45,-45]; direction=dirs(1+floor((ii-1)/ns));
 fprintf('Peak sampled 3sigma directional strain at (%+.0f,%+.0f) mm, %+.0f degrees to PCB X.\n',x(loc)*1000,y(loc)*1000,direction);
 if kadd>0
   T=Cs(:,idx)*phi; gR=kadd*g*sqrt(max(sum((T*cov).*T,2),0));
   fprintf('Guide reaction per station 20g range %.2f..%.2f N, random 3sigma maximum %.2f N.\n',min(rguide),max(rguide),3*max(gR));
 end
 if ci==1;f=fopen('nominal-modes.tsv','w');fprintf(f,'mode\tfrequency_Hz\teffective_mass_fraction\n');for k=1:12;fprintf(f,'%d\t%.5f\t%.8f\n',k,om(k)/(2*pi),part(k)^2/total);end;fclose(f);end
 if any(ci==[1 2 8 9 13])
   [p14,w14,part14]=eig_plate(km,M,L,C); [~,d14,s14,~,~]=plate_response(w14,part14,zeta,Bo,strain,Bp(can,:),p14,g);
   fprintf('p=14 independent refinement, f1 %.2f Hz, 3sigma %.3f mm and %.1f ue; strain shift vs p=12 %+.2f%%.\n',w14(1)/(2*pi),3000*max(d14),3e6*max(s14),100*(max(s14)/max(rmsstrain)-1));
 end

end
