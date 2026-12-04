% Connectivity checks on the regenerated hierarchical electrical assembly.
function check_connections()
 s=fileread('motor_gate_revision.circuit');orig=fileread('../../../electronics/controller.circuit');
 netlines=regexp(orig,'connect\s*=\s*\[net\.(BR_\w+|GND_BRAKE)\s*,([^\]]+)\]','tokens');
 for i=1:numel(netlines)
   row=netlines{i};name=char(row{1});pins=regexprep(char(row{2}),'\s','');
   identical=['connect=[net.' name ',' pins ']'];assert(contains(s,identical));
 end
 br=regexp(orig,'component\s+(BR_\w+)\s*=\s*\{\s*part\s*=\s*"([^"]+)"','tokens');
 for i=1:numel(br)
   row=br{i};pat=['component\s+' char(row{1}) '\s*=\s*\{\s*part\s*=\s*"([^"]+)"'];q=regexp(s,pat,'tokens','once');assert(strcmp(char(q{1}),char(row{2})));
 end
 leg={'UH','UL','VH','VL','WH','WL'};ph={'U','V','W'};
 for i=1:6
   p=char(ph{ceil(i/2)});l=char(leg{i});t=sprintf('T%d_',i);q=sprintf('Q%d',i);it=sprintf('instance.t%d.',i);ib=sprintf('instance.b%d.',i);
   assert(contains(s,['component ' t 'RON = {part="RC1206FR-0775RL~GT"}']));
   assert(contains(s,['component ' t 'C7 = {part="C1206C333J5GACTU~GT"}']));
   assert(contains(s,['component ' t 'C8 = {part="GRM1885C1H102JA01D~GT"}']));
   subnet(s,['G_' l],{[q '.G'],[it 'GATE']});
   src=['LS_' p];if mod(i,2);src=['PH_' p];end
   subnet(s,src,{[q '.S'],[it 'KSOURCE'],[ib 'SRC']});
   subnet(s,['VP_' l],{[it 'VPOS'],[ib 'POS']});subnet(s,['VE_' l],{[it 'GND_VEE'],[ib 'NEG']});
   subnet(s,'VCC1',{[t 'U1.P1'],[t 'C1.P1']});subnet(s,'GND_LOGIC',{[t 'U1.P4'],[t 'C1.P2']});
   subnet(s,'GATE',{[t 'U1.P7'],[t 'J3.P1'],[t 'C7.P1'],[t 'C8.P1']});
   subnet(s,'KSOURCE',{[t 'J3.P2'],[t 'C7.P2'],[t 'C6.P2'],[t 'C5.P1']});
   subnet(s,'VPOS',{[t 'U1.P5'],[t 'C2.P1'],[t 'C3.P1'],[t 'C6.P1']});
   subnet(s,'GND_VEE',{[t 'U1.P8'],[t 'C2.P2'],[t 'C3.P2'],[t 'C5.P2'],[t 'C8.P2']});
   subnet(s,['PWM_' l],{[it 'PWM'],['instance.trip.' l],sprintf('J7.P%d',i+2)});
   subnet(s,'KILL_H',{[it 'INHIBIT'],'instance.trip.KILL_H'});
 end
 for i=1:3
   p=char(ph{i});r=['RH' p];qi=sprintf('Q%d.D',2*i-1);
   subnet(s,'VBUS',{[r '.I1'],'CB1.PLUS','CB2.PLUS','CB3.PLUS','instance.trip.GND_FLOAT_VBUS'});
   subnet(s,['DH_' p],{[r '.I2'],qi});
   subnet(s,['HKS_' p '_P'],{[r '.E1'],['instance.trip.UP_' p]});
   subnet(s,['HKS_' p '_N'],{[r '.E2'],['instance.trip.DN_' p]});
   subnet(s,['KS_' p '_P'],{sprintf('RK%dP.B',i),['instance.currents.KS_' p '_P']});
   subnet(s,['KS_' p '_N'],{sprintf('RK%dN.B',i),['instance.currents.KS_' p '_N']});
   subnet(s,['ADC_' p],{sprintf('J7.P%d',17+2*i),['instance.currents.ADC_' p]});
   subnet(s,'FLOAT5',{['TR_US_' p '.VCC'],['TR_CB_' p '.A']});
   subnet(s,'GND_FLOAT_VBUS',{['TR_US_' p '.VEE'],['TR_CB_' p '.B']});
 end
 subnet(s,'FLOAT5',{'TR_U_OK.VCC','TR_U_UV.VDD','TR_U_ISO.VCC1A','TR_U_ISO.VCC1B','TR_CB1.A','TR_CB2.A','TR_CB3.A','TR_CB4.A'});
 subnet(s,'GND_FLOAT_VBUS',{'TR_U_OK.GND','TR_U_UV.GND','TR_U_ISO.GND1','TR_CB1.B','TR_CB2.B','TR_CB3.B','TR_CB4.B'});
 subnet(s,'V3V3',{'JARM.P1','JMON.P1'});subnet(s,'GND',{'JMON.P2','JP.P2'});
 subnet(s,'ALL_RAILS_GOOD',{'instance.trip.RAILS_GOOD','JP.P7','JMON.P3'});
 subnet(s,'SUPERVISED_ARM',{'instance.trip.ARM_RAW','JARM.P2','JP.P8'});
 subnet(s,'PERMIT',{'instance.trip.TIMER_PERMIT','J7.P10'});
 fprintf('%d brake nets with identical ordered pin lists; %d original brake component references and part numbers preserved.\n',numel(netlines),numel(br));
 fprintf('Passed all six driver populations, signed bias rails, Kelvin source returns, clamp networks, PWM pairs, inhibit fanout, three phase ADC ports, three protected bridge feeds and their differential taps.\n');
 fprintf('Verified isolated +5-V monitor ICs have bypass returns to floating VBUS. Monitored arm, isolated fixture health and timer break connect through the specified pins.\n');
end
function subnet(s,n,pins)
 all=regexp(s,['connect\s*=\s*\[net\.' n ',([^\]]+)\]'],'tokens');
 found=false;
 for j=1:numel(all)
   row=all{j};terms=[',' regexprep(char(row{1}),'\s','') ','];good=true;
   for k=1:numel(pins);good=good && contains(terms,[',' char(pins{k}) ',']);end
   found=found || good;
 end
 if ~found;error(['Missing shared net ' n ' for ' strjoin(pins,',')]);end
end
check_connections();
