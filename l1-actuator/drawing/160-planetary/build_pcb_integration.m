% Keep all bearing, rotor, brake and planetary coordinates of the service model.
s=fileread('actuator_planetary.assembly');
header='assembly actuator_planetary {';
board='use assembly round_controller from "electronics" as rear_pcb';
assert(numel(strfind(s,header))==1 && numel(strfind(s,board))==1);
s=strrep(s,header,'assembly actuator_with_rear_pcb {');
s=strrep(s,board,'use assembly rear_pcb_candidate as rear_pcb');
f=fopen('actuator_with_rear_pcb.assembly','w');assert(f>=0);
fprintf(f,'%s',s);assert(fclose(f)==0);
