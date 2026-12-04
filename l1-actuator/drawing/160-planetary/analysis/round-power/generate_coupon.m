% Component coupon, UCC21520DW, voltage-output model, +12 / negative rail.
% Local gate resistors + low-Vf bypass diode replace ideal 50/300mA current source.
base=fileread('cases/mild08/cell.lib');dk=fileread('cases/mild08/cell.circuit');
% [Ron, Roff diode branch, off|V|, assumed Lbus, Lcommon, Lgate, Iphase]
pop=[150 10 .8 24 3 30 11.432;180 10 .8 24 3 30 11.432;220 10 .8 24 3 30 11.432;220 15 .8 24 3 30 11.432;270 15 .8 24 3 30 11.432;270 22 .8 24 3 30 11.432;270 22 1.0 24 3 30 11.432;270 22 1.0 65 8 65 11.432;270 22 1.0 65 8 65 20;220 15 .8 10 1 5 11.432;220 22 .5 10 1 5 11.432;180 15 .5 10 1 5 11.432;220 10 .5 65 8 65 11.432;220 15 .8 24 3 30 20];
mkdir('coupon');f=fopen('coupon-inputs.csv','w');fprintf(f,'case,Ron_ohm,Roff_ohm,bias_V,Lbus_nH,Lsource_nH,Lgate_nH,phase_A\n');
for j=1:size(pop,1)
    q=pop(j,:);id=sprintf('g%02d',j);path=['coupon/' id];mkdir(path);
    lib=strrep(base,' 24n',sprintf(' %gn',q(4)));lib=strrep(lib,' 3n',sprintf(' %gn',q(5)));lib=strrep(lib,' 30n',sprintf(' %gn',q(6)));lib=strrep(lib,'DC 11.432',sprintf('DC %.6g',q(7)));
    lib=strrep(lib,'-0.3,0.05','-6,4'); lib=strrep(lib,'VNEG NEG SW -0.8',sprintf('VNEG NEG SW -%g',q(3)));
    lib=strrep(lib,'RGATE GF GLPIN 4.7',sprintf('RGATE GF GLPIN %g\nDSINK GLPIN DFAST DFAST\nRFAST DFAST GF %g',q(1),q(2)));
    lib=strrep(lib,'RHOFF GHPIN GHLEAD 5.2',sprintf('RHON GHPIN HOUT %g\nDHFAST GHPIN HF DFAST\nRHFAST HF HOUT %g\nRDRV HOUT GHLEAD 1',q(1),q(2)));
    lib=strrep(lib,'.ends switchcell',sprintf('.model DFAST D(is=1u n=1.1 rs=.3 cjo=5p)\n.ends switchcell'));
    cs=1.65+.05*q(7);d=strrep(dk,'2.1966 V, max = 2.2466 V',sprintf('%g V, max = %g V',cs-.025,cs+.025));d=strrep(d,'from = -0.8 V',sprintf('from = -%g V',q(3)));
    d=strrep(d,'        measure on_gate =',[sprintf('        measure four_us_VGS = { of = edge, value = net.VGSLO, at = 4.208 us }\n        measure two_us_VGS = { of = edge, value = net.VGSLO, at = 2.208 us }\n') '        measure on_gate =']);
    g=fopen([path '/cell.circuit'],'w');fprintf(g,'%s',d);fclose(g);g=fopen([path '/cell.lib'],'w');fprintf(g,'%s',lib);fclose(g);fprintf(f,'%s,%.5g,%.5g,%.5g,%.5g,%.5g,%.5g,%.5g\n',id,q);
end
fclose(f);
