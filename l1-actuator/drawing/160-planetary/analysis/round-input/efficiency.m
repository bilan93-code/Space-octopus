% Read coupled steady-state losses from the round model at a +45 C remote sink.
% Report output-referred DC system accounting, aggregated across all inputs.
rows=fileread('../round-thermal/routed-pours.txt');
out=220*2*pi/60;
fprintf('Mechanical output at 220 Nm and 1 rpm %.4f W; 0 W at standstill.\n',out);
for design=[8 9]
    for mode=0:2
        tag=sprintf('Case %d, mode %d: ([^;]+)',design,mode);
        rec=regexp(rows,tag,'tokens','once');assert(~isempty(rec));
        vals=sscanf(rec{1},'%f');assert(numel(vals)==13);
        pmech=out*(mode==2); pin=pmech+vals(9);
        fprintf('Heat case %d, mode %d: rejected %.3f W, board allocation %.3f W, joint mechanical %.3f W, modeled total DC input %.3f W',design,mode,vals(9),vals(10),pmech,pin);
        if mode==2
            fprintf(', DC-to-joint efficiency %.2f percent.\n',100*pmech/pin);
        else
            fprintf('.\n');
        end
    end
end
fprintf('Case 8 uses original modeled paths and nominal transfer. Case 9 combines thermal changes with adverse load and loss assumptions.\n');
fprintf('These are modeled system totals from all included rails, including auxiliary allocation. Test rig power, unknown harness loss and any new gate-bias rail losses need metering.\n');
