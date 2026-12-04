function audit_devices(layout_file,schematic_file)
% Audits selected manufacturer-sensitive pin maps and mechanical process features.
s=fileread(layout_file);sch=fileread(schematic_file);
names=regexp('CPL CPH VM VDRAIN VCP GHA SHA GLA SPA SNA SNB SPB GLB SHB GHB GHC SHC GLC SPC SNC SOC SOB SOA VREF AGND nFAULT SDO SDI SCLK nSCS ENABLE INHA INLA INHB INLB INHC INLC DVDD GND VGLS EP','\S+','match');
u1=regexp(sch,'(?s)part "DRV8353SRTAT" = \{.*?pins = \[(.*?)\]','tokens','once');
n=regexp(char(u1{1}),'name = (\w+), pad = "(\d+)"','tokens');assert(numel(n)==41);
for k=1:41; v=n{k}; assert(strcmp(names{str2double(v{2})},v{1}));end
net=regexp('PUMP_LO PUMP_HI AUX12 VBUS VCP DRV_UH PH_U DRV_UL KS_U_P KS_U_N KS_V_N KS_V_P DRV_VL PH_V DRV_VH DRV_WH PH_W DRV_WL KS_W_P KS_W_N SENSE_W SENSE_V SENSE_U V3V3 GND nFAULT SPI_MISO SPI_MOSI SPI_CLK DRV_nCS DRV_ENABLE PWM_UH PWM_UL PWM_VH PWM_VL PWM_WH PWM_WL DVDD GND VGLS GND','\S+','match');
maps(s,'U1',net);
% Validate footprint as represented in the native layout, including the exposed pad.
q=package(s,'WQFN40_RTA'); pts=regexp(q,'number = "(\d+)", shape = \w+, size = \[([-\d.]+), ([-\d.]+)\], (?:ratio = [0-9.]+, )?at = \[([-\d.]+), ([-\d.]+)\]','tokens');assert(numel(pts)==41);
for k=1:numel(pts)
  v=pts{k};id=str2double(v{1}); wh=[str2double(v{2}),str2double(v{3})];xy=[str2double(v{4}),str2double(v{5})];
  if id==41; expect=[4.15,4.15,0,0];else; j=mod(id-1,10);g=floor((id-1)/10);
    if g==0;expect=[.60,.22,-2.90,2.25-.50*j];elseif g==1;expect=[.22,.60,-2.25+.50*j,-2.90];elseif g==2;expect=[.60,.22,2.90,-2.25+.50*j];else;expect=[.22,.60,2.25-.50*j,2.90];end
  end
  assert(max(abs([wh xy]-expect))<1e-8);
end
phase={'U','V','W'};
for j=1:3
  p=char(phase{j}); maps(s,sprintf('Q%d',2*j-1),{['G_' p 'H'],'VBUS',['PH_' p]});
  maps(s,sprintf('Q%d',2*j),{['G_' p 'L'],['PH_' p],['LS_' p]});
  maps(s,sprintf('RS%d',j),{['LS_' p],'GND'});
  maps(s,sprintf('CB%d',j),{'VBUS','GND'});
end
maps(s,'D1',{'VBUS','GND'});maps(s,'BR_D1',{'BR_DUMP','BR_SW'});
maps(s,'BR_Q1',{'BR_Q1_GATE','BR_SW','GND_BRAKE'});maps(s,'BR_Q2',{'BR_Q2_GATE','BR_DUMP','BR_SUP24'});
maps(s,'BR_U10',{'BR_PVLED','GND_BRAKE','BR_SUP24','BR_Q2_GATE'});
maps(s,'BR_RS1',{'BR_SUP24','BR_COIL_P'});
jnet={'VBUS','GND','PH_U','PH_V','PH_W'};for j=1:5;map=repmat(jnet(j),1,8);maps(s,sprintf('J%d',j),map);end
fprintf('Verified TI DRV8353S names and circuit nets on all 41 pads, all 40 perimeter pad orientations and pitches, 4.15 mm exposed pad, G-D-S nets for 8 MOSFETs, four shunt polarities, 3 bulk capacitor and two diode polarities, photovoltaic coupler polarity, and 40 press-fit net assignments.\n');
end
function q=package(s,n)
 v=regexp(s,['(?ms)^    package ' n ' = (\{.*?^    \})'],'tokens','once');assert(~isempty(v));q=char(v{1});
end
function maps(s,ref,expect)
 row=regexp(s,['(?m)^    footprint ' ref ' = [^\n]*'],'match','once');assert(~isempty(row));b=regexp(row,'pads = \{([^}]+)\}','tokens','once');p=regexp(b{1},'"(\d+)" = (\w+)','tokens');assert(numel(p)==numel(expect));for j=1:numel(p);v=p{j};assert(strcmp(v{2},expect{str2double(v{1})}));end
end
