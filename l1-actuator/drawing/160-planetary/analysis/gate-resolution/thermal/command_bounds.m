% Existing firmware ceiling, supportable torque, sensor offset and angular allowance.
m=readmatrix('torque-inputs.csv');cmd0=11.432;kt=.2268;
for j=1:4
 drag=(m(j,1)==2)*.010;
 unguarded=(kt*cmd0/sqrt(2)-drag)*160*m(j,2);
 g=.005;e=(4/3)*.192527;qmin=cmd0*(cosd(5)-g/(1-g))-e/(1-g);
 minT=(kt*qmin/sqrt(2)-drag)*160*m(j,2);
 fprintf('Mode %d eta %.6f: existing cap 11.432 Apk supports %.3f Nm ideal, %.3f Nm with error allocation; requested guarded %.3f Apk.\n',m(j,1),m(j,2),unguarded,minT,m(j,5));
end
tip=.30e-3;kcu=390;L=.020;w=.008;At=.006*.006;tiso=.3e-3;kiso=3;
cu=L/(kcu*w*tip);ins=tiso/(kiso*At);reserve=40-cu-ins;par=8.854e-12*4*At/tiso*1e12;
fprintf('Alternate tile strap copper %.2f K/W, isolator bulk %.2f K/W, left within 40K/W tile deliverable %.2f K/W; ideal first-order capacitance %.2f pF. Real contact/creepage/common-mode tests required.\n',cu,ins,reserve,par);

% Real reserved collector geometry: a stepped, monolithic single-net coin.
neck=.0015/(390*.0016*.0012);spread=.0025/(390*.007*.0012);
through=.0018/(390*.005*.005);al=.0065/(167*.008*.008);pad=.0003/(6*.008*.008);
fprintf('Drain neck %.3f plus spread %.3f K/W, spare to 3.0 %.3f; through-plane Cu %.3f + Al %.3f + insulator %.3f K/W, spare to 3.5 %.3f.\n',neck,spread,3-neck-spread,through,al,pad,3.5-through-al-pad);
% The populated mask exposes two 3.4x2.1 mm pressure pads.
area=2*.0034*.0021; hsCu=.0018/(390*2*.000004);hsAl=.0065/(167*area);
cerSh=.0004/(100*area);filmSh=2*.00003/(5*area);shift=sqrt(.635^2+1.225^2)*1e-3;
headLateral=shift/(390*2*.0012*.0006);
fprintf('Stepped coin head extra bounding lateral path %.4f mm, 1.20×0.60 mm cross section per polarity: %.3f K/W common. Residual for contacts, element and solder with this added %.3f K/W.\n',1000*shift,headLateral,8-hsCu-hsAl-cerSh-filmSh-headLateral);
fprintf('Actual 3.4x2.1mm split pads and new through-inserts: through-Cu %.3f Al %.3f AlN %.3f two films %.3f K/W; spare to 8.0 including element, solder and contacts %.3f.\n',hsCu,hsAl,cerSh,filmSh,8-hsCu-hsAl-cerSh-filmSh);
plateCu=.000025;barrel=pi*(.00032+plateCu)*plateCu;via=.0018/(390*12*barrel);via6=2*via;
traceA=.0032/(390*.000070*.0016);traceB=.0048/(390*.000070*.0033);
fprintf('25um plated twelve and six 0.32mm holes alone %.3f/%.3f K/W; cold-side 70um trace segments %.3f+%.3f=%.3f K/W. Larger lead barrel and board spreading are parallel. Plated-only sensitivity 125K/W drain-to-land and 25K/W shunt element-to-plate.\n',via,via6,traceA,traceB,traceA+traceB);
A=39.662e-6;cer=.0005/(100*A);film=2*.00005/(3*A);post=.017/(390*2*pi*.003^2);
fprintf('Enhanced junction-to-rail 2.5 K/W target: junction-case 0.4, AlN %.3f, two interface films %.3f, remaining %.3f. Pair of solid 6mm Cu posts 17mm long %.3f K/W, remaining %.3f for joints/spreading to 1.5.\n',cer,film,2.5-.4-cer-film,post,1.5-post);
