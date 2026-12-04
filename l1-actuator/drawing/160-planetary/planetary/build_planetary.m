% Run in drawing/160-planetary/planetary. Parametric concept, dimensions mm.
% 20 degree spur involutes sampled along each active flank. Root transitions
% are straight; swept cutters, fillets, grinding stock and grade are open.
function f=partfile(name)
    f=fopen([name,'.part'],'w'); assert(f>=0);
    fprintf(f,'runmat 0.7\nstd 1\npart %s {\n',name);
end
function finish(f,name,col)
    fprintf(f,'    output %s = { body = feature.body.body, material = "material.steel", color = "%s" }\n}\n',name,col);
    fclose(f);
end
function q=plane(f,name,z)
    q=['plane.',name];
    fprintf(f,'    feature %s = plane.offset(base = origin.xy, distance = %.7f mm)\n',name,z);
end
function sk(f,name,q)
    fprintf(f,'    sketch %s on %s {\n',name,q);
end
function endsk(f,feature,sketch,t,mode)
    fprintf(f,'    }\n    feature %s = extrude(profile = sketch.%s, distance = %.7f mm, mode = %s)\n',feature,sketch,t,mode);
end
function circ(f,key,x,y,r)
    fprintf(f,'        %s = circle(center = [%.7f mm, %.7f mm], radius = %.7f mm)\n',key,x,y,r);
end
function poly(f,key,p)
    p2=p([2:end,1],:);
    for i=1:size(p,1)
        fprintf(f,'        %s%d = line(start = [%.7f mm, %.7f mm], end = [%.7f mm, %.7f mm])\n',key,i,p(i,1),p(i,2),p2(i,1),p2(i,2));
    end
end
function bolt(f,key,n,d,r,ph)
    for i=1:n
        a=ph+(i-1)*2*pi/n; circ(f,sprintf('%s%d',key,i),r*cos(a),r*sin(a),d/2);
    end
end
function hex(f,key,af)
    t=(0:5)'*pi/3; poly(f,key,af/sqrt(3)*[cos(t),sin(t)]);
end
function full=teeth(n,m,internal,phase)
    a=20*pi/180; pitch=m*n/2; base=pitch*cos(a); inva=tan(a)-a;
    % A circumferential 0.02*m per-flank allowance on each mating member
    % gives 0.08*m total full theoretical pitch-line backlash for each mesh.
    if internal
        root=pitch+1.25*m; tip=pitch-m; r=linspace(root,tip,4)';
        theta=acos(base./r); half=pi/(2*n)-inva+tan(theta)-theta-.02*m/pitch;
    else
        root=pitch-1.25*m; tip=pitch+m;
        if root<base
            r=[root;linspace(base,tip,4)'];
        else
            r=linspace(root,tip,4)';
        end
        theta=acos(min(1,base./r)); half=pi/(2*n)+inva-tan(theta)+theta-.02*m/pitch;
    end
    radius=[r;flipud(r)]; angle=[-half;flipud(half)]+phase;
    full=zeros(numel(radius)*n,2);
    for i=0:n-1
        t=angle+2*pi*i/n; idx=i*numel(radius)+(1:numel(radius));
        full(idx,:)=[radius.*cos(t),radius.*sin(t)];
    end
end
function gear(name,n,m,w,kind,k,shaft)
    f=partfile(name); sk(f,'section','origin.xy');
    if strcmp(kind,'ring')
        circ(f,'rim',0,0,75); poly(f,'tooth',teeth(n,m,true,0));
        bolt(f,'fix',8,5.5,71,0); col='#718C9C';
    elseif strcmp(kind,'planet')
        poly(f,'tooth',teeth(n,m,false,pi/n)); circ(f,'journal',0,0,shaft);
        col='#C6933F';
    else
        poly(f,'tooth',teeth(n,m,false,0));
        if k==1; circ(f,'shaft',0,0,7); end
        col='#B95D40';
    end
    endsk(f,'body','section',w,'new');
    if strcmp(kind,'sun')
        if k==1
            q=plane(f,'entry',-5); sk(f,'hub',q);
            circ(f,'outer',0,0,11); circ(f,'input',0,0,7); endsk(f,'input_hub','hub',5,'add');
            sk(f,'key',q); poly(f,'slot',[-2.5 5;2.5 5;2.5 9.3;-2.5 9.3]); endsk(f,'keyway','key',w+5,'cut');
        else
            q=plane(f,'drive_end',-shaft); sk(f,'drive',q); hex(f,'hex',16);
            endsk(f,'integral_hex_drive','drive',shaft,'add');
        end
    end
    finish(f,name,col);
end
function carrier(name,k,rc,rpin,z)
    % Local coordinates start at the upstream face of the front cheek.
    front=z(2)-z(1); backstart=z(5)-z(1); back=z(6)-z(5);
    f=partfile(name); sk(f,'forward','origin.xy');
    circ(f,'rim',0,0,54); circ(f,'input',0,0,13);
    bolt(f,'pin',3,2*rpin,rc,0); bolt(f,'light',3,14,24,pi/3);
    endsk(f,'body','forward',front,'new');
    q=plane(f,'bridgeface',front); sk(f,'bridges',q);
    bolt(f,'column',3,6+2*k,40,pi/3); endsk(f,'columns','bridges',backstart-front,'add');
    q=plane(f,'outputplate',backstart); sk(f,'aft',q);
    circ(f,'rim',0,0,54);
    if k==3
        circ(f,'pilot',0,0,16);
    else
        hex(f,'coupling',16.08);
    end
    bolt(f,'pin',3,2*rpin,rc,0); bolt(f,'light',3,14,24,pi/3);
    endsk(f,'back','aft',back,'add'); q=plane(f,'journal_face',z(6)-z(1)); sk(f,'journal',q);
    if k==3
        circ(f,'journal',0,0,40); circ(f,'pilot',0,0,16);
        bolt(f,'m8tap',8,6.8,31,pi/8);
    else
        circ(f,'journal',0,0,12); hex(f,'drive',16.08);
    end
    endsk(f,'journal_land','journal',z(7)-z(6),'add'); finish(f,name,'#527A76');
end
function tube(name,ro,ri,w,color)
    f=partfile(name); sk(f,'profile','origin.xy'); circ(f,'outer',0,0,ro);
    if ri>0; circ(f,'bore',0,0,ri); end
    endsk(f,'body','profile',w,'new'); finish(f,name,color);
end
function spacer(name,z0,z1,zb,bw,br)
    f=partfile(name); sk(f,'sleeve','origin.xy'); circ(f,'outer',0,0,75); circ(f,'inner',0,0,68);
    bolt(f,'fix',8,5.5,71,0); endsk(f,'body','sleeve',z1-z0,'new');
    q=plane(f,'webface',zb-z0); sk(f,'web',q); circ(f,'outer',0,0,68.1);
    circ(f,'bearing',0,0,br); bolt(f,'opening',6,24,44,0);
    endsk(f,'internal_web','web',bw,'add'); finish(f,name,'#718C9C');
end
function f=assemblyfile(name)
    f=fopen([name,'.assembly'],'w'); assert(f>=0); fprintf(f,'runmat 0.7\nstd 1\nassembly %s {\n',name);
end
function put(f,type,part,name,x,y,z)
    fprintf(f,'    use %s %s as %s {\n        placement = { placement = offset, offset = { translation = [%.7f mm, %.7f mm, %.7f mm] } }\n    }\n',type,part,name,x,y,z);
end
function done(f)
    fprintf(f,'}\n'); fclose(f);
end
ns=[24 24 30]; np=[36 36 66]; nr=[96 96 162]; m=[1.25 1.25 .8]; w=[12 18 26];
z=[1.5 4.5 5 17 17.5 22.5 27;27 31 32 50 51 57 63;63 69 70 96 97 105 113];
rpin=[5 6 8]; rbush=[7.5 9 12]; shank=[0 14.5 19];
for k=1:3
    id=sprintf('s%d_',k); rc=(ns(k)+np(k))*m(k)/2;
    gear([id,'sun'],ns(k),m(k),w(k),'sun',k,shank(k));
    gear([id,'planet'],np(k),m(k),w(k),'planet',k,rbush(k));
    gear([id,'ring'],nr(k),m(k),w(k),'ring',k,0);
    carrier([id,'carrier'],k,rc,rpin(k),z(k,:));
    tube([id,'pin'],rpin(k),0,z(k,6)-z(k,1),'#66778B');
    tube([id,'bush'],rbush(k),rpin(k)+.035,w(k),'#B5A46E');
    f=assemblyfile(sprintf('stage%d_mesh',k));
    put(f,'part',[id,'sun'],'sun',0,0,0); put(f,'part',[id,'ring'],'fixed_ring',0,0,0);
    for j=0:2
        a=j*2*pi/3; put(f,'part',[id,'planet'],sprintf('planet_%d',j+1),rc*cos(a),rc*sin(a),0);
    end
    done(f);
end
spacer('interstage_12',17,32,23,3,20); spacer('interstage_23',50,70,58,4,22);
tube('interbearing_12',20,12.02,3,'#74889B'); tube('interbearing_23',22,12.02,4,'#74889B');
for mode=1:3
    if mode==1; name='planetary_160'; elseif mode==2; name='planetary_exploded'; else; name='planetary_stages'; end
    f=assemblyfile(name);
    for k=1:3
        id=sprintf('s%d_',k); rc=(ns(k)+np(k))*m(k)/2; shift=0;
        if mode==2; shift=90*(k-1); end
        if mode==3; shift=43*(k-1); end
        put(f,'assembly',sprintf('stage%d_mesh',k),[id,'gearset'],0,0,z(k,3)+shift);
        if mode~=3
            dz=0; if mode==2; dz=42; end
            put(f,'part',[id,'carrier'],[id,'cage'],0,0,z(k,1)+shift+dz);
            for j=0:2
                a=j*2*pi/3;
                put(f,'part',[id,'pin'],sprintf('s%d_pin_%d',k,j+1),rc*cos(a),rc*sin(a),z(k,1)+shift+1.55*dz);
                put(f,'part',[id,'bush'],sprintf('s%d_bush_%d',k,j+1),rc*cos(a),rc*sin(a),z(k,3)+shift);
            end
        end
    end
    if mode==1
        put(f,'part','interstage_12','first_stationary_web',0,0,17);
        put(f,'part','interstage_23','second_stationary_web',0,0,50);
        put(f,'part','interbearing_12','first_support_bearing',0,0,23);
        put(f,'part','interbearing_23','second_support_bearing',0,0,58);
    end
    done(f);
end
fprintf('Full gearbox nominal OD150 x 113 mm. Ratios %.4f, %.4f, %.4f.\n',1+nr./ns);
