% Native schematic for three precision difference amplifiers and mid-rail buffer.
f=fopen('phase-csa.circuit','w');assert(f>=0);
fprintf(f,'runmat 0.7\nstd 1\nuse "./footprints.circuit"\ncircuit phase_csa {\n root = main\n');
fprintf(f,' part "OPA320AIDBVR" = { category = ic, prefix = "U", manufacturer = "Texas Instruments", package = SOT5, datasheet = "https://www.ti.com/lit/ds/symlink/opa320.pdf", pins = [{ name = OUT, pad = "1", type = output },{ name = AG, pad = "2", type = power_in },{ name = PLUS, pad = "3", type = input },{ name = NEG, pad = "4", type = input },{ name = VP, pad = "5", type = power_in }] }\n');
parts={'TNPW08052K00BEEA','TNPW080510K0BEEA','RC0805FR-07100RL','C0805C102J5GACTU','C0805C104K5RACTU','C0805C105K8RACTU'};
value={'2 kohm','10 kohm','100 ohm','1 nF','100 nF','1 uF'};
for i=1:numel(parts)
 if i<=3;cat='resistor';prefix='R';prop='resistance';else;cat='capacitor';prefix='C';prop='capacitance';end
 vendor='KEMET';if i<=2;vendor='Vishay';elseif i==3;vendor='Yageo';end
 fprintf(f,' part "%s" = { category = %s, prefix = "%s", manufacturer = "%s", package = BR0805, params = { %s = "%s" }, pins = [ { name = A, pad = "1", type = passive }, { name = B, pad = "2", type = passive } ] }\n',parts{i},cat,prefix,vendor,prop,value{i});
end
fprintf(f,' sheet main {\n');
ports={'VDDA3V3','AGND','REF_HALF'};ground='';rail='';ref='';
for ph={'U','V','W'}
 a=char(ph{1});name=['A' a];r=['R' a];c=['C' a];ports=[ports {['KS_' a '_P'],['KS_' a '_N'],['CSA_' a],['ADC_' a]}];
 fprintf(f,' component %s = { part = "OPA320AIDBVR" }\n',name);
 for k=1:5
  idx=[1 2 1 2 3];fprintf(f,' component %s%d = { part = "%s" }\n',r,k,parts{idx(k)});
 end
 fprintf(f,' component %s1 = { part = "%s" }\n component %s2 = { part = "%s" }\n',c,parts{4},c,parts{5});
 fprintf(f,' connect = [net.KS_%s_P,port.KS_%s_P,%s1.A]\n connect = [net.KS_%s_N,port.KS_%s_N,%s3.A]\n',a,a,r,a,a,r);
 fprintf(f,' connect = [net.SUM_POS_%s,%s1.B,%s2.A,%s.PLUS]\n connect = [net.SUM_NEG_%s,%s3.B,%s4.A,%s.NEG]\n',a,r,r,name,a,r,r,name);
 fprintf(f,' connect = [net.CSA_%s,port.CSA_%s,%s.OUT,%s4.B,%s5.A]\n connect = [net.ADC_%s,port.ADC_%s,%s5.B,%s1.A]\n',a,a,name,r,r,a,a,r,c);
 ground=[ground ',' name '.AG,' c '1.B,' c '2.B'];rail=[rail ',' name '.VP,' c '2.A'];ref=[ref ',' r '2.B'];
end
for j=1:numel(ports);fprintf(f,' port %s : passive\n',ports{j});end
fprintf(f,' component AR = { part = "OPA320AIDBVR" }\n component RR1 = { part = "%s" }\n component RR2 = { part = "%s" }\n component CR1 = { part = "%s" }\n component CR2 = { part = "%s" }\n component CR3 = { part = "%s" }\n',parts{2},parts{2},parts{5},parts{5},parts{6});
fprintf(f,' net VDDA3V3 = { power_flag = true }\n net AGND = { power_flag = true }\n');
fprintf(f,' connect = [net.VDDA3V3,port.VDDA3V3,AR.VP,RR1.A,CR2.A,CR3.A%s]\n',rail);
fprintf(f,' connect = [net.AGND,port.AGND,AR.AG,RR2.B,CR1.B,CR2.B,CR3.B%s]\n',ground);
fprintf(f,' connect = [net.HALFDIV,RR1.B,RR2.A,CR1.A,AR.PLUS]\n connect = [net.REF_HALF,port.REF_HALF,AR.OUT,AR.NEG%s]\n }\n}\n',ref);fclose(f);
