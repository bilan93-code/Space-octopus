function [points,faces,normals,colors,drawn]=render_meshes(source,toward,include_names,omit_names)
% Decode indexed triangles from a single-buffer native RunMat GLB.
f=fopen(source,'rb'); assert(f>=0);
header=fread(f,5,'uint32'); assert(header(1)==1179937895 && header(2)==2);
meta=jsondecode(char(fread(f,header(4),'uint8')')); tail=fread(f,2,'uint32'); assert(tail(2)==5130562);
meshes=meta.meshes; accessors=meta.accessors; views=meta.bufferViews; materials=meta.materials;
pcb=struct();
if isempty(include_names) || contains(include_names,'pcb')
    pcb=render_pcb_colors();
end
mesh_count=numel(meshes); draw_mesh=zeros(mesh_count+1,1); total_faces=0; total_vertices=0;
for j=1:mesh_count
    mesh=meshes(j); name=lower(char(mesh.name));
    draw_mesh(j)=(isempty(include_names) || ~isempty(regexp(name,include_names,'once'))) && (isempty(omit_names) || isempty(regexp(name,omit_names,'once')));
    if draw_mesh(j)
        p=mesh.primitives; a=accessors{p.attributes.POSITION+1}; b=accessors{p.indices+1};
        total_faces=total_faces+b.count/3; total_vertices=total_vertices+a.count;
    end
end
toward=toward/norm(toward);
right=[toward(3),0,-toward(1)]; right=right/norm(right); up=cross(toward,right);
camera=[right;up;toward]';
% View-relative studio lighting maintains rim and face contrast on the rear PCB.
key=0.76*toward-0.60*right+0.78*up; key=key/norm(key);
fill=0.35*toward+0.85*right+0.65*up; fill=fill/norm(fill); halfvec=(key+toward)/norm(key+toward);
assert(total_vertices>0 && total_faces>0);
points=zeros(total_vertices,3); faces=zeros(total_faces,3); colors=zeros(total_faces,3); normals=zeros(total_faces,3);
nv=0; nf=0; ptr=0;
for j=1:mesh_count
    m=meshes(j); p=m.primitives; a=accessors{p.attributes.POSITION+1}; b=accessors{p.indices+1};
    vp=views(a.bufferView+1); vi=views(b.bufferView+1);
    assert(vp.byteOffset==ptr && a.componentType==5126 && b.componentType==5125);
    xyz=reshape(fread(f,3*a.count,'single'),3,[])'; assert(vi.byteOffset==ptr+vp.byteLength);
    tri=reshape(fread(f,b.count,'uint32'),3,[])'+1; ptr=vi.byteOffset+vi.byteLength;
    if draw_mesh(j)
        % Native GLB writes [CAD X,CAD Z,-CAD Y]. Restore engineering coordinates.
        v=[xyz(:,1),-xyz(:,3),xyz(:,2)];
        points(nv+(1:a.count),:)=v*camera;
        n=cross(v(tri(:,2),:)-v(tri(:,1),:),v(tri(:,3),:)-v(tri(:,1),:),2);
        n=n./max(1e-18,sqrt(sum(n.^2,2)));
        visible=n*toward'>0.00005; nt=sum(visible); tri=tri(visible,:); n=n(visible,:);
        if nt>0
            rows=nf+(1:nt); faces(rows,:)=tri+nv; normals(rows,:)=n;
            name=lower(char(m.name)); segments=strsplit(name,'/'); ref=char(segments{end});
            if (startsWith(name,'rear_pcb/') || startsWith(name,'controller/') || numel(segments)==1) && isfield(pcb,ref)
                col=pcb.(ref);
            else
                col=render_part_color(name,materials(p.material+1));
            end
            diffuse=0.53+0.46*max(0,n*key')+0.14*max(0,n*fill');
            shine=0.13*max(0,n*halfvec').^17;
            colors(rows,:)=min(0.992,diffuse*col+shine*[1 1 1]); nf=nf+nt;
        end
        nv=nv+a.count;
    end
end
fclose(f); faces=faces(1:nf,:); colors=colors(1:nf,:); normals=normals(1:nf,:);
drawn=sum(draw_mesh);
end
