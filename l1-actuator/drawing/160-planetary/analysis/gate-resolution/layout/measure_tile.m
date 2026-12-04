% Ordered copper paths for local gate and supplies. Read the actual routed native board.
b=regexprep(char(fileread('gate_tile.circuit.layout')),'[ \t]','');lay={'F.Cu','In1.Cu','In2.Cu','B.Cu'};z=[0 .195 .610 .805];
nets={'GATE','OUT','GATE','GND_VEE','KSOURCE','VPOS','GND_VEE','VPOS','GND_VEE','GATE','DISCH','OUT','GATE','KSOURCE','GATE','KSOURCE','GATE','GND_VEE'};
names={'clamp U1.7 to gate J3.1','turn-on OUT U1.6 to RON.1','turn-on RON.2 to gate J3.1','return U1.8 to C4.2','return C4.1 to source J3.2','small bypass U1.5 to C2.1','small bypass U1.8 to C2.2','bulk bypass U1.5 to C3.1','bulk bypass U1.8 to C3.2','gate J3.1 to D1.2','D1.1 to ROFF.1','ROFF.2 to OUT U1.6','negative guard J3.1 to D2.1','source J3.2 to reservoir C5.1','source local C7 gate contribution J3.1 to C7.1','source local C7 return contribution J3.2 to C7.2','U1.7 to IC C8.1','U1.8 to IC C8.2'};
A=[1.435 4.5 0;.165 4.5 0;-3.25 2.375 0;2.705 4.5 0;5.08 1.775 .805;-1.105 4.5 0;2.705 4.5 0;-1.105 4.5 0;2.705 4.5 0;0 0 0;-4.35 -.085 0;-3.525 4.8 0;0 0 .805;5.08 0 0;0 0 0;5.08 0 0;1.435 4.5 0;2.705 4.5 0];
B=[0 0 0;-.45 2.375 0;0 0 0;5.08 3.425 .805;5.08 0 .805;-.025 4.4 .805;1.625 4.4 .805;-.025 2.4 .805;1.625 2.4 .805;-4.35 -3.615 0;-5.175 4.8 0;.165 4.5 0;.635 -3.3 .805;6.4 -3.2 0;1.14 -2.52 0;3.94 -2.52 0;1.32 2.70 0;2.82 2.70 0];
f=fopen('gate-paths.csv','w');fprintf(f,'path,net,PCB_XY_mm,via_Z_mm,through_via_transfers\n');xyz=cell(numel(nets),1);X=zeros(numel(nets),3);
for k=1:numel(nets)
 n=nets{k};m=regexp(b,['(?m)^track' n '=\{layer=([\w.]+),width=([.\d]+),from=\[([-\d.]+),([-\d.]+)\],to=\[([-\d.]+),([-\d.]+)\]'],'tokens');
 T=zeros(numel(m),6);for j=1:numel(m);a=m{j};l=z(find(strcmp(a{1},lay),1));T(j,:)=[str2double(a{3}) str2double(a{4}) l str2double(a{5}) str2double(a{6}) l];end
 v=regexp(b,['(?m)^via' n '=\{at=\[([-\d.]+),([-\d.]+)\]'],'tokens');vias=zeros(numel(v),2);for j=1:numel(v);a=v{j};vias(j,:)=[str2double(a{1}) str2double(a{2})];end
 raw=round([T(:,1:3);T(:,4:6);A(k,:);B(k,:)]*1e5)/1e5;[nodes,ia,ib]=unique(raw,'rows');nn=size(nodes,1);N=size(T,1);E=inf(nn);
 for j=1:N;x=ib(j);y=ib(j+N);E(x,y)=norm(nodes(x,:)-nodes(y,:));E(y,x)=E(x,y);end
 if strcmp(n,'GATE');vias=[vias;0 0];elseif strcmp(n,'KSOURCE');vias=[vias;5.08 0];end
 for j=1:size(vias,1);ids=find(sum(abs(nodes(:,1:2)-vias(j,:)),2)<.00001);for h=1:numel(ids);for g=h+1:numel(ids);x=ids(h);y=ids(g);E(x,y)=abs(nodes(x,3)-nodes(y,3));E(y,x)=E(x,y);end;end;end
 u=find(sum(abs(nodes-A(k,:)),2)<.00001,1);tar=find(sum(abs(nodes-B(k,:)),2)<.00001,1);assert(~isempty(u)&&~isempty(tar),names{k});
 prev=zeros(nn,1);ds=inf(nn,1);avail=true(nn,1);ds(u)=0;
 for j=1:nn;w=ds;w(~avail)=inf;[d,x]=min(w);if isfinite(d);avail(x)=false;v=d+E(x,:)';h=v<ds;ds(h)=v(h);prev(h)=x;end;end
 assert(isfinite(ds(tar)),names{k});ids=tar;while ids(1)~=u;ids=[prev(ids(1));ids];end;p=nodes(ids,:);xyz{k}=p;delta=diff(p);X(k,:)=[sum(sqrt(sum(delta(:,1:2).^2,2))) sum(abs(delta(:,3))) sum(abs(delta(:,3))>0)];fprintf(f,'%s,%s,%.5f,%.5f,%d\n',names{k},n,X(k,:));
end
fclose(f);ret=[xyz{4};xyz{5}];f=fopen('path-summary.txt','w');fprintf(f,'Gate paths in each of six identical slices, PCB track centerlines, package pad gap excluded.\n');
for j=1:3;if j==1;k=1;nn='Direct IC active clamp path';elseif j==2;k=[2 3];nn='Active turn-on via 75 ohms';else;k=[10 11 12];nn='Fast discharge via SS14 and 6.8 ohms';end;sumxy=sum(X(k,1));sz=sum(X(k,2));fprintf(f,'%s %.3f mm XY plus %.3f mm vertical. Shared HF return via C4: %.3f mm XY plus %.3f mm vertical. Total %.3f mm trace XY.\n',nn,sumxy,sz,sum(X(4:5,1)),sum(X(4:5,2)),sumxy+sum(X(4:5,1)));end
% C4 connects negative rail to source. Its pad-to-pad chord represents the component for geometry display only.
cl=[xyz{1};flipud(ret);xyz{1}(1,:)];area=abs(sum(cl(1:end-1,1).*cl(2:end,2)-cl(2:end,1).*cl(1:end-1,2)))/2;fprintf(f,'Active clamp, ideal source/IC/cap pad-chord closure: %.3f mm2 top-view enclosed area.\n',area);fclose(f);
