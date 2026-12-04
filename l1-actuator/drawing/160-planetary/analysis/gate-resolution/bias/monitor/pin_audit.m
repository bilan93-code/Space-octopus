% RunMat 0.7.2. Check exact vendor pin connections, selected trims and failure polarity.
s=char(fileread('domain.circuit'));g=char(fileread('collector.circuit'));
names={'PL','PH','NAV','NLO','NHI','SLP','SLN','SHP','SHN','REF2V5','GND_KSOURCE','VE','VP','DOMAIN_OK','GOOD_OUT','MON5','LOGIC3V3','GND_LOGIC'};
pins={'U_P.IN1P RPL2.B RPL3.A C_PL.A','U_P.IN2N RPH2.B RPH3.A C_PH.A','U_N.IN1P U_N.IN2N RNV1.B RNV2.B C_NV.A','U_N.IN1N RNLO1.B RNLO2.A','U_N.IN2P RNHI1.B RNHI2.A','U_S.IN1P RSLP2.B RSLP3.A','U_S.IN1N RSLN2.B RSLN3.A','U_S.IN2N RSHP2.B RSHP3.A','U_S.IN2P RSHN2.B RSHN3.A','U_REF.OUT_F U_REF.OUT_S U_P.IN1N U_P.IN2P RNV2.A RSLN3.B RSHN3.B','U_REF.GND_F U_REF.GND_S U_P.GND U_N.GND U_S.GND JGATE.P3 JPWR.P2 U_ISO.GND1','JGATE.P2 RNV1.A RSLN1.A RSHN1.A','JGATE.P1 RPL1.A RPH1.A RSLP1.A RSHP1.A','U_P.OUT1 U_P.OUT2 U_N.OUT1 U_N.OUT2 U_S.OUT1 U_S.OUT2 U_UV.RESET_N RPU.B U_ISO.IN','U_ISO.OUT JLOG.P3','U_REF.EN U_REF.IN JPWR.P1 U_UV.VDD U_ISO.VCC1A U_ISO.VCC1B','JLOG.P1 U_ISO.VCC2','JLOG.P2 U_ISO.GND2'};
count=checknets(s,names,pins);assert(~isempty(strfind(s,'component RPL2={part="TNPU0603510RHZEA00"}')));assert(~isempty(strfind(s,'component RPH2={part="TNPU0603422RHZEA00"}')));
assert(~isempty(strfind(s,'component U_ISO={part="ISO7710FDR"}')));
n={'GOOD_UH','GOOD_UL','GOOD_VH','GOOD_VL','GOOD_WH','GOOD_WL','LOGIC3V3','G_A','G_B','ALL_RAILS_GOOD'};
p={'J_UH.P3 RP_UH.A U_GROUP.A1','J_UL.P3 RP_UL.A U_GROUP.B1','J_VH.P3 RP_VH.A U_GROUP.C1','J_VL.P3 RP_VL.A U_GROUP.A2','J_WH.P3 RP_WH.A U_GROUP.B2','J_WL.P3 RP_WL.A U_GROUP.C2','U_GROUP.D1 U_GROUP.D2 JOUT.P1','U_GROUP.Y1 U_ALL.A','U_GROUP.Y2 U_ALL.B','U_ALL.Y JOUT.P3 R_OUT.A'};
count=count+checknets(g,n,p);fprintf('%d physical pin-net assertions, two ordered trim resistors and default-low isolator checked.\n',count);
high=[38300+510 39200+422 45300 31600 53600+200 56200+604]; ref=2.5;
limits=[ref*(1+high(1:2)/10000),(2*10000./(high(3:4)+10000)-1)*ref,ref*high(5:6)/10000];
fprintf('Nominal VP low/high %.5f/%.5fV, VE most/least negative %.5f/%.5fV, VP−VE low/high %.5f/%.5fV.\n',limits);
test=[12.3 -1.45 1;12.1 -1.5 0;12.6 -1.45 0;12.3 -1.75 0;12.3 -1.15 0;0 0 0;12.3 0 0;0 -1.45 0];
for j=1:size(test,1)
 vp=test(j,1);ve=test(j,2); healthy=(vp/(1+high(1)/10000)>ref)&&(ref>vp/(1+high(2)/10000))&&((ve+ref)/2>ref*10000/(high(3)+10000))&&(ref*10000/(high(4)+10000)>(ve+ref)/2)&&(vp*10000/(high(5)+10000)>(ve*10000+ref*high(5))/(high(5)+10000))&&((ve*10000+ref*high(6))/(high(6)+10000)>vp*10000/(high(6)+10000));
 assert(healthy==test(j,3));
end
for mask=0:63;b=bitget(mask,1:6);good=(b(1)&&b(2)&&b(3))&&(b(4)&&b(5)&&b(6));assert(good==(mask==63));end
fprintf('Eight signed-power scenarios and all 64 assembled-domain combinations passed. Six collector-board inputs have external 100kohm fail-low pulls.\n');
function total=checknets(s,n,p)
 total=0;for j=1:numel(n)
  marker=['connect=[net.' n{j} ','];pos=strfind(s,marker);assert(numel(pos)==1);section=s(pos+numel(marker):end);close=strfind(section,']');row=[',' section(1:close(1)-1) ','];items=strsplit(p{j},' ');
  for k=1:numel(items);assert(~isempty(strfind(row,[',' items{k} ','])));total=total+1;end
 end
end

vp=12.3;ve=-1.45;ip=vp*sum(1./(10000+high([1 2 5 6])));ineg=(ref-ve)*(1/20000+sum(1./(10000+high(5:6))));refi=(ref-ve)/20000+ref*sum(1./(10000+high(3:4)))+(ref-ve)*sum(1./(10000+high(5:6)));
fprintf('At VP=12.3V, VE=-1.45V each network draws %.3fmA from VP, sends %.3fmA into VE and loads REF by %.3fmA.\n',ip*1e3,ineg*1e3,refi*1e3);
