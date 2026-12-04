% RunMat 0.7.2. The runner stages the two immutable coupon templates beside this script.
lc=fileread('template.lib'); dc=fileread('template.circuit');
f=fopen('cases.csv','w');
fprintf(f,'id,corner,ron_ohm,roff_ohm,current_A,bus_V,bias_V,bus_nH,source_nH,gate_nH,cgd_nF,diode_pF,clamp_nH,dt_ns,positive_V\n');
% Current, bus, absolute negative rail, L bus/source/gate, Miller, Schottky Cjo,
% local clamp L, native maximum step, and positive rail.
conditions=[11.432 54 1.5 24 3 30 .9 120 2 2 12;
            11.432 54 1.5 65 8 65 1.5 120 2 2 12];
count=0;
for corner=1:2
    for ron=[47 68 82 100 120 150 180]
        for roff=[2.2 4.7 10]
            print_case(f,count+1,corner,ron,roff,conditions(corner,:),lc,dc);count=count+1;
        end
    end
end
% Additional variation grid. The three populations are compared against identical
% imposed conditions. A missing negative bias is an injected fault case.
if exist('additional.csv','file')
    rows=readmatrix('additional.csv');
    for j=1:size(rows,1)
        row=rows(j,:);print_case(f,count+1,row(1),row(2),row(3),row(4:14),lc,dc);count=count+1;
    end
end
assert(count==217);fclose(f);fprintf('Built %d native commutation decks.\n',count);

function print_case(f,id,corner,ron,roff,s,lc,dc)
    lib=lc; deck=dc; assert(numel(s)==11);
    old={'ILOAD BUS SW DC 11.432','LBUS BPRE DH 24n','LSH SHI SW 3n','LSL SL SEXT 3n','LGH GHLEAD NEG 30n','LGATE OUT GF 30n','CGDH GHI DHINT 0.9n','CGDL GLO DL 0.9n','RHON GHPIN HOUT 180','RGATE GF GLPIN 180','RHFAST HF HOUT 10','RFAST DFAST GF 10','VNEG NEG SW -1.5','VNL NLOW SEXT -1.5','cjo=120p','LNC NCL GLPIN 2n','LHC HCL GHPIN 2n'};
    new={sprintf('ILOAD BUS SW DC %g',s(1)),sprintf('LBUS BPRE DH %gn',s(4)),sprintf('LSH SHI SW %gn',s(5)),sprintf('LSL SL SEXT %gn',s(5)),sprintf('LGH GHLEAD NEG %gn',s(6)),sprintf('LGATE OUT GF %gn',s(6)),sprintf('CGDH GHI DHINT %gn',s(7)),sprintf('CGDL GLO DL %gn',s(7)),sprintf('RHON GHPIN HOUT %g',ron),sprintf('RGATE GF GLPIN %g',ron),sprintf('RHFAST HF HOUT %g',roff),sprintf('RFAST DFAST GF %g',roff),sprintf('VNEG NEG SW %g',-s(3)),sprintf('VNL NLOW SEXT %g',-s(3)),sprintf('cjo=%gp',s(8)),sprintf('LNC NCL GLPIN %gn',s(9)),sprintf('LHC HCL GHPIN %gn',s(9))};
    for k=1:numel(old);assert(numel(strfind(lib,old{k}))==1);lib=strrep(lib,old{k},new{k});end
    deck=strrep(deck,'dc = 54 V',sprintf('dc = %g V',s(2)));
    deck=strrep(deck,'from = -1.5 V, to = 12 V',sprintf('from = %g V, to = %g V',-s(3),s(11)));
    deck=strrep(deck,'step = 2 ns',sprintf('step = %g ns',s(10)));
    % Original sampled-CSA target is specific to 11.432 A.
    ref=1.65+.05*s(1);
    deck=strrep(deck,'min = 2.1966 V, max = 2.2466 V',sprintf('min = %.6f V, max = %.6f V',ref-.025,ref+.025));
    % Separate topology sensitivity: quiet gate is already clamped when the
    % opposite device commutates. The hard-switching channel keeps the original
    % coupon discharge circuit. Interlock, power-up and release require hardware.
    [cr,cl]=clamp_branch(corner);
    if cr>0
        branch=sprintf('RLOCAL GHPIN CCLAMP %.6g\nLLOCAL CCLAMP NEG %.6gn\n',cr,cl);
        lib=strrep(lib,'.ends switchcell',[branch '.ends switchcell']);
    end
    name=sprintf('c%03d',id);mkdir(name);
    file=fopen([name '/cell.circuit'],'w');fprintf(file,'%s',deck);fclose(file);
    file=fopen([name '/cell.lib'],'w');fprintf(file,'%s',lib);fclose(file);
    [lib,deck]=pin_monitors(lib,deck,cr);
    obs=sprintf('v%03d',id);mkdir(obs);
    file=fopen([obs '/cell.circuit'],'w');fprintf(file,'%s',deck);fclose(file);
    file=fopen([obs '/cell.lib'],'w');fprintf(file,'%s',lib);fclose(file);
    fprintf(f,'%s,%d,%.5g,%.5g',name,corner,ron,roff);fprintf(f,',%.7g',s);fprintf(f,'\n');
end
