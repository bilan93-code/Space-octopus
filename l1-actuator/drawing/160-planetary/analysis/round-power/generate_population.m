% Real DRV8353S register and passive population alternatives. The strong sink
% is approximated with 0.5 ohm, and MOS internal gate resistance is 2.1 ohms.
base=fileread('cases/slow/cell.lib'); deck=fileread('cases/slow/cell.circuit');
% [external series ohms, off-side external ohms, peak active sink A, comm nH, common nH, gate nH, Iphase]
names={'R0_50','R1_50','R2r2_50','R0_weak','R0_long','R0_longweak','R0_long20','R0_fast_sink','split_180','split_270','split_330','split_270_long','split_270_weak','split_270_long20','original_highsink'};
q=[.01 .01 .30 24 3 30 11.432;1 1 .30 24 3 30 11.432;2.2 2.2 .30 24 3 30 11.432;.01 .01 .30 24 3 30 15.589;.01 .01 .30 65 8 65 11.432;.01 .01 .30 65 8 65 15.589;.01 .01 .30 65 8 65 20;.01 .01 .60 24 3 30 11.432;180 4.7 .30 24 3 30 11.432;270 4.7 .30 24 3 30 11.432;330 4.7 .30 24 3 30 11.432;270 4.7 .30 65 8 65 11.432;270 4.7 .30 24 3 30 15.589;270 4.7 .30 65 8 65 20;4.7 4.7 .6 24 3 30 11.432];
mkdir('population');
f=fopen('population-inputs.csv','w');fprintf(f,'case,turn_on_R_ohm,turn_off_R_ohm,sink_A,Lbus_nH,Lsource_nH,Lgate_nH,phase_A\n');
for j=1:numel(names)
    p=q(j,:);id=names{j};path=['population/' id];mkdir(path);
    lib=strrep(base,' 24n',sprintf(' %gn',p(4)));lib=strrep(lib,' 3n',sprintf(' %gn',p(5)));lib=strrep(lib,' 30n',sprintf(' %gn',p(6)));
    lib=strrep(lib,'-0.3,0.05',sprintf('-%g,0.05',p(3)));lib=strrep(lib,' 11.432',sprintf(' %g',p(7)));
    lib=strrep(lib,'RHOFF GHPIN GHLEAD 5.2',sprintf('RHOFF GHPIN GHLEAD %g',p(2)+.5));
    if strncmp(id,'split',5)
        % Split on/off drive, Schottky cathode on driver side. The opposite
        % identical network is also present on its gate, including Vf loss.
        lib=strrep(lib,'RGATE GF GLPIN 4.7',sprintf('RGATE GF GLPIN %g\nDSINK GLPIN DFAST DFAST\nRFAST DFAST GF %g',p(1),p(2)));
        lib=strrep(lib,sprintf('RHOFF GHPIN GHLEAD %g',p(2)+.5),sprintf('RHON GHPIN HOUT %g\nDHFAST GHPIN HF DFAST\nRHFAST HF HOUT %g\nRDRV HOUT GHLEAD .5',p(1),p(2)));
        lib=strrep(lib,'.ends switchcell',sprintf('.model DFAST D(is=1u n=1.1 rs=.3 cjo=5p)\n.ends switchcell'));
    else
        lib=strrep(lib,'RGATE GF GLPIN 4.7',sprintf('RGATE GF GLPIN %g',p(1)));
    end
    pred=1.65+.05*p(7);dk=strrep(deck,'2.1966 V, max = 2.2466 V',sprintf('%g V, max = %g V',pred-.025,pred+.025));
    dk=strrep(dk,'        measure on_gate =',[sprintf('        measure four_us_VGS = { of = edge, value = net.VGSLO, at = 4.208 us }\n        measure two_us_VGS = { of = edge, value = net.VGSLO, at = 2.208 us }\n') '        measure on_gate =']);
    g=fopen([path '/cell.circuit'],'w');fprintf(g,'%s',dk);fclose(g);g=fopen([path '/cell.lib'],'w');fprintf(g,'%s',lib);fclose(g);
    fprintf(f,'%s,%.5g,%.5g,%.5g,%.5g,%.5g,%.5g,%.5g\n',id,p);
end
fclose(f);
