% Prospective current limit conditional on true current at comparator crossing.
% For the frozen carrier's three 470-uF 100-V electrolytics only: exclude ceramics, leads and PSU.
c=3*470e-6;for v=[42 48 54]
 fprintf('Three carrier CB1..3 at %g V: %.3f J nominal, %.3f J at +20%% C.\n',v,0.5*c*v^2,0.5*1.2*c*v^2);
end
v=54;r=.025;start=47.602;stop=1397e-9;steady=v/r;
for ceiling=[100 200 400 730]
 L=-r*stop/log((steady-ceiling)/(steady-start));i=steady+(start-steady)*exp(-r*stop/L);
 assert(abs(i-ceiling)<1e-8);
 fprintf('Illustrative ceiling %gA after an already measured %.3fA crossing: required L >=%.1fnH at %.0fns interval (54V/25mohm); purely resistive steady bound R>=%.3fohm.\n',ceiling,start,L*1e9,stop*1e9,v/ceiling);
end
