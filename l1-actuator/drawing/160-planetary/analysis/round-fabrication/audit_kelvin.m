function audit_kelvin(layout_file)
% Textual layout geometry check complements the native filled-zone DRC.
s=fileread(layout_file); ph='UVW';fprintf('Phase  pickup P/N mm  routed signal copper P/N mm  vias P/N  signal layers P/N\n');
for k=1:3
    links=zeros(1,2);lengths=zeros(1,2);vias=zeros(1,2);lay={'',''};paths=cell(1,2);
    for j=1:2
        pol='PN';net=['KS_' ph(k) '_' pol(j)];r=sprintf('RK%d%s',k,pol(j)); measured='GND'; if j==1;measured=['LS_' ph(k)];end
        shunt=kelvin_footprint(s,sprintf('RS%d',k)); pick=kelvin_footprint(s,r);
        expect=regexp(shunt{4},['"' num2str(j) '" = ' measured '\b'],'once');assert(~isempty(expect));
        assert(contains(pick{4},['"1" = ' measured]) && contains(pick{4},['"2" = ' net]));
        % Correct for each footprint's actual rotation and the WSLP pad geometry.
        sh=shunt{1}+[-2.855*(-1)^(j-1),0]*kelvin_rotation_xy(shunt{2});
        pickup=pick{1}+[-.75,0]*kelvin_rotation_xy(pick{2});
        q=kelvin_segments(s,measured);best=inf;
        for i=1:numel(q)
            p=q{i};a=[str2double(p{3}) str2double(p{4})];b=[str2double(p{5}) str2double(p{6})];
            if strcmp(p{1},'F.Cu') && (norm(a-pickup)<1e-4 || norm(b-pickup)<1e-4)
                z=a; if norm(a-pickup)<1e-4; z=b;end
                delta=(z-sh)*kelvin_rotation_xy(-shunt{2});
                if abs(delta(1))<=.825 && abs(delta(2))<=1.84 && sign(delta(1))==(-1)^(j-1)
                    best=min(best,norm(a-b));
                end
            end
        end
        assert(best<2.1);links(j)=best;q=kelvin_segments(s,net);assert(~isempty(q));layers={};segs=zeros(numel(q),4);
        for i=1:numel(q)
            p=q{i}; layers{end+1}=char(p{1});segs(i,:)=[str2double(p{3}) str2double(p{4}) str2double(p{5}) str2double(p{6})];lengths(j)=lengths(j)+hypot(segs(i,1)-segs(i,3),segs(i,2)-segs(i,4));
        end
        assert(~any(strcmp(layers,'In1.Cu'))); list={'F.Cu','In2.Cu','In3.Cu','In4.Cu','B.Cu'};picked='';
        for il=1:numel(list);if any(strcmp(layers,list{il}));if ~isempty(picked);picked=[picked ','];end;picked=[picked char(list{il})];end;end
        paths{j}=segs;lay{j}=picked;vias(j)=numel(regexp(s,['(?m)^    via ' net ' ='],'match'));assert(vias(j)>=2);
    end
    fprintf('%s      %.3f/%.3f        %.2f/%.2f                   %d/%d       %s / %s\n',ph(k),links(1),links(2),lengths(1),lengths(2),vias(1),vias(2),char(lay{1}),char(lay{2}));
    [dp,pp]=kelvin_directed_gap(paths{1},paths{2});[dn,pn]=kelvin_directed_gap(paths{2},paths{1});maximum=dp;pt=pp;side='P';if dn>dp;maximum=dn;pt=pn;side='N';end
    fprintf('       XY worst nearest-centerline separation %.3f to %.3f mm (source %s at %.3f,%.3f); length difference %.2f mm.\n',maximum,maximum+.0501,side,pt(1),pt(2),abs(diff(lengths)));
end
fprintf('Copper length sums include fanout and any branches, exclude vertical via barrels and the 0 ohm component. Switching common-mode pickup and sampled current error require measurement on the built controller.\n');
end
function q=kelvin_segments(s,n)
 q=regexp(s,['(?m)^    track ' n ' = \{ layer = ([\w.]+), width = ([\d.]+), from = \[([-\d.]+), ([-\d.]+)\], to = \[([-\d.]+), ([-\d.]+)\]'],'tokens');
end
function p=kelvin_footprint(s,ref)
 r=regexp(s,['(?m)^    footprint ' ref ' = \{ package = "?([^", ]+)"?, at = \[([-\d.]+), ([-\d.]+)\]([^\n]*)'],'tokens','once');assert(~isempty(r));a=regexp(r{4},'rotation = ([-\d.]+)','tokens','once');angle=0;if ~isempty(a);angle=str2double(a{1});end;p={[str2double(r{2}) str2double(r{3})],angle,char(r{1}),char(r{4})};
end
function v=kelvin_rotation_xy(a)
 v=[cosd(a) sind(a);-sind(a) cosd(a)];
end

function [maximum,where]=kelvin_directed_gap(a,b)
maximum=-1;where=[0 0];dx=b(:,3)-b(:,1);dy=b(:,4)-b(:,2);den=max(dx.^2+dy.^2,1e-14);
for k=1:size(a,1)
  d=a(k,3:4)-a(k,1:2);n=max(1,ceil(norm(d)/.10));t=(0:n)'/n;
  xx=a(k,1)+d(1)*t;yy=a(k,2)+d(2)*t;
  ox=xx-b(:,1)';oy=yy-b(:,2)';v=max(0,min(1,(ox.*dx'+oy.*dy')./den'));
  closest=min(hypot(ox-v.*dx',oy-v.*dy'),[],2);[r,id]=max(closest);
  if r>maximum;maximum=r;where=[xx(id) yy(id)];end
end
end
