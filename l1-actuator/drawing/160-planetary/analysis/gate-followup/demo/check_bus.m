% Use the unmodified FOC reference, initial fault-latched state, disabled reset and separate arm.
addpath('../../../../../models');
for V=[12 24 36 41.99 42 44 48 54 54.01]
 [~,~,s,~]=foc_step([0 0 1 0],0,1,1,0,0,1,[0 0 0],V,0,.50);
 [gate,duty,next,~]=foc_step(s,1,1,0,0,0,1,[0 0 0],V,0,.50);
 fprintf('bus %.2f V: reset latch %d, subsequent gate_request %d, q reference %.3f A, duty span %.6f.\n',V,s(3),gate,next(4),max(duty)-min(duty));assert(gate==(V>=42 && V<=54));
end
for I=[.1 .5 1 2];tau=.252*.9/sqrt(2)*I;fprintf('Iq %.2f peak A: inferred shaft %.3f Nm, illustrative output %.2f Nm at assumed 0.75 torque transmission.\n',I,tau,tau*160*.75);end
for V=[12 24 42 44 48 54]; fprintf('3 x 470uF nominal link at %g V: %.4f J stored, before other capacitance.\n',V,.5*.00141*V^2);end
