% Native RunMat 0.7.2. Run in this directory. Geometry in mm.
board=fileread('../../../electronics/controller.circuit.layout');
lf={'F.Cu','In1.Cu','In2.Cu','In3.Cu','In4.Cu','B.Cu'};
z=[0 .2125 .4775 1.2125 1.4775 1.6900];  % layer midplanes downward from F.Cu midplane
outnames={'DRV_UH','DRV_UL','DRV_VH','DRV_VL','DRV_WH','DRV_WL'};
retnames={'PH_U','KS_U_P','PH_V','KS_V_P','PH_W','KS_W_P'};
forwardpins=[6 8 15 13 16 18]; returnpins=[7 9 14 12 17 19];
uc=pose(board,'U1'); assert(isequal(uc,[0 13 180]));
f=fopen('gate-loops.csv','w'); v=fopen('gate-path-vertices.csv','w');
fprintf(f,'device,drive_pin,return_pin,forward_trace_mm,return_driver_trace_mm,pickoff_trace_mm,shared_source_power_trace_mm,forward_plus_return_trace_mm,forward_vias,return_vias,forward_vertical_mm,return_vertical_mm,forward_return_mean_nearest_mm,forward_return_peak_nearest_mm,fraction_forward_outside_1mm,polygon_signed_projected_area_magnitude_mm2,remaining_forward_plane_gap_mm\n');
fprintf(v,'device,path,vertex,x_mm,y_mm,depth_from_F_mid_mm\n');
% Existing copper-reference-gap diagnostic, separately calculated by RunMat PCB checks.
gaps=fileread('../../round-fabrication/return-path-results.txt');
for j=1:6
  row=pose(board,sprintf('Q%d',j)); q=row(1:2); assert(row(3)==0); gate=q+[-2.54 0]; source=q+[2.54 0];
  row=pose(board,sprintf('RG%d',j)); rg=row(1:2); assert(row(3)==90); rgIn=rg+[0 -.825]; rgOut=rg+[0 .825];
  drv=outnames{j}; rr=retnames{j}; a=qfnpin(uc(1:2),forwardpins(j)); b=qfnpin(uc(1:2),returnpins(j));
  op=route(board,drv,a,rgIn,lf,z,false,false); gp=route(board,strrep(drv,'DRV_','G_'),rgOut,gate,lf,z,true,false);
  out=[op;gp]; oil=trace_distance(op)+trace_distance(gp); nout=sum(abs(diff(op(:,3)))>.0001);
  white=0; shared=0; junc=[];
  if mod(j,2)==1
    rp=route(board,rr,b,source,lf,z,true,true); ret=rp;
  else
    phase=ceil(j/2); row=pose(board,sprintf('RK%dP',phase)); rk=row(1:2); d=[cosd(row(3)) sind(row(3))]*.750;
    rk2=rk+d; rk1=rk-d; row=pose(board,sprintf('RS%d',phase)); sh=row(1:2)+[0 2.855];
    % LS high-current stem ends at pad centre. The narrow takeoff enters on
    % its inside edge. Join these points over the copper land for the drawing.
    pnet=['LS_' char(rr(4))]; edge=track_ends(board,pnet,'0.210');
    assert(norm(edge(3:4)-rk1)<.001); junc=edge(1:2);
    narrow=route(board,pnet,junc,rk1,lf,z,false,false);
    stem=route(board,pnet,source,sh,lf,z,false,false);
    rp=route(board,rr,b,rk2,lf,z,false,false);
    % ideal RK chip and pad-area chord are included in drawn loop, outside reported copper lengths.
    ret=[rp;flipud(narrow);flipud(stem)]; white=trace_distance(narrow); shared=trace_distance(stem);
  end
  nv=sum(abs(diff(rp(:,3)))>.0001); retlen=trace_distance(rp);
  loop=[out;flipud(ret);out(1,:)]; area=abs(sum(loop(1:end-1,1).*loop(2:end,2)-loop(2:end,1).*loop(1:end-1,2)))/2;
  [mean_dist,peak_dist,far_fraction]=path_proximity(out,ret);
  g=regexp(gaps,['`' drv '`[^\n]*runs ([0-9.]+) mm'],'tokens'); gsum=0;for k=1:numel(g);gsum=gsum+str2double(g{k}{1});end
  fprintf(f,'Q%d,%d,%d,%.4f,%.4f,%.4f,%.4f,%.4f,%d,%d,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f\n',j,forwardpins(j),returnpins(j),oil,retlen,white,shared,oil+retlen+white+shared,nout,nv,sum(abs(diff(op(:,3)))),sum(abs(diff(rp(:,3)))),mean_dist,peak_dist,far_fraction,area,gsum);
  paths={out,ret}; names={'OUT','RETURN'};
  for side=1:2; p=paths{side}; for k=1:size(p,1);fprintf(v,'Q%d,%s,%d,%.4f,%.4f,%.4f\n',j,names{side},k,p(k,:));end;end
end
fclose(f);fclose(v);
function q=pose(text,ref)
  s=regexp(text,['(?m)^    footprint ' ref ' = [^\n]*'],'match','once');assert(~isempty(s));
  a=regexp(s,'at = \[([-0-9.]+), ([-0-9.]+)\], rotation = ([-0-9.]+)','tokens','once');q=zeros(1,3);for k=1:3;q(k)=str2double(a{k});end
end
function p=qfnpin(c,k)
  if k<=10;p=c+[2.9 (k-5.5)*.5];else;p=c+[(15.5-k)*.5 2.9];end
end
function e=track_ends(txt,n,w)
  row=regexp(txt,['(?m)^    track ' n ' = [^\n]*width = ' w ',[^\n]*'],'match','once');row=char(row);s=strfind(row,'from = [');e=sscanf(row(s(1)+8:end),'%f, %f], to = [%f, %f]')';assert(numel(e)==4);
end
function l=trace_distance(p)
  d=diff(p(:,1:2));l=sum(sqrt(sum(d.^2,2)));
end
function p=route(txt,n,startp,endp,layers,z,thpin,thin)
  tracks=regexp(txt,['(?m)^    track ' n ' = [^\n]+'],'match'); vias=regexp(txt,['(?m)^    via ' n ' = [^\n]+'],'match');
  t=zeros(0,7);via=zeros(0,2);nodes=zeros(0,3);
  for k=1:numel(tracks)
    s=char(tracks{k});a=strfind(s,'from = [');xy=sscanf(s(a(1)+8:end),'%f, %f], to = [%f, %f]')';
    a=strfind(s,'width = ');w=sscanf(s(a(1)+8:end),'%f',1);
    if ~thin || w<=.40
    a=regexp(s,'layer = ([A-Za-z0-9.]+),','tokens','once');lay=find(strcmp(layers,a{1}),1);t(end+1,:)=[xy(1:2) z(lay) xy(3:4) z(lay) w];
    end
  end
  for k=1:numel(vias);s=char(vias{k});a=strfind(s,'at = [');xy=sscanf(s(a(1)+6:end),'%f, %f')';via(end+1,:)=xy(1:2);end
  raw=round([t(:,1:3);t(:,4:6)]*1e5)/1e5;
  [nodes,ia,ib]=unique(raw,'rows'); num=size(nodes,1); legs=size(t,1); edges=inf(num,num);
  for k=1:legs;i=ib(k);j=ib(k+legs);value=norm(nodes(i,:)-nodes(j,:));edges(i,j)=value;edges(j,i)=value;end
  for k=1:size(via,1)
    ids=find(sum(abs(nodes(:,1:2)-via(k,:)),2)<.00001);
    for i=1:numel(ids);for j=i+1:numel(ids);x=ids(i);y=ids(j);edges(x,y)=abs(nodes(x,3)-nodes(y,3));edges(y,x)=edges(x,y);end;end
  end
  sta=find(sum(abs(nodes-[startp 0]),2)<.00003,1); tar=find(sum(abs(nodes(:,1:2)-endp),2)<.00003);
  if ~thpin;tar=tar(abs(nodes(tar,3))<.00001);end
  assert(~isempty(sta)&&~isempty(tar),sprintf('%s start/target absent',n));
  prev=zeros(num,1);dist=inf(num,1);pending=true(num,1);dist(sta)=0;
  for k=1:num
    x=dist;x(~pending)=inf;[cost,cur]=min(x);if isinf(cost),break;end;pending(cur)=false;
    vals=cost+edges(cur,:)'; improve=(vals<dist);dist(improve)=vals(improve);prev(improve)=cur;
  end
  [value,idx]=min(dist(tar));assert(isfinite(value),sprintf('unconnected at exact copper vertices %s',n));idx=tar(idx);ids=idx;
  while idx~=sta; idx=prev(idx);ids=[idx;ids];end;p=nodes(ids,:);
end
function [avg,peak,far]=path_proximity(f,r)
  % Sample forward trace/chip in 3D every <=0.25mm; nearest point on any return segment.
  % Weight by forward 3D length. Includes pad-tip fanouts, vertical transfers and in-package pad chords only at RG/RK.
  a=r(1:end-1,:);delta=diff(r);d2=sum(delta.^2,2);d2=max(d2,1e-14);total=0;sumd=0;peak=0;far=0;
  for k=1:size(f,1)-1
    d=f(k+1,:)-f(k,:);len=norm(d);count=max(1,ceil(len/.25)); step=len/count;
    for m=1:count
      pos=f(k,:)+d*((m-.5)/count);s=min(1,max(0,sum((pos-a).*delta,2)./d2));best=sqrt(min(sum((a+s.*delta-pos).^2,2)));
      sumd=sumd+step*best;peak=max(peak,best);if best>1;far=far+step;end;total=total+step;
    end
  end
  avg=sumd/total;far=far/total;
end
