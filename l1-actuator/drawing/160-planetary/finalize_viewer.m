% Update the three RS1 display meshes to match the final native rear bay.
% Input/rear GLBs are all native RunMat exports. Other chunks/meshes stay exact.
[ref,~,evidence]=read_glb('export/rear_bay_view.glb');
targets={'rear_pcb/contact_shoe_RS1','rear_pcb/contact_film_RS1','rear_pcb/RS1'};
reference=cell(size(targets));
for k=1:numel(targets)
    [a,offset]=position(ref,targets{k});
    reference{k}=vertices(evidence,offset,a.count);
end
sync('export/actuator_planetary.glb','export/actuator_planetary_view.glb',targets,reference);
sync('export/actuator_planetary_exploded.glb','export/actuator_planetary_exploded_view.glb',targets,reference);

function sync(input,output,targets,reference)
    [m,s,payload]=read_glb(input);
    shifts=zeros(numel(targets),1);
    for k=1:numel(targets)
        [a,offset]=position(m,targets{k});
        verts=vertices(payload,offset,a.count);
        ref=reference{k};
        assert(isequal(size(verts),size(ref)) && max(abs(verts(1,:)-ref(1,:)))<1e-8);
        zdiff=verts(2,:)-ref(2,:);
        assert(max(abs(zdiff-zdiff(1)))<1e-7);
        lateral=ref(3,:)-verts(3,:);
        assert(max(abs(lateral-lateral(1)))<1e-7 && abs(lateral(1))<=0.00071);
        verts(3,:)=ref(3,:);
        pos=offset+(1:numel(verts)*4);
        payload(pos)=reshape(typecast(verts(:),"uint8"),[],1);
        shifts(k)=lateral(1);
        prefix=sprintf('{"bufferView":%d,"componentType":5126,"count":%d,',a.bufferView,a.count);
        matches=strfind(s,prefix); assert(numel(matches)==1);
        j=matches(1); closes=strfind(s(j:end),'}');
        last=j+closes(1)-1;
        old=s(j:last);
        assert(contains(old,'"type":"VEC3"'));
        edit=sprintf('%s"max":[%.12g,%.12g,%.12g],"min":[%.12g,%.12g,%.12g],"type":"VEC3"}', ...
            prefix,max(verts,[],2),min(verts,[],2));
        s=[s(1:j-1) edit s(last+1:end)];
    end
    s=char(strip(s,'right'));
    s=[s repmat(' ',1,mod(-length(s),4))];
    final=jsondecode(s);
    assert(numel(final.nodes)==numel(m.nodes));
    w=fopen(output,'wb'); assert(w>0);
    fwrite(w,[1179937895,2,28+length(s)+numel(payload),length(s),1313821514],'uint32');
    fwrite(w,uint8(s),'uint8');
    fwrite(w,[numel(payload),5130562],'uint32');
    fwrite(w,payload,'uint8');
    assert(fclose(w)==0);
    fprintf('%s: homologous three rear meshes aligned; shift %.4f mm.\n',output,1000*max(abs(shifts)));
end

function [m,s,payload]=read_glb(name)
    f=fopen(name,'rb'); assert(f>0,name);
    h=fread(f,5,'uint32');
    assert(h(1)==1179937895 && h(2)==2 && h(5)==1313821514);
    s=char(fread(f,h(4),'*uint8')');
    m=jsondecode(s);
    b=fread(f,2,'uint32'); assert(b(2)==5130562);
    payload=fread(f,b(1),'*uint8');
    assert(fclose(f)==0);
end

function xyz=vertices(payload,offset,count)
    xyz=reshape(typecast(payload(offset+(1:12*count)),"single"),3,count);
end

function [a,offset]=position(m,name)
    match=0;
    for j=1:numel(m.meshes)
        if strcmp(m.meshes(j).name,name); match=j; break; end
    end
    assert(match>0,name);
    v=m.meshes(match).primitives.attributes.POSITION+1;
    a=m.accessors{v};
    assert(a.componentType==5126);
    offset=m.bufferViews(a.bufferView+1).byteOffset;
end
