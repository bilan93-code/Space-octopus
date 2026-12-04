% Nominal rigid backlash of the modeled 160:1 gearbox; angles in degrees.
% Run from drawing/160-planetary/analysis using RunMat.
source=fileread('../planetary/build_planetary.m');
report=fileread('../planetary/mesh-sweep.txt');
stages=regexp(report,'(?m)^S([1-3]) ([0-9]+)/([0-9]+)/([0-9]+) m ([0-9.]+)','tokens');
gaps=regexp(report,'Full pitch backlash ([0-9.]+) mm','tokens');
assert(numel(stages)==3 && numel(gaps)==3);
sun=zeros(1,3); planet=sun; ring=sun; module=sun; backlash=sun;
for k=1:3
    token=stages{k};
    assert(str2double(token{1})==k);
    sun(k)=str2double(token{2}); planet(k)=str2double(token{3});
    ring(k)=str2double(token{4}); module(k)=str2double(token{5});
    backlash(k)=str2double(gaps{k}{1});
end
ratio=1+ring./sun;
assert(all(ring==sun+2*planet) && abs(prod(ratio)-160)<1e-10);
rs=sun.*module/2; rr=ring.*module/2;
reflected_by=[prod(ratio(2:3)),ratio(3),1];
% Each planet path has one external and one internal pitch-line gap.
carrier_play=(backlash+backlash)./(rs+rr)*180/pi;
to_joint=carrier_play./reflected_by;
fprintf('Rigid reversal budget at nominal geometry. All listed angles span both flanks.\n');
fprintf('Stage   per-mesh clearance (mm)   local carrier (deg)   joint contribution (deg)\n');
for k=1:3
    fprintf('%5d   %23.4f   %19.6f   %24.6f\n',k,backlash(k),carrier_play(k),to_joint(k));
end

male_token=regexp(source,"hex\(f,'hex',([0-9.]+)\)",'tokens','once');
female_tokens=regexp(source,"hex\(f,'(?:coupling|drive)',([0-9.]+)\)",'tokens');
assert(numel(female_tokens)==2 && numel(male_token)==1);
male=str2double(male_token{1});
female=[str2double(female_tokens{1}{1}),str2double(female_tokens{2}{1})];
assert(all(female>=male & female<=male/cos(pi/6)));
% Centered regular hex: a male vertex contacts a female flat on each side.
hex_half=pi/6-acos((female/male)*cos(pi/6));
hex_play=2*hex_half*180/pi;
hex_out=hex_play./reflected_by(1:2);
fprintf('Interstage hex, %.2f mm male across flats.\n',male);
fprintf('Coupling  female across flats (mm)   local hex (deg)   joint contribution (deg)\n');
for k=1:2
    fprintf('%8d  %23.2f   %15.6f   %24.6f\n',k,female(k),hex_play(k),hex_out(k));
end
total=sum(to_joint)+sum(hex_out);
fprintf('Gear teeth at output %.6f deg. Couplings at output %.6f deg.\n',sum(to_joint),sum(hex_out));
fprintf('Combined full nominal reversal %.6f deg (%.4f arcmin).\n',total,60*total);
fprintf('Equivalent motion at 1 m radius %.3f mm.\n',1000*total*pi/180);
fprintf('Excludes input key and output fit, bearing clearance, compliance, friction, temperature and wear.\n');
