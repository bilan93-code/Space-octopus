% Single pole-edge displacement at locked rotor, 54 V, Lmin=156uH;
% integrated phase-neutral voltage, no assumption about post-calibration delays.
L=.39e-3*.8/2; V=54; K=.252*.9/sqrt(2);
for errUs=[.25 .5 1 2]
    amp=(2/3)*V*(errUs*1e-6)/L;
    fprintf('One unmatched %.2f-us pole edge: up to %.4f A phase and q current increment, equivalent joint impulse amplitude %.3f..%.3f Nm.\n',errUs,amp,amp*K*160*.65,amp*K*160*.75);
end
