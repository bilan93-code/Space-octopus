% Three direct low shunts or illustrative algebraic reconstruction C=-A-B.
% Balanced 3-wire currents. A common-mode equal offset cancels in direct Clarke.
a=(0:35999)*pi/18000;s=sin([a;a-2*pi/3;a+2*pi/3]);w=-2*s/3;
three=max(sum(abs(w)));two=max(abs(w(1,:)-w(3,:))+abs(w(2,:)-w(3,:)));
g2=max(abs((w(1,:)-w(3,:)).*s(1,:))+abs((w(2,:)-w(3,:)).*s(2,:)));
lsb=(3.3/4095)/.05; additive=.030+4.5*lsb+.030+.060;g=.005;
e=three*additive;target=sqrt(2)*220./(160*[.75 .65]*.2268);cmd=[11.761 13.562];
fprintf('All 3 direct, independent per-phase additive error %.6f A -> q/vector <= %.6f A (projection %.5f). 2 measured plus inferred C: %.6f A (projection %.5f), max pure-q fractional gain ratio %.6f.\n',additive,e,three,two*additive,two,g2);
fprintf('For a standalone 0.050 A q-offset budget, maximum residual per direct channel %.5f A (three) or %.5f A (two). Equal simultaneous zero offset cancels only with all three measured.\n',.05/three,.05/two);
for i=1:2
 % General 2D interval bound.|E|<=g |i_true|+e. Actual current vector
 % can deviate in any orientation, so project target first, then subtract E.
 crest=(cmd(i)+e)/(1-g);
 lower=cmd(i)*cosd(5)-(e+g*crest);
 minimum=(target(i)+e/(1-g))/(cosd(5)-g/(1-g));guardedCrest=(minimum+e)/(1-g);
 fprintf('Published cmd %.3f, true torque q upper-error lower bound %.5f vs need %.5f A. Sufficient command %.5f A; conservative true crest %.5f A.\n',cmd(i),lower,target(i),minimum,guardedCrest);
end
assert(three<1.334 && two<2.001 && three>1.333 && two>1.999);
for ir=[7.3433 8.6439]
 req=sqrt(2)*ir; minimum=(req+e/(1-g))/(cosd(5)-g/(1-g));crest=(minimum+e)/(1-g);
 fprintf('Moving Ireq %.4f Arms, %.5f A peak q -> minimum command %.5f A and maximum true vector %.5f A, excluding separate tracking and PWM ripple.\n',ir,req,minimum,crest);
end
% Signed-torque eligibility includes a verified combined two-axis error budget.
% This is an example partition for the installed board, not a component spec.
B=.125;track=.085;et=three*B+track;
cmd=[11.80 13.57 10.74 12.60];req=[target sqrt(2)*[7.3433 8.6439]];
upper=(cmd+et)/(1-g);low=cmd*cosd(5)-(et+g*upper);
for j=1:4
 fprintf('Qualified three-channel plus tracking allocation case %d: cmd %.3f A, measured phase additive <=%.3fA, measured dq tracking-vector norm <=%.3fA, unified bound %.5f, q floor %.5fA vs %.5fA required, true vector <=%.5fA.\n',j,cmd(j),B,track,et,low(j),req(j),upper(j));
end
assert(all(low>=req));
% Anisotropic alternative, using separately measured q and d servo errors.
% d-axis residual projects only through electrical angle uncertainty.
B=.085;eQ=.075;eD=.720;
A=three*B;crest=(sqrt((cmd+eQ).^2+eD^2)+A)/(1-g);
floorQ=(cmd-eQ)*cosd(5)-eD*sind(5)-A-g*crest;
for j=1:4
 fprintf('Axis-resolved torque qualification case %d: |phase additive|<=%.3f A, |q tracking|<=%.3f A, |d tracking|<=%.3f A, true q floor %.5f vs %.5f A required, true vector <=%.5f A.\n',j,B,eQ,eD,floorQ(j),req(j),crest(j));
end
assert(all(floorQ>=req));
% Published channel budget with separately bounded q/d tracking at all buses.
B=additive;eQ=.095;eD=1.150;A=three*B;cmd=[12.00 13.77 10.94 12.80];
crest=(sqrt((cmd+eQ).^2+eD^2)+A)/(1-g);
floorQ=(cmd-eQ)*cosd(5)-eD*sind(5)-A-g*crest;
for j=1:4
 fprintf('Broad-sensor candidate %d: command %.3f, |phase additive|<=%.6fA, |q track|<=%.3f, |d track|<=%.3f, true q floor %.5f vs %.5f required, upper true vector %.5f A.\n',j,cmd(j),B,eQ,eD,floorQ(j),req(j),crest(j));
end
assert(all(floorQ>=req));
