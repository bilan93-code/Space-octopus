function render_glb(source, output, width, toward, include_names, omit_names)
% Render native RunMat glTF export, in its world placements and material colors.
% CAD +Z is the shaft axis; projection is orthographic. Inputs can isolate or
% omit named mesh occurrences with regular expressions. No physical face is moved.
if nargin < 5
    include_names='';
end
if nargin < 6
    omit_names='';
end
if nargin < 3
    width=1900;
end
if nargin < 4
    toward=[-0.91,0.70,0.48];
end
[points,faces,normals,colors,drawn]=render_meshes(source, toward, include_names, omit_names);
nf=size(faces,1); toward=toward/norm(toward); right=[toward(3),0,-toward(1)]; right=right/norm(right); up=cross(toward,right);
xlo=min(points(:,1)); xhi=max(points(:,1)); ylo=min(points(:,2)); yhi=max(points(:,2));
pad=round(0.043*width); scale=(width-2*pad)/(xhi-xlo); height=2*pad+ceil((yhi-ylo)*scale);
points(:,1)=pad+1+(points(:,1)-xlo)*scale;
points(:,2)=pad+1+(yhi-points(:,2))*scale;
zbuf=-inf(height*width,1); owner=zeros(height*width,1);
fprintf('Rendering %d meshes / %d visible triangles to %d x %d.\n',drawn,nf,width,height);
for first=1:2200:nf
    last=min(nf,first+2199); tri=faces(first:last,:); ntri=size(tri,1);
    x1=points(tri(:,1),1); y1=points(tri(:,1),2); z1=points(tri(:,1),3);
    x2=points(tri(:,2),1); y2=points(tri(:,2),2); z2=points(tri(:,2),3);
    x3=points(tri(:,3),1); y3=points(tri(:,3),2); z3=points(tri(:,3),3);
    lo=ceil(min([y1,y2,y3],[],2)); hi=floor(max([y1,y2,y3],[],2)); counts=max(0,hi-lo+1);
    ns=sum(counts);
    if ns==0
        continue
    end
    t=repelem((1:ntri)',counts); sy=lo(t)+(1:ns)'-repelem(cumsum(counts)-counts+1,counts);
    xa=edge_hit(x1(t),y1(t),x2(t),y2(t),sy); xb=edge_hit(x2(t),y2(t),x3(t),y3(t),sy); xc=edge_hit(x3(t),y3(t),x1(t),y1(t),sy);
    edge=[xa xb xc]; xmin=edge; xmin(~isfinite(xmin))=inf; xmax=edge; xmax(~isfinite(xmax))=-inf;
    left=max(1,ceil(min(xmin,[],2))); rght=min(width,floor(max(xmax,[],2)));
    valid=rght>=left & sy>=1 & sy<=height & isfinite(left); t=t(valid); sy=sy(valid); left=left(valid); counts=rght(valid)-left+1;
    np=sum(counts);
    if np==0
        continue
    end
    ft=repelem(t,counts); py=repelem(sy,counts); px=repelem(left,counts)+(1:np)'-repelem(cumsum(counts)-counts+1,counts);
    det=(x2-x1).*(y3-y1)-(x3-x1).*(y2-y1);
    gx=((z2-z1).*(y3-y1)-(z3-z1).*(y2-y1))./det;
    gy=((x2-x1).*(z3-z1)-(x3-x1).*(z2-z1))./det;
    zz=z1(ft)+gx(ft).*(px-x1(ft))+gy(ft).*(py-y1(ft)); pix=py+(px-1)*height;
    % World dimensions are sub-metre. Sorting pixel + bounded normalised depth
    % makes the last entry for each pixel its closest triangle in this block.
    sortkey=pix+0.3*atan(zz); [~,ord]=sort(sortkey); ps=pix(ord);
    winner=[diff(ps)~=0; true]; sel=ord(winner); pix=pix(sel); z=zz(sel); win=z>=zbuf(pix);
    pwin=pix(win); zbuf(pwin)=z(win); owner(pwin)=ft(sel(win))+first-1;
end
ids=reshape(owner,height,width); z=reshape(zbuf,height,width); on=ids>0; base=[247,246,242]/255;
% Screen-space contact shading with a finite depth radius, preserving clear edges.
shade=ones(height,width); off=max(2,round(width/420));
for direction=1:6
    dx=[1,-1,0,0,1,-1]; dy=[0,0,1,-1,1,-1];
    other=circshift(z,[dy(direction)*off,dx(direction)*off]); gap=other-z;
    near=on & isfinite(other) & gap>0.0005 & gap<0.015;
    shade(near)=shade(near)-0.055*exp(-gap(near)/0.009);
end
for dim=1:2
    sh=[0 0]; sh(dim)=-1; prev=circshift(ids,sh); prevz=circshift(z,sh);
    pix=find(on & (prev==0 | (abs(prevz-z)>0.0015))); shade(pix)=0.82*shade(pix);
    pix=find(on & prev>0 & prev~=ids);
    if ~isempty(pix)
        crease=sum(normals(ids(pix),:).*normals(prev(pix),:),2)<0.66;
        pix=pix(crease); shade(pix)=0.83*shade(pix);
    end
end
image_rgb=zeros(height,width,3,'uint8'); ids=ids+1; palette=[base;colors];
for ch=1:3
    plane=reshape(palette(ids(:),ch),height,width).*shade;
    image_rgb(:,:,ch)=uint8(round(255*min(1,max(0,plane))));
end
imwrite(image_rgb,output);
fprintf('PNG %s; CAD origin pixel %.1f, %.1f; scale %.3f pixels/m; camera right [%.6f %.6f %.6f], up [%.6f %.6f %.6f].\n',output,pad+1-xlo*scale,pad+1+yhi*scale,scale,right(1),right(2),right(3),up(1),up(2),up(3));
end

function x=edge_hit(ax,ay,bx,by,sy)
x=ax+(sy-ay).*(bx-ax)./(by-ay); x(sy<min(ay,by) | sy>max(ay,by) | ay==by)=NaN;
end

