% Translate the 10-ms brake supervisor's requested mode into the motor action.
% Scope of scenario 14 is an externally driven, fully supported zero-current rehearsal.
ev=readmatrix('handoffs.csv','NumHeaderLines',1);ev=ev(all(isfinite(ev),2),:);
f=fopen('drive-actions.csv','w');fprintf(f,'scenario,step,brake_state,raw_torque_mode,issued_torque_mode,coil_mode,move_permission\n');
holds=0;zeroChecks=0;
for i=1:size(ev,1)
 sc=ev(i,1);mode=ev(i,4);raw=ev(i,5);cm=ev(i,6);move=ev(i,7);action=raw;
 if any(sc==[3 4]) && raw==2;action=1;assert(move==0);holds=holds+1;end
 if sc==14;action=0;assert(abs(ev(i,10))<1e-9&&abs(ev(i,8)-ev(i,9))<1e-9);zeroChecks=zeroChecks+1;end
 if mode==0;assert(action==0&&cm==0&&move==0);end
 fprintf(f,'%d,%d,%d,%d,%d,%d,%d\n',sc,ev(i,3),mode,raw,action,cm,move);
end
fclose(f);assert(holds>=2 && zeroChecks>=5);
fprintf('Issued a stationary signed hold on %d running-state hold-only events; %d externally supported events had zero motor command.\n',holds,zeroChecks);
