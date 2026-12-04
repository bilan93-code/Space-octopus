% Create native brake PCB land patterns. Top view, millimetres, pin one of
% gull-wing packages upper left. Through-hole footprints show a square pin 1.
n = {'KK2','H2','H3','H9','BR0805','C1210','R2512','SO8','SOT6','SOT5','SOT3','DIP14','DIP8','VOM4','TO220','DO201'};
x = {[0 3.96],[0 2.54],[0 2.54 5.08],0:2.54:20.32,[-.95 .95],[-1.45 1.45],[-2.85 2.85],[-2.65*ones(1,4) 2.65*ones(1,4)],[-1.25 -1.25 -1.25 1.25 1.25 1.25],[-1.25 -1.25 -1.25 1.25 1.25],[-1 -1 1],[-3.81*ones(1,7) 3.81*ones(1,7)],[-3.81*ones(1,4) 3.81*ones(1,4)],[-3.125 -3.125 3.125 3.125],[-2.54 0 2.54],[-7.62 7.62]};
y = {[0 0],[0 0],[0 0 0],zeros(1,9),[0 0],[0 0],[0 0],[1.905 .635 -.635 -1.905 -1.905 -.635 .635 1.905],[.95 0 -.95 -.95 0 .95],[.95 0 -.95 -.95 .95],[.95 -.95 0],[7.62:-2.54:-7.62 -7.62:2.54:7.62],[3.81:-2.54:-3.81 -3.81:2.54:3.81],[1.27 -1.27 -1.27 1.27],[0 0 0],[0 0]};
w = [2.4 1.75 1.75 1.75 1.05 1.4 1.65 1.7 1.0 1.0 1.0 1.65 1.65 1.15 1.95 2.5];
h = [2.4 1.75 1.75 1.75 1.4 2.55 3.68 .65 .60 .60 .65 1.65 1.65 .90 2.6 2.5];
dr = [1.50 1.0 1.0 1.0 0 0 0 0 0 0 0 .9 .9 0 1.40 1.65];
xmin = [-2.4 -1.55 -1.55 -1.55 -1.65 -2.35 -3.94 -3.8 -2.0 -2 -1.8 -5.0 -5.0 -4.15 -5.65 -9.1];
xmax = [6.36 4.09 6.63 21.87 1.65 2.35 3.94 3.8 2.0 2 1.8 5.0 5.0 4.15 5.65 9.1];
ym = [4.1 1.55 1.55 1.55 .95 1.55 2.10 2.85 1.7 1.7 1.7 10.1 5.6 2.7 3.4 3.1];
f=fopen('packages.circuit','w');fprintf(f,'runmat 0.7\nstd 1\n');
for k=1:length(n)
    a=x{k}; b=y{k};
    fprintf(f,'\nfootprint %s = {\n    pads = [\n',n{k});
    for p=1:length(a)
        if p<length(a); tail=','; else; tail=''; end
        if dr(k)>0
            if p==1; sh='rect'; else; sh='oval'; end
            opts=sprintf('shape = %s, layers = through, drill = %.3f',sh,dr(k));
        else
            opts='shape = rect, layers = smd';
        end
        fprintf(f,'        { number = "%d", %s, size = [%.3f, %.3f], at = [%.4f, %.4f] }%s\n',p,opts,w(k),h(k),a(p),b(p),tail);
    end
    fprintf(f,'    ],\n    courtyard = rect([%.2f, %.2f], [%.2f, %.2f])\n}\n',xmin(k),-ym(k),xmax(k),ym(k));
end
fclose(f);
