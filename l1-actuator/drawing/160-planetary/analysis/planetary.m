% Three fixed-ring simple spur stages. Units are mm, N, Nm, rpm and MPa.
clear
Zs=[24 24 30]; Zp=[36 36 66]; Zr=[96 96 162];
m=[1.25 1.25 0.80]; b=[12 18 26]; pin=[10 12 16]; Np=3;
alpha=20*pi/180; ratio=1+Zr./Zs;
Rsun=m.*Zs/2; Rplanet=m.*Zp/2; Rring=m.*Zr/2;
a=Rsun+Rplanet; assert(all(Zr==Zs+2*Zp));
assembly_index=(Zs+Zr)/Np; assert(all(assembly_index==round(assembly_index)));
planet_gap=2*a*sin(pi/Np)-m.*(Zp+2);
assert(all(planet_gap>0) && prod(ratio)==160);
fprintf('GEOMETRY  sun/planet/ring fixed ring, 3 evenly spaced planets, 20 deg zero shift.\n');
for s=1:3
    rs=Rsun(s); rp=Rplanet(s); rr=Rring(s); mm=m(s);
    pb=pi*mm*cos(alpha); center=a(s);
    LaS=sqrt((rs+mm)^2-(rs*cos(alpha))^2);
    LaP=sqrt((rp+mm)^2-(rp*cos(alpha))^2);
    LaR=sqrt((rr-mm)^2-(rr*cos(alpha))^2);
    eps_ext=(LaS+LaP-center*sin(alpha))/pb;
    eps_int=(LaP-LaR+center*sin(alpha))/pb;
    rim=(150-2*(rr+1.25*mm))/2;
    rim_ratio=rim/(2.25*mm);
    fprintf('S%d %d/%d/%d, ratio %.3f, module %.2f b %.1f; pitch diameters %.2f/%.2f/%.2f; centers %.2f; min planet-tip clearance %.3f; index %.0f; contact ratios external/internal %.3f/%.3f; ring root radial rim %.2f (%.2f tooth depths before holes).\n',s,Zs(s),Zp(s),Zr(s),ratio(s),mm,b(s),2*rs,2*rp,2*rr,center,planet_gap(s),assembly_index(s),eps_ext,eps_int,rim,rim_ratio);
    assert(eps_ext>1.3 && eps_int>1.3 && Zs(s)>2/sin(alpha)^2);
end
n_out=1; T_out=220; eta_stage=0.94;
Tin=zeros(1,3); Tout=zeros(1,3); ns=zeros(1,3); nc=zeros(1,3);
torque=T_out; speed=n_out; h=5*365.25*24;
fprintf('MOVING rated case, eta=%.2f per stage (unverified)\n',eta_stage);
for s=3:-1:1
    Tout(s)=torque; nc(s)=speed;
    Tin(s)=torque/(ratio(s)*eta_stage); ns(s)=speed*ratio(s);
    nplanet_rel=-(ns(s)-speed)*Zs(s)/Zp(s);
    Ploss=Tin(s)*ns(s)*2*pi/60-Tout(s)*nc(s)*2*pi/60;
    fprintf('S%d sun %.2f rpm / %.3f Nm -> carrier %.2f rpm / %.3f Nm; housing reaction %.3f Nm; loss %.3f W. Pin bearing speed %.3f rpm, %.3f million revs in %.0f h.\n',s,ns(s),Tin(s),nc(s),Tout(s),Tout(s)-Tin(s),Ploss,abs(nplanet_rel),abs(nplanet_rel)*60*h/1e6,h);
    torque=Tin(s); speed=ns(s);
end
assert(abs(Tin(1)*ns(1)/T_out-1/eta_stage^3)<1e-10);
% Tooth sharing: peak planet at 1.40x ideal plus 1.25 operating/mesh load.
% Hertz pitch-point line contact, steel on steel, no beneficial tooth pair
% sharing, Lewis 20-degree full-depth external teeth. Input side full load
% applied to both meshes as a conservative first-order rolling-force screen.
Eprime=1/(2*(1-0.30^2)/210000);
Kgamma=1.40; Kapplication=1.25; gap_to_outer_support_mm=4;
fprintf('TOOTH AND PIN SCREEN K_gamma=1.40 and K_application=1.25; one tooth pair assumed per loaded planet.\n');
for factor=[1 2]
    for s=1:3
        rs=Rsun(s); rp=Rplanet(s); rr=Rring(s); w=b(s); mm=m(s);
        Ft=1000*factor*Tin(s)/(Np*rs)*Kgamma*Kapplication;
        Fn=Ft/cos(alpha); Ys=0.484-2.87/Zs(s); Yp=0.484-2.87/Zp(s);
        lewis_s=Ft/(w*mm*Ys); lewis_p=Ft/(w*mm*Yp);
        Re_sp=sin(alpha)/(1/rs+1/rp);
        Re_pr=sin(alpha)/(1/rp-1/rr);
        p_sp=sqrt(Fn*Eprime/(pi*w*Re_sp)); p_pr=sqrt(Fn*Eprime/(pi*w*Re_pr));
        Fpin=2*Fn; L=w+gap_to_outer_support_mm; Mpin=Fpin*L/4;
        sigpin=32*Mpin/(pi*pin(s)^3);
        delta=Fpin*L^3/(48*210000*(pi*pin(s)^4/64));
        % Full-load idealized L10 dynamic load rating needed per planet bearing
        % if one bearing carries Fpin and the gearbox runs continuously (ball p=3).
        nrel=abs((ns(s)-nc(s))*Zs(s)/Zp(s));
        Cball=Fpin*(60*nrel*h/1e6)^(1/3);
        fprintf('Output %.0fNm S%d per planet Ft %.1f N, peak line pressure %.1f/%.1f MPa ext/int, Lewis sun/planet %.1f/%.1f MPa; pin force <=%.0f N, simply supported bending %.1f MPa / defl %.4f mm; ball-equivalent required C %.0f N if sustained.\n',factor*T_out,s,Ft,p_sp,p_pr,lewis_s,lewis_p,Fpin,sigpin,delta,Cball);
    end
end
% Moving efficiency and static holding transfer are distinct empirical inputs.
fprintf('MOTOR / THERMAL & STATIC BRAKE SENSITIVITIES\n');
Kt=0.252*0.90; Rll=0.083*1.10*(1+0.00393*75); Po=T_out*n_out*2*pi/60;
for estage=[0.89 0.92 0.94 0.96 0.98]
    eta=estage^3; Tmot=T_out/(prod(ratio)*eta); I=Tmot/Kt; pcu=1.5*Rll*I^2;
    fprintf('Moving eta stage %.3f total %.4f: motor %.3f Nm / %.3f Arms; gear heat %.3f W; hot winding Cu %.3f W.\n',estage,eta,Tmot,I,Po*(1/eta-1),pcu);
end
for static_floor=[0.55 0.65 0.75 0.85]
    Tm=T_out/(160*static_floor); I=Tm/Kt;
    Tproof=2*Tm; reserve=7.036/Tproof;
    fprintf('Static floor %.2f: powered %.3f Arms, peak leg %.3f A, hot Cu %.3f W; motor-side 2x brake proof %.3f Nm / 7.036Nm candidate ratio %.3f.\n',static_floor,I,sqrt(2)*I,1.5*Rll*I^2,Tproof,reserve);
end
% The moving load-path case above is distinct from this static 440 Nm proof.
% Two distributions have the same total static transmission floor of 0.75.
fprintf('440 Nm static external proof; stage 3 tooth and pin envelopes.\n');
for f3=[0.75^(1/3) 0.75]
    T3=2*T_out/(ratio(3)*f3);
    F3=1000*T3/(Np*Rsun(3))*Kgamma*Kapplication;
    N3=F3/cos(alpha); R3=sin(alpha)/(1/Rsun(3)+1/Rplanet(3));
    p3=sqrt(N3*Eprime/(pi*b(3)*R3));
    l3=F3/(b(3)*m(3)*(0.484-2.87/Zs(3)));
    fprintf('Static S3 transfer %.4f, input %.3f Nm, Ft %.1f N, ext Hertz %.1f MPa, sun Lewis %.1f MPa; pin force <=%.0f N.\n',f3,T3,F3,p3,l3,2*N3);
end
fprintf('Reducer carrier + annulus reactions, assembly fits, rated life, vacuum friction and dropout cannot be certified from nominal pitch geometry.\n');
