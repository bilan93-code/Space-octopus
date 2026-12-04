% Quasi-static opposed-pole magnetic/spring circuit, CAD and build-sheet inputs.
% Units SI except explicit mm for CAD dimensions and N/mm spring rates.
% No measured B-H, contact friction, nonmagnetic joints or force history available.
mu0=4*pi*1e-7; N=608; ns=6; faces=2; transmission=120*0.75;
Ai=0.96*pi*(34^2-24^2)*1e-6; Ao=0.96*pi*(55^2-49^2)*1e-6;
Ae=1/(1/Ai+1/Ao); As=min([Ai,Ao,0.96*2*pi*.029*.010]);
k=75500*1.8^4/(8*7.8^3*5.75); x0=2.90;
Fmin=6*k*.92*(x0-.12-.10)*.90-8;
fprintf('CAD applied gap 0.34...0.52 mm, released residual 0.06...0.10 mm; two pole faces in series.\n');
fprintf('N/mm per spring %.3f, minimum quasi-static clamp %.2f N.\n',k,Fmin);
fprintf('Friction proof at 440 Nm output: required mu %.4f, sliding torque at 330 Nm requires mu %.4f with assumed transmission.\n',440/(2*.037*Fmin*transmission),330/(2*.037*Fmin*transmission));
fprintf('Static output torque (Nm) for friction and aged/minimum spring count, omits tilt with failed spring\n');
for n=[5 6]
    for mu=[.10 .14 .20 .25]
        f=n*k*.92*(x0-.12-.10)*.90-8;
        fprintf('springs %d, mu %.2f, torque %.1f, 440 Nm margin %.3f\n',n,mu,2*.037*mu*f*transmission,2*.037*mu*f*transmission/440);
    end
end
% Sweep worst allowed stack, current lower tolerances; incremental compression
% follows actual armature travel from the applied stop. 1.25 margin allocation.
fprintf('Rows report required whole-steel-path mmf budget at 1.25x present spring force.\n');
for startgap=[.34 .38 .42 .52]
    for I=[.57 1.52]
        if I<1
            g=[.06 .08 .10];
        else
            g=linspace(.06,startgap,25);
        end
        spring=6*k*1.08*(x0+.12+startgap-g)+8;
        phi=sqrt(2*mu0*Ae*1.25*spring);
        mmf=N*I-phi.*((g+.015)*1e-3)/(mu0*Ae);
        phi_screen=min(1.30*As/1.15,mu0*Ae*(N*I-100)./((g+.015)*1e-3));
        force=phi_screen.^2/(2*mu0*Ae);
        fprintf('applied %.2f I %.2f, min force/opposition %.3f, min available iron At %.1f, peak required steel B %.3f T\n',startgap,I,min(force./spring),min(mmf),max(1.15*phi/As));
    end
end
% Stress assumptions outside the baseline; project acceptance remains 100 At,
% <=1.15 leakage, 1.30 T at limiting section and >=0.96 active pole area.
% Search corner interaction at the EOL starting point at the low pull current.
fstart=6*k*1.08*(x0+.12)+8; target=1.25*fstart;
fprintf('EOL pickup at 1.52 A, g=0.52 mm; boundaries assume uniform pole gaps.\n');
for dead=[.015 .035]
    for leak=[1.05 1.15 1.30]
        for steel_drop=[60 100 180]
            p=min(1.30*As/leak,mu0*Ae*(N*1.52-steel_drop)/((.52+dead)*1e-3));
            fprintf('parasitic %.3f mm leak %.2f iron %.0f At; force %.1f N, allocated margin %.3f\n',dead,leak,steel_drop,p^2/(2*mu0*Ae),p^2/(2*mu0*Ae*target));
        end
    end
end
% Current below which the remaining axial magnetic attraction cannot balance
% weakest return springs at released stop, given allocated *extra holding*
% remanent force. Use ideal infinite-permeability steel with zero dead gap
% and no loss: maximizes static current force at the fixed gap if fringing
% is adequately bounded; this is a sensitivity, not a certified force bound.
fprintf('Model threshold current by residual pole gap and remanent/drag allowance\n');
for g=[.06 .08 .10]
    for residual=[0 80 240]
        returnforce=6*k*.92*(x0-.12-.10+.24)*.90-8;
        I_drop=(g*1e-3/N)*sqrt(2*(returnforce-residual)/(mu0*Ae));
        fprintf('gap %.2f mm residual %.0f N: current %.4f A, min spring return %.1f N\n',g,residual,I_drop,returnforce);
    end
end
