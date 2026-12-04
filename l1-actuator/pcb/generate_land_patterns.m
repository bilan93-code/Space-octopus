% Generate the actuator's custom RunMat land patterns from manufacturer drawings.
% Run in this directory with: runmat generate_land_patterns.m
% Curved outline and stencil engineering are subject to fabrication review.
fid = fopen('land_patterns.circuit','w');
assert(fid >= 0);
fprintf(fid,'runmat 0.7\nstd 1\n\n');
% TI DRV8353, RTA0040B, land drawing 4219112/A. Top view, y increases up.
start_package(fid,'WQFN40_RTA','TI RTA0040B 6 x 6 mm WQFN. Top view. Review thermal via fill and segmented paste stencil.');
for i = 1:40
    side = floor((i-1)/10);
    coord = -2.25 + 0.5*mod(i-1,10);
    if side == 0
        x = -2.9; y = -coord; w = 0.6; h = 0.22;
    elseif side == 1
        x = coord; y = -2.9; w = 0.22; h = 0.6;
    elseif side == 2
        x = 2.9; y = coord; w = 0.6; h = 0.22;
    else
        x = -coord; y = 2.9; w = 0.22; h = 0.6;
    end
    land(fid,i,x,y,w,h,'roundrect','smd',', ratio = 0.08',false);
end
land(fid,41,0,0,4.15,4.15,'rect','smd',', thermal = true, paste_expand = -0.275',true);
finish_package(fid,[-3.48,-3.48,3.48,3.48],[-3,-3,3,3],0.8,[-3.15,3.15]);
% Infineon IRLB4030PbF TO-220AB, page 8. Max diagonal of lead 1.18 mm.
start_package(fid,'TO220_IRLB4030','Infineon IRLB4030PbF TO-220AB. Vertical FETs. Marking faces -Y, live drain tab faces +Y. Use insulation to cold plate.');
for i=1:3
    shape='oval'; if i==1, shape='rect'; end
    land(fid,i,(i-2)*2.54,0,1.95,2.6,shape,'through',', drill = 1.4',i==3);
end
finish_package(fid,[-5.65,-2.45,5.65,3.3],[-5.335,-1.91,5.335,2.92],20.7,[-4.6,-1.6]);
% Vishay WSLP document 30122. 2512, 7 to 10 mOhm row: a=1.65 b=3.68 l=4.06.
start_package(fid,'WSLP2512_10M','Vishay doc 30122. 10 milliohm 2512. Sense traces leave inner pad edges.');
shunt_center = (4.06+1.65)/2;
land(fid,1,-shunt_center,0,1.65,3.68,'rect','smd','',false);
land(fid,2, shunt_center,0,1.65,3.68,'rect','smd','',true);
finish_package(fid,[-3.94,-2.1,3.94,2.1],[-3.175,-1.59,3.175,1.59],0.89,[]);
% Wuerth 7460307 official dimensional drawing. Holes here are finished diameters.
start_package(fid,'REDCUBE7460307','Wuerth 7460307 M4. 1.475 +/-0.05 mm finished hole for chemical surface, 1.60 -0.03 mm tool. Min/max 25/60 um PTH plating. Press-fit process mandatory.');
for row=0:1
    for col=0:3
        id=1+4*row+col;
        land(fid,id,2.54*(col-1.5),3.81*(1-2*row),2.20,2.20,'circle','through',', drill = 1.475',id==8);
    end
end
finish_package(fid,[-7.55,-7.55,7.55,7.55],[-4.5,-4.5,4.5,4.5],10.5,[]);
% Littelfuse SMBJ series, DO-214AA land J/L >=2.16, gap K <=2.74, width I >=2.26.
start_package(fid,'SMB_DO214AA','Littelfuse SMBJ. Pad 1 is the cathode band, pad 2 the anode.');
smb_center=(2.74+2.16)/2;
land(fid,1,-smb_center,0,2.16,2.26,'rect','smd','',false);
land(fid,2,smb_center,0,2.16,2.26,'rect','smd','',true);
finish_package(fid,[-3.82,-2.25,3.82,2.25],[-2.8,-1.97,2.8,1.97],2.61,[-2.65,1.7]);
% Nichicon UPM2A471MHD 100 V, D16 x 40 mm nominal, d0.8 P7.5 mm.
start_package(fid,'RADIAL16_P7_5','Nichicon UPM2A471MHD. Pad 1 is positive. 40 mm body needs a mechanical restraint.');
land(fid,1,-7.5/2,0,2.4,2.4,'rect','through',', drill = 1.1',false);
land(fid,2,7.5/2,0,2.4,2.4,'circle','through',', drill = 1.1',true);
fprintf(fid,'    ],\n    courtyard = circle([0, 0], 8.55),\n    silk = [circle([-5.8, 2.5], 0.15, fill = true)],\n    fab = [circle([0, 0], 8)],\n    body = { height = 42, size = [16.5, 16.5] }\n}\n');
fclose(fid);

function start_package(f,n,note)
fprintf(f,'// %s\nfootprint %s = {\n    pads = [\n',note,n);
end

function land(f,i,x,y,w,h,shape,layers,opts,last)
suffix=','; if last, suffix=''; end
fprintf(f,'        { number = "%d", shape = %s, size = [%.4f, %.4f], at = [%.4f, %.4f], layers = %s%s }%s\n',i,shape,w,h,x,y,layers,opts,suffix);
end

function finish_package(f,c,b,h,mark)
fprintf(f,'    ],\n    courtyard = rect([%.4f, %.4f], [%.4f, %.4f]),\n',c(1),c(2),c(3),c(4));
if ~isempty(mark), fprintf(f,'    silk = [circle([%.4f, %.4f], 0.13, fill = true)],\n',mark(1),mark(2)); end
fprintf(f,'    fab = [rect([%.4f, %.4f], [%.4f, %.4f])],\n',b(1),b(2),b(3),b(4));
fprintf(f,'    body = { height = %.4f, size = [%.4f, %.4f] }\n}\n\n',h,b(3)-b(1),b(4)-b(2));
end
