% Axisymmetric magnetostatic field solve. Flux function u=r*A_theta [Wb].
% Weak form: integral (nu/r) grad(u).grad(v) dr dz = integral J_theta*v dr dz.
% Material B-H and force-displacement measurements are unavailable.
% Linear and two-slope material models quantify conditional force margins.
% Magnetic yoke/armature/copper pack CAD dimensions in mm; all else is air.
function a=stations(edges,h)
    a=edges(1);
    for j=2:length(edges)
        v=linspace(edges(j-1),edges(j),1+ceil((edges(j)-edges(j-1))/h));
        a=[a,v(2:end)];
    end
    a=a(:)*1e-3;
end
function [F,W]=field_case(gap,I,mur,h,far,knee,differential)
    if nargin<6
        knee=1e6; differential=mur;
    end
    mu0=4*pi*1e-7;
    r=stations([0 23.5 24 34 35.74 47.26 49 55 70.5 71 far],h);
    z=stations([-far/2 0 10 11.32 23.88 38.68 39.5 40 40+gap/2 40+gap 40+gap+.50 50+gap far*.75],h);
    nr=length(r); nz=length(z); n=nr*nz;
    dr=diff(r); dz=diff(z); rc=(r(1:end-1)+r(2:end))/2;
    zc=(z(1:end-1)+z(2:end))/2; [R,Z]=ndgrid(rc,zc);
    rr=R*1e3; zz=Z*1e3;
    yoke=(zz<10 & zz>0 & rr>24 & rr<71) | (zz>10 & zz<40 & ((rr>24 & rr<34)|(rr>49 & rr<55)));
    yoke=yoke | (rr>55 & rr<71 & zz>10 & zz<23.88);
    plate=(zz>40+gap & zz<50+gap & rr>23.5 & rr<70.5);
    coil=(rr>35.74 & rr<47.26 & zz>11.32 & zz<38.68);
    iron=yoke|plate; invmur=1./(1+(mur-1)*iron);
    area=dr*dz';
    % Each cell contributes two radial and two axial edge conductances.
    % One quarter of current source is assigned to each of four corners.
    ids=reshape(1:n,nr,nz); a=ids(1:end-1,1:end-1); b=a+1; c=a+nr; d=c+1;
    e1=[a(:);c(:);a(:);b(:)]; e2=[b(:);d(:);c(:);d(:)];
    rows=[e1;e1;e2;e2]; cols=[e1;e2;e1;e2];
    J=coil*(608*I/((47.26-35.74)*(38.68-11.32)*1e-6));
    f=J.*area/4;
    rhs=full(sparse([a(:);b(:);c(:);d(:)],ones(4*numel(a),1),[f(:);f(:);f(:);f(:)],n,1));
    % u=0 axis and distant box (decay); omit perforations/local steel fasteners.
    internal=ids(2:end-1,2:end-1); internal=internal(:); fi=rhs(internal);
    radial=(dr.^2)*ones(1,nz-1); axial=ones(nr-1,1)*(dz.^2)';
    dzgrid=ones(nr-1,1)*dz'; drgrid=dr*ones(1,nz-1);
    relax=min(.14,1.3*differential/mur);
    for iteration=1:400
        jac=area.*(invmur./(mu0*R));
        cr=jac./radial/2; cz=jac./axial/2;
        G=[cr(:);cr(:);cz(:);cz(:)];
        K=sparse(rows,cols,[G;-G;-G;G],n,n);
        red=K(internal,internal);
        sol=red\fi; residual=norm(red*sol-fi)/norm(fi);
        assert(residual<1e-5);
        u=zeros(n,1); u(internal)=sol; u=reshape(u,nr,nz);
        ua=u(1:end-1,1:end-1); ub=u(2:end,1:end-1);
        uc=u(1:end-1,2:end); ud=u(2:end,2:end);
        Br=-(uc-ua+ud-ub)./dzgrid./(2*R);
        Bz=(ub-ua+ud-uc)./drgrid./(2*R);
        B=sqrt(Br.^2+Bz.^2);
        % Monotone continuous two-slope B-H family. Secant nu is updated
        % with damping; check both the linear and constitutive residuals.
        beta=max(B,1e-12); Hmu0=min(beta,knee)/mur+max(beta-knee,0)/differential;
        trial=1+iron.*(Hmu0./beta-1);
        constitutive=max(max(abs(trial./invmur-1)));
        if constitutive<.002
            break;
        end
        invmur=exp((1-relax)*log(invmur)+relax*log(trial));
    end
    assert(constitutive<.002);
    % Stress across entire air plane; far truncation crossed above moving body.
    band=find(zc>40e-3 & zc<(40+gap)*1e-3);
    F=0;
    for j=1:length(band)
        k=band(j);
        F=F+pi/mu0*sum((Bz(:,k).^2-Br(:,k).^2).*rc.*dr)/length(band);
    end
    W=pi*sum(sum(J.*(ua+ub+uc+ud)/4.*area));
    integral=sum(sum(J.*area)); assert(abs(integral-608*I)<1e-6);
    B=sqrt(Br.^2+Bz.^2); vol=2*pi*R.*area;
    if abs(gap-.52)<1e-8 && abs(I-1.52)<1e-8 && mur==500 && knee<2 && h==3
        field_figure(r,z,B);
    end
    ironvol=sum(sum(vol.*iron));
    satfrac=sum(sum(vol.*iron.*(B>1.3)))/ironvol;
    fprintf('g %.3f mm I %.2f A mur %.0f h %.2f mm far %.0f mm nodes %d residual %.1e F %.1f N half_I_linkage %.6f J Lsec %.4f H steel>1.3T %.1f pct peak-cell %.2f T knee %.2f T post-mur %.0f iterations %d BH residual %.1e\n',gap,I,mur,h,far,n,residual,F,W,2*W/I^2,100*satfrac,max(max(B.*iron)),knee,differential,iteration,constitutive);
end
function field_figure(r,z,B)
    % Local radial section, in mm. Raw field cells retain the actual grid.
    f=fopen('field-section.svg','w'); assert(f>=0);
    fprintf(f,'<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="620" viewBox="0 0 1000 620"><rect width="1000" height="620" fill="white"/><g fill="#172a3a" font-family="Arial,sans-serif">');
    fprintf(f,'<text x="34" y="46" font-size="29" font-weight="bold">Brake flux density at end-of-life gap</text><text x="35" y="75" font-size="17">0.52 mm pole gap · 1.52 A pull · trial initial relative permeability 500 · knee 1.10 T</text>');
    fprintf(f,'<defs><clipPath id="window"><rect x="68" y="99" width="629" height="442"/></clipPath></defs><g clip-path="url(#window)">');
    pal=[240 246 249;196 223 231;125 192 208;64 157 183;28 116 156;22 78 125;68 57 113;135 52 89;195 66 67;235 103 58;252 154 73;255 202 118;255 229 166;255 242 197];
    for i=1:numel(r)-1
        for j=1:numel(z)-1
            r0=r(i)*1e3; r1=r(i+1)*1e3; z0=z(j)*1e3; z1=z(j+1)*1e3;
            if r0<76 && r1>2 && z0<54 && z1>2
                t=min(14,1+floor(B(i,j)*10)); rgb=pal(t,:);
                fprintf(f,'<rect x="%.3f" y="%.3f" width="%.3f" height="%.3f" fill="rgb(%d,%d,%d)"/>',68+8.5*(r0-2),541-8.5*(z1-2),8.5*(r1-r0)+.03,8.5*(z1-z0)+.03,rgb(1),rgb(2),rgb(3));
            end
        end
    end
    fprintf(f,'<g transform="translate(51 558) scale(8.5 -8.5)" fill="none" stroke="#142d39" stroke-width=".14"><path d="M24 0H71V23.88H55V40H49V10H34V40H24Z"/><rect x="23.5" y="40.52" width="47" height="10"/><rect x="35.74" y="11.32" width="11.52" height="27.36" stroke-dasharray=".65 .35"/></g></g><rect x="68" y="99" width="629" height="442" stroke="#344958" stroke-width="1" fill="none"/>');
    for tick=[10 20 30 40 50 60 70]
        fprintf(f,'<text x="%.1f" y="565" font-size="14" text-anchor="middle">%d</text>',68+8.5*(tick-2),tick);
    end
    for tick=[10 20 30 40 50]
        fprintf(f,'<text x="57" y="%.1f" font-size="14" text-anchor="end">%d</text>',545-8.5*(tick-2),tick);
    end
    fprintf(f,'<text x="383" y="598" font-size="16" text-anchor="middle">Radius (mm)</text><text transform="translate(25 330) rotate(-90)" text-anchor="middle" font-size="16">Axial position (mm)</text><text x="738" y="138" font-size="19" font-weight="bold">Flux density |B|</text>');
    for n=1:14
        rgb=pal(n,:); y=157+(14-n)*17;
        fprintf(f,'<rect x="738" y="%d" width="35" height="17" fill="rgb(%d,%d,%d)"/>',y,rgb(1),rgb(2),rgb(3));
        if mod(n,2)==0 || n==1
            fprintf(f,'<text x="785" y="%d" font-size="14">%.1f T</text>',y+13,(n-1)*.1);
        end
    end
    fprintf(f,'<text x="738" y="431" font-size="15">Solid lines outline iron.</text><text x="738" y="453" font-size="15">The dashed rectangle</text><text x="738" y="474" font-size="15">encloses the winding.</text><text x="738" y="521" font-size="14">Material response requires</text><text x="738" y="541" font-size="14">test data for the finished parts.</text></g></svg>');
    fclose(f);
end
[f0,w0]=field_case(.52,1.52,500,4,125);
[f1,w1]=field_case(.52,1.52,500,2,125);
[f2,w2]=field_case(.52,1.52,500,2,180);
[fa,wa]=field_case(.50,1.52,500,2,125);
[fb,wb]=field_case(.54,1.52,500,2,125);
Fwork=(wa-wb)/(.04e-3);
fprintf('Mesh sensitivity %.2f pct; domain sensitivity %.2f pct; constant-current virtual work %.1f N vs stress %.1f N (%.2f pct).\n',100*(f1-f0)/f1,100*(f2-f1)/f1,Fwork,f1,100*(Fwork-f1)/f1);
for g=[.08 .38 .52]
    I=1.52;
    if g<.1
        I=.57;
    end
    for mur=[200 1000]
        [f,w]=field_case(g,I,mur,3,125);
    end
end
% Nonlinear sensitivities. These are parameterized curves, not certified data.
% half_I_linkage is coenergy only when permeability is constant.
for g=[.06 .10 .52]
    I=.57;
    if g>.1
        I=1.52;
    end
    for initial_mu=[200 500 1000]
        [f,w]=field_case(g,I,initial_mu,3,125,1.10,30);
    end
end
% Interpolate between brackets for the source-design conservative 1033.4 N
% acceptance, which already includes 25% margin over maximum opposing load.
% Native field assumes physical uniform gap; unmodeled interfaces can add
% equivalent magnetic length. Keep mechanical stroke/wear limits independent.
for nonlinear=[0 1]
    gp=[.35 .36 .37 .38 .39 .40 .41 .42 .43 .44]; ff=zeros(1,numel(gp));
    for n=1:numel(gp)
        if nonlinear
            [val,other]=field_case(gp(n),1.52,200,4,125,1.10,30);
        else
            [val,other]=field_case(gp(n),1.52,200,3,125);
        end
        ff(n)=val;
    end
    for n=2:numel(gp)
        if ff(n)<1033.4 && ff(n-1)>=1033.4
            x=gp(n-1)+(gp(n)-gp(n-1))*(ff(n-1)-1033.4)/(ff(n-1)-ff(n));
            fprintf('1033.4 N crossing, nonlinear %d, mur 200: %.4f mm interpolated between %.2f (%.1f N) and %.2f (%.1f N).\n',nonlinear,x,gp(n-1),ff(n-1),gp(n),ff(n));
        end
    end
end
% Untrimmed controller troughs from ../brake-driver/thresholds.txt.
% Include before anyone accepts a nominal 5 percent current tolerance.
for g=[.10 .38 .52]
    I=1.4252;
    if g<.12
        I=.5231;
    end
    for initial_mu=[200 500]
        [f,w]=field_case(g,I,initial_mu,3,125,1.10,30);
    end
end
% Quasistatic field-to-electrics discharge at 0.06 mm smallest residual gap.
% Solve F(i) and lambda(i), then integrate d(lambda)/dt = -R_total*i
% along the descending branch. No hysteresis/eddy current is modeled.
% 80 N is an additive remanence stress assumption, not a measured result.
for mur=[200 500]
    currents=[.20 .28 .36 .44 .52 .60 .63 .70]; forces=zeros(size(currents)); linkage=zeros(size(currents));
    for n=1:numel(currents)
        [ft,half_i_lambda]=field_case(.06,currents(n),mur,4,125,1.10,30);
        forces(n)=ft; linkage(n)=2*half_i_lambda/currents(n);
    end
    for extra=[0 80]
        f_allowed=518.7-47.541-extra;
        for n=2:numel(currents)
            if forces(n)>f_allowed && forces(n-1)<=f_allowed
                i_drop=currents(n-1)+(f_allowed-forces(n-1))*(currents(n)-currents(n-1))/(forces(n)-forces(n-1));
                for peak=[.63 .70]
                    t=0;
                    for k=n:numel(currents)
                        i1=max(currents(k-1),i_drop); i2=min(currents(k),peak);
                        if i2>i1
                            ldiff=(linkage(k)-linkage(k-1))/(currents(k)-currents(k-1));
                            assert(ldiff>0);
                            t=t+ldiff*log(i2/i1)/(6.78+32.3);
                        end
                    end
                    fprintf('Closed-gap saturation model initial mur %.0f remanence allowance %.0f N initial %.2f A: threshold %.4f A, dump decay %.2f ms +5 switch +5.02 motion => %.2f ms torque onset.\n',mur,extra,peak,i_drop,t*1000,t*1000+10.02);
                end
            end
        end
    end
end
% Fine-grid crossover check and untrimmed pickup current. The included
% geometry is physical effective gap; permanent added material gaps reduce
% the mechanical-gap allowance and require a separately measured budget.
for I=[1.4252 1.52]
    gvec=[.34 .35 .36 .37 .40 .41 .42]; previous=0; lastg=0;
    for n=1:numel(gvec)
        g=gvec(n); [v,q]=field_case(g,I,200,2,125,1.10,30);
        if n>1 && previous>=1033.4 && v<1033.4
            x=lastg+(g-lastg)*(previous-1033.4)/(previous-v);
            fprintf('Refined nonlinear 2mm grid at current %.4f A: 1033.4 N crossover %.4f mm between %.2f (%.1f N) and %.2f (%.1f N).\n',I,x,lastg,previous,g,v);
        end
        previous=v; lastg=g;
    end
end
