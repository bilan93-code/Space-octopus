% Mechanical screens for cap capture, M4 terminals, fasteners, fixture and CTE.
g=9.80665; mc=.020; hcan=.022; dw=.0008; dlead=.0075;
for ag=[20 60 300]
 F=mc*ag*g; moment=F*hcan; sig=16*moment/(pi*dw^3); couple=moment/dlead;
 fprintf('%3d g on worst 20 g cap: F %.3f N, moment %.4f Nm, two bare 0.8 mm leads weak-axis %.0f MPa, lead-pair axial couple %.2f N.\n',ag,F,moment,sig/1e6,couple);
end
fprintf('At nominal 14g and 20g weak-axis screen %.0f MPa. No alloy yield/fatigue rating assumed for leads.\n',16*.014*20*g*hcan/(pi*dw^3*1e6));
% Assume max 300g proof on each cap and max 100g on support kit. Envelope loads in separate axes.
capF=mc*300*g; kitM=.080; plateM=.0364; kitF=kitM*100*g; total=3*capF+kitF;
% Four pillars, credit only two in direction of load, all upper mass plus each cap.
L=.0362; Eal=69e9; I=pi*(.0076^4-.0032^4)/64; postF=total/2;
sigPost=postF*L*.0038/I; dPost=postF*L^3/(3*Eal*I);
Apost=pi*(.0076^2-.0032^2)/4; boltArea=5.03e-6;
fprintf('Total clamp load %.2f N (3 cans at 300g, whole 80g upper kit at 100g). Two-post share %.2f N, tube %.1f MPa, %.3f mm tip, M3 fastener direct tension/shear %.1f MPa.\n',total,postF,sigPost/1e6,1000*dPost,postF/boltArea/1e6);
% A conservative load path uses the most distant nearest support, and 8mm net effective strip width.
can=[-19 40;18 40;45 22]; mount=[63 0;31.5 54.5596;-31.5 54.5596;-63 0]; arm=0;
for i=1:3; sep=hypot(mount(:,1)-can(i,1),mount(:,2)-can(i,2)); arm=max(arm,min(sep)/1000);end
b=.008;t=.004; extra=plateM*100*g/3; P=capF+extra; Id=b*t^3/12;
sigDeck=6*P*arm/(b*t^2); dDeck=P*arm^3/(3*Eal*Id); kt=1.5; allow=160e6;
fprintf('Deck at %5.2f mm from nearest support; effective strip 8mm x 4mm, force %.2f N incl 1/3 deck, nominal %.1f MPa (Kt=1.5 => %.1f), defl %.3f mm, conditional allowable margin %.2f. Post allowable margin %.2f.\n',1000*arm,P,sigDeck/1e6,kt*sigDeck/1e6,1000*dDeck,allow/(kt*sigDeck)-1,allow/sigPost-1);
% Side load can rock between lower electrical termination and upper capture at z~50. Local z from board at 13.8.
hlo=(25.75-13.8)/1000; hhi=(51.75-13.8)/1000; fSide=capF*(hcan-hlo)/(hhi-hlo); fBottom=capF-fSide;
% Fit control and closed-can rim pressure. Conservative side projected bearing contact: half nominal area.
Prad=max(fSide/(0.5*.016*.0055),fBottom/(0.5*.016*.0045)); Ptop=capF/(pi*(.008^2-.00725^2));
fprintf('Two capture bands at %.2f and %.2f mm above laminate: 300g lateral can inertia %.2f N, upper reaction %.2f N, lower %.2f N. Half-projected liner pressure %.2f MPa; peak axial outer-rim mean %.2f MPa.\n',1000*hlo,1000*hhi,capF,fSide,fBottom,Prad/1e6,Ptop/1e6);
Pbottom=capF/(pi*(.008^2-.0075^2));fprintf('Axial load toward board into detachable lower rolled-rim stop: %.2f MPa mean contact, nominal 0.20mm axial travel, %.2f mm2 contact area.\n',Pbottom/1e6,pi*(8^2-7.5^2));
Lguide=(50-25.75)/1000; Iguide=pi*(.0094^4-.00856^4)/4; fprintf('Lower PEEK guide treated as cantilever, E=2.5GPa, lower band reaction: %.2f MPa bending and %.3f mm tip.\n',fBottom*Lguide*.0094/Iguide/1e6,1000*fBottom*Lguide^3/(3*2.5e9*Iguide));
% Both bearing bands must engage without transferring the bending moment into leads.
for mlug=[.006 .016 .036]
 F=mlug*60*g; M=F*.022; fprintf('M4 terminal with %.0fg local total at 60g, 22mm lever: %.2f N, %.3f Nm.\n',mlug*1000,F,M);
end
T=1.2; gauge=.009; fprintf('M4 published tightening torque %.2f Nm: tooling couple %.0f N on 9mm span; at 8 equally sharing posts and r=4mm, ideal tangential %.1f N/post.\n',T,T/gauge,T/(8*.004));
% 65K mission baseplate swing. Locations with one fully fixed bolt can see 126 mm baseline.
da=(23.6-13)*1e-6;DT=65;epsilon=da*DT; fprintf('65K Al-FR4 mismatch %.0f ue, R63 shift %.3fmm, diametric 126 mm %.3fmm, fully stuck equibiaxial stress %.2f MPa (E20GPa nu .16).\n',epsilon*1e6,1000*.063*epsilon,1000*.126*epsilon,20e9*epsilon/(1-.16)/1e6);
nominal=.5*(3.2-3.0);worst=.5*(3.10-3.00);fprintf('M3 hole radial free %.2f mm nominal; trial 3.10mm actual leaves %.2f mm, nominal residual with single fixed datum %.3f, worst %.3f mm before manufacturing/registration.\n',nominal,worst,nominal-126*epsilon,worst-126*epsilon);
fprintf('At 200N preload per standoff: mean post-foot compression %.2f MPa. 6 x 200N at friction .15 permits %.0fN nominal shear before slip; true mixed support at temperature unknown.\n',200/Apost/1e6,6*200*.15);
% Cold plate own mass and simplified full-annulus support response.
a=.069;t=.005;nu=.33; mp=2700*pi*(.071^2-6*.0016^2)*t; mt=mp+.20+.080; D=Eal*t^3/(12*(1-nu^2));q=mt*20*g/(pi*a^2); wc=q*a^4/(64*D);ws=wc*(5+nu)/(1+nu);
fprintf('5mm Al cold plate %.3fkg; uniform smear of plate+200g board+80g kit at 20g: perfect clamped/simple support R69, w(0) %.4f/%.4f mm. 5K through thickness curvature sag %.3f mm.\n',mp,1000*wc,1000*ws,1000*23.6e-6*5/t*a^2/2);
