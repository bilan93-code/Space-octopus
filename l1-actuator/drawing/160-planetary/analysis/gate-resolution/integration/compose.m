% Rebuild the electrical assembly of the proposed gate-drive revision.
% The original carrier remains the record of its own routed artwork.
base=fileread('../../../electronics/controller.circuit');
base=strrep(base,'circuit controller {','circuit motor_gate_revision {');
put('land_patterns.circuit',fileread('../../../electronics/land_patterns.circuit'));
put('packages.circuit',fileread('../../../electronics/packages.circuit'));
pos=strfind(base,'    sheet main {'); assert(numel(pos)==1);
preamble=base(1:pos(1)-1);core=strtrim(base(pos(1):end));
assert(core(end)=='}');core=strtrim(core(1:end-1));core=strtrim(core(1:end-1));
core=strrep(core,'sheet main {','');
i=strfind(preamble,'// Earth-Moon');
preamble=[preamble(1:i-1) sprintf('use "./extra_packages.circuit"\nuse "./tile_library.circuit"\nuse "./adapter_library.circuit"\nuse "./trip_library.circuit"\n\n') preamble(i:end)];
tf=fileread('../layout/tile_packages.circuit');
tf=regexprep(tf,'footprint (\w+) =','footprint TILE_$1 =');
put('tile_library.circuit',tf);
af=fileread('../bias/adapter_packages.circuit');put('adapter_library.circuit',af);
hf=fileread('../protection/trip_packages.circuit');hf=regexprep(hf,'footprint (\w+)\s*=','footprint TRIP_$1 =');put('trip_library.circuit',hf);
tp={'VCC1','PWM','INHIBIT','GND_LOGIC','VPOS','GND_VEE','KSOURCE','GATE'};
bp={'POS','NEG','SRC'};
[tdefs,tsheet]=child('../layout/gate_tile.circuit','gateTile','GT',tp,1);
[bdefs,bsheet]=child('../bias/rail_adapter.circuit','railBoard','BA',bp,0);
tripPins={'LOGIC3V3','GND_LOGIC','OTHER_FAULT_H','DRIVE_ENABLE','KILL_H','TIMER_PERMIT','RAILS_GOOD','ARM_RAW','GND_FLOAT_VBUS','UP_U','DN_U','UP_V','DN_V','UP_W','DN_W','UH','UL','VH','VL','WH','WL'};
tripNets={'V3V3','GND','OTHER_FAULT_H','DRV_ENABLE','KILL_H','PERMIT','ALL_RAILS_GOOD','SUPERVISED_ARM','VBUS','HKS_U_P','HKS_U_N','HKS_V_P','HKS_V_N','HKS_W_P','HKS_W_N','PWM_UH','PWM_UL','PWM_VH','PWM_VL','PWM_WH','PWM_WL'};
[hdefs,hsheet]=child('../protection/trip_frontend.circuit','faultBoard','TR',tripPins,2);
[cdefs,csheet]=child('../controls/phase-csa/phase-csa.circuit','phaseSense','CS',{},0);
f=fopen('motor_gate_revision.circuit','w');assert(f>0);
fprintf(f,'%s\n%s\n%s\n%s\n',preamble,tdefs,bdefs,[cdefs sprintf('\n') hdefs]);
fprintf(f,' part "WSK25125L000DEA"={category=resistor,prefix="R",manufacturer="Vishay",package=WSK2512_5M,description="5 mOhm shunt, current I1-I2, sense E1-E2",pins=[{name=I1,pad="1",type=passive},{name=E1,pad="2",type=passive},{name=E2,pad="3",type=passive},{name=I2,pad="4",type=passive}]}\n');
fprintf(f,' part "SN74LVC1G14DBVR"={category=ic,prefix="U",manufacturer="Texas Instruments",package=SOT5,pins=[{name=NC,pad="1",type=no_connect},{name=A,pad="2",type=input},{name=G,pad="3",type=power_in},{name=Y,pad="4",type=output},{name=V,pad="5",type=power_in}]}\n');
fprintf(f,' sheet main {\n component UINV = {part="SN74LVC1G14DBVR"}\n component CINV = {part="C0805C104K5RACTU"}\n');
obsolete={'U1','C1','C2','C3','C4','C6','C7','C8','J6','R3','RF1','RF2','RF3','CF1','CF2','CF3'};
for j=1:6; obsolete{end+1}=sprintf('RG%d',j);obsolete{end+1}=sprintf('RGS%d',j);end
netNames={};pins={};newNames={};newPins={};
phase={'U','V','W'};leg={'UH','UL','VH','VL','WH','WL'};
for j=1:3
    ph=phase{j};
    fprintf(f,' component RH%s={part="WSK25125L000DEA"}\n',ph);
    newNames=[newNames,{'VBUS',['DH_' ph],['HKS_' ph '_P'],['HKS_' ph '_N']}];
    newPins=[newPins,{['RH' ph '.I1'],sprintf('RH%s.I2,Q%d.D',ph,2*j-1),sprintf('RH%s.E1,JH.P%d',ph,2*j-1),sprintf('RH%s.E2,JH.P%d',ph,2*j)}];
end
fprintf(f,' instance trip={sheet=faultBoard}\n instance currents = {sheet=phaseSense}\n component JH = {part="M20-9990945"}\n component JP = {part="M20-9990945"}\n component JCMD = {part="M20-9990945"}\n component JHOLD = {part="M20-9990245"}\n component JARM = {part="M20-9990245"}\n component JMON = {part="M20-9990345"}\n');
% JP is the logic-side link to the independent fault and supervised arm unit;
% the floating shunt input header is a separate connector.
newNames=[newNames,{'VBUS','V3V3','GND','nFAULT','DRV_ENABLE','KILL_H','PERMIT','ALL_RAILS_GOOD','SUPERVISED_ARM','REF_HALF'}];
newPins=[newPins,{'JH.P7,JH.P8,JH.P9','JP.P1,JARM.P1,JMON.P1,UINV.V,CINV.A,instance.currents.VDDA3V3','JP.P2,UINV.G,CINV.B,JHOLD.P2,instance.currents.AGND','UINV.A','JP.P4','JP.P5','JP.P6','JP.P7,JMON.P3','JP.P8,JARM.P2','JHOLD.P1,instance.currents.REF_HALF'}];
% JP.9 is a second logic return. Link PERMIT separately to the timer break input.
newNames{end+1}='GND';newPins{end+1}='JP.P9,JCMD.P7,JCMD.P8,JCMD.P9,JMON.P2';
newNames{end+1}='PERMIT';newPins{end+1}='J7.P10';
newNames{end+1}='OTHER_FAULT_H';newPins{end+1}='UINV.Y,JP.P3';
for h=1:numel(tripPins)
    newNames{end+1}=tripNets{h};newPins{end+1}=['instance.trip.' tripPins{h}];
end
for j=1:3
    ph=phase{j};
    for k=1:2
        suffix={'_P','_N'};n=['KS_' ph suffix{k}];newNames{end+1}=n;newPins{end+1}=['instance.currents.' n];
    end
    newNames=[newNames,{['SENSE_' ph],['ADC_' ph]}];
    newPins=[newPins,{['instance.currents.CSA_' ph],['instance.currents.ADC_' ph]}];
end
for j=1:6
    label=leg{j}; ph=phase{ceil(j/2)};whichSource=['LS_' ph];if mod(j,2);whichSource=['PH_' ph];end
    fprintf(f,' instance t%d={sheet=gateTile%d}\n instance b%d={sheet=railBoard%d}\n',j,j,j,j);
    newNames{end+1}=['PWM_' label];newPins{end+1}=sprintf('JCMD.P%d',j);
    parents={'V3V3',['PWM_' label],'KILL_H','GND',['VP_' label],['VE_' label],whichSource,['G_' label]};
    for k=1:numel(tp)
        newNames{end+1}=parents{k};newPins{end+1}=sprintf('instance.t%d.%s',j,tp{k});
    end
    for k=1:3
        newNames{end+1}=parents{k+4};newPins{end+1}=sprintf('instance.b%d.%s',j,bp{k});
    end
end
lines=strsplit(core,sprintf('\n'));
for j=1:numel(lines)
    line=char(strtrim(char(lines{j}))); if isempty(line);continue;end
    if startsWith(line,'component ')
        ref=regexp(line,'^component\s+(\w+)','tokens','once');ref=char(ref{1});if any(strcmp(ref,obsolete));continue;end
    elseif startsWith(line,'connect =')
        inside=char(extractBetweenBrackets(line));ii=strfind(inside,',');assert(~isempty(ii));n=char(strtrim(inside(5:ii(1)-1)));
        terms=regexprep(inside,',\s*(U1|RG[1-6]|RGS[1-6]|C[1-4]|C[678]|J6|R3|RF[123]|CF[123])\.\w+','');
        if strcmp(n,'VBUS');terms=regexprep(terms,',\s*Q[135]\.D','');end
        if strcmp(n,'nFAULT');terms=strrep(terms,', J7.P10','');end
        if strcmp(n,'DRV_nCS');terms=strrep(terms,', J7.P15','');end
        ix=strfind(terms,','); pp='';if ~isempty(ix);pp=strrep(terms(ix(1)+1:end),' ','');end
        netNames{end+1}=n;pins{end+1}=pp;continue
    elseif startsWith(line,'no_erc = [U3.OUT4]')
        line='no_erc = [U3.OUT4,J7.P15]';
    elseif startsWith(line,'net AUX12')
        continue
    end
    fprintf(f,'  %s\n',line);
end
for j=1:numel(newNames)
    n=newNames{j};idx=find(strcmp(n,netNames));
    if isempty(idx);netNames{end+1}=n;pins{end+1}=newPins{j};
    elseif isempty(pins{idx});pins{idx}=newPins{j};
    else;pins{idx}=[pins{idx} ',' newPins{j}];end
end
for j=1:numel(netNames)
    if ~isempty(pins{j});fprintf(f,'  connect=[net.%s,%s]\n',netNames{j},pins{j});end
end
fprintf(f,' }\n');
for j=1:6
  fprintf(f,'%s\n',namedSheet(tsheet,'gateTile',sprintf('gateTile%d',j),sprintf('T%d_',j)));
  fprintf(f,'%s\n',namedSheet(bsheet,'railBoard',sprintf('railBoard%d',j),sprintf('B%d_',j)));
end
fprintf(f,'%s\n%s\n}\n',csheet,namedSheet(hsheet,'faultBoard','faultBoard','TR_'));fclose(f);
function result=namedSheet(templ,original,newName,prefix)
    result=strrep(templ,['sheet ' original ' {'],['sheet ' newName ' {']);
    mm=regexp(templ,'component (\w+)','tokens');
    for j=1:numel(mm)
        v=mm{j};ref=char(v{1});
        result=strrep(result,['component ' ref ' '],['component ' prefix ref ' ']);
        result=strrep(result,['component ' ref '='],['component ' prefix ref '=']);
        result=strrep(result,[',' ref '.'],[',' prefix ref '.']);
        result=strrep(result,[', ' ref '.'],[', ' prefix ref '.']);
    end
end
function [defs,body]=child(path,name,suffix,ports,renamePk)
    c=fileread(path);p=strfind(c,' part "');s=regexp(c,'\s+sheet main \{','start');
    assert(~isempty(p)&&numel(s)==1);defs=c(p(1):s(1)-1);body=strtrim(c(s(1):end));body=strtrim(body(1:end-1));
    defs=regexprep(defs,'part "([^"]+)"',['part "$1~' suffix '"']);
    body=regexprep(body,'part\s*=\s*"([^"]+)"',['part="$1~' suffix '"']);
    if renamePk==1;defs=regexprep(defs,'package\s*=\s*(\w+)','package=TILE_$1');end
    if renamePk==2;defs=regexprep(defs,'package\s*=\s*(\w+)','package=TRIP_$1');end
    body=strrep(body,'sheet main {',['sheet ' name ' {']);
    for k=1:numel(ports)
        v=ports{k};
        body=strrep(body,['sheet ' name ' {'],sprintf('sheet %s {\n port %s : passive',name,v));
        body=strrep(body,['[net.' v ','],['[net.' v ',port.' v ',']);
    end
end
function s=extractBetweenBrackets(line)
    a=strfind(line,'[');b=strfind(line,']');s=line(a(1)+1:b(end)-1);
end
function put(name,data)
    fid=fopen(name,'w');assert(fid>0);fprintf(fid,'%s',data);fclose(fid);
end
