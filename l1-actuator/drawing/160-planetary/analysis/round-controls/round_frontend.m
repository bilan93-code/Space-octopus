% Generate and check the model view of the populated current network. Invoke in this folder.
% The four logic states are forced; amplifier differential gain is ideal in its linear region.
sch=fileread('../../electronics/controller.circuit');
assert(contains(sch,'component BR_R26 = { part = "RC0805FR-0713K3L" }'));
assert(contains(sch,'component BR_U2 = { part = "TLV3011BIDBVR" }'));
s=fileread('../../../../analysis/brake-driver/brake-sense.circuit');
old='component R26 = { part = "R10K", value = 10 kohm }'; assert(contains(s,old));
s=strrep(s,old,'component R26 = { part = "R13K3", value = 13.3 kohm }');
s=strrep(s,'    part "R100K"',sprintf('    part "R13K3" = { category = resistor, package = "R0805", prefix = "R", pins = [{ name = A, pad = "1", type = passive }, { name = B, pad = "2", type = passive }] }\n    part "R100K"'));
s=strrep(s,'min = 1.128 V, max = 1.130 V','min = 1.095 V, max = 1.098 V');
s=strrep(s,'library = "brake-sense.lib"','library = "round-gain.lib"');
f=fopen('round-brake.circuit','w'); fprintf(f,'%s',s); fclose(f);
f=fopen('round-gain.lib','w'); fprintf(f,'%s',fileread('../../../../analysis/brake-driver/brake-sense.lib')); fclose(f);
