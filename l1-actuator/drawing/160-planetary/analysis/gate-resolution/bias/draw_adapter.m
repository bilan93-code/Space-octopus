% Ground prototype local bypass adapter, one separate assembly per MOSFET.
lib=fileread('adapter_packages.circuit');i=strfind(lib,'footprint WIRE');
pk=strrep(lib(i(1):end),'footprint ','package ');
f=fopen('rail_adapter.circuit.layout','w');
fprintf(f,'runmat 0.7\nstd 1\nuse circuit rail_adapter\nlayout rail_adapter {\n stackup rigid { finish=ENIG\n layer "F.Cu"={kind=copper,thickness=.035,weight=1,material=copper}\n layer d1={kind=core,thickness=.40,material=fr4}\n layer "B.Cu"={kind=copper,thickness=.035,weight=1,material=copper}\n }\n');
fprintf(f,' outline=[[-4.8,-1.45],[4.8,-1.45],[4.8,8.15],[-4.8,8.15]]\n limits={clearance=.20,track=.20,via_diameter=.6,drill=.25,annular=.15,hole_to_hole=.3,copper_to_edge=.35}\n%s\n net POS\n net NEG\n net SRC\n',pk);
fprintf(f,' footprint JX={package=WIRE3,at=[0,0],pads={"1"=POS,"2"=NEG,"3"=SRC}}\n footprint JF={package=WIRE3,at=[0,6.6],pads={"1"=POS,"2"=NEG,"3"=SRC}}\n');
fprintf(f,' footprint CP={package=CAP08,at=[-1.6,2.1],pads={"1"=POS,"2"=SRC}}\n footprint CN={package=CAP08,at=[1.7,2.1],pads={"1"=NEG,"2"=SRC}}\n footprint CH={package=CAP08,at=[-1.6,4.2],pads={"1"=POS,"2"=SRC}}\n');
track(f,'POS','F.Cu',.8,[-3.3 0;-3.3 6.6]);track(f,'NEG','B.Cu',1.0,[0 0;0 6.6]);track(f,'SRC','B.Cu',1.0,[3.3 0;3.3 6.6]);
track(f,'POS','F.Cu',.65,[-2.5 2.1;-3.3 2.1]);track(f,'POS','F.Cu',.65,[-2.5 4.2;-3.3 4.2]);
track(f,'NEG','F.Cu',.6,[0 0;.8 .8;.8 2.1]);
track(f,'SRC','F.Cu',.6,[3.3 0;2.6 .7;2.6 2.1]);
track(f,'SRC','F.Cu',.65,[-.7 2.1;-.7 4.2;2.6 4.2;2.6 2.1]);
fprintf(f,'}\n');fclose(f);
function track(f,net,layer,w,points)
    for k=2:size(points,1)
        fprintf(f,' track %s={layer=%s,width=%.2f,from=[%.3f,%.3f],to=[%.3f,%.3f]}\n',net,layer,w,points(k-1,1),points(k-1,2),points(k,1),points(k,2));
    end
end
