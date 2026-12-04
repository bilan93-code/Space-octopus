function [r,l]=clamp_branch(id)
% Total additional shunt impedance between the quiet gate and the local VEE.
r=0;l=0;
if id<40;return;end
r=1;l=2;
if id==42;l=8;end
if id==43;r=.5;end
if id==44;r=1.5;l=15;end
end
