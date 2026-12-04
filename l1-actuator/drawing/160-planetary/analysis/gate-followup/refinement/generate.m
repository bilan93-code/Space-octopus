% Generate a fixed, bounded refinement of the immutable 100/10 ohm c151 cell.
base='../population/native-readout/inputs/c151/';
orig=fileread([base 'cell.lib']); cir=fileread([base 'cell.circuit']);
% Lbus, Lsource, Lgate (nH), Cgd (nF), |Voff|, Von, Cdiode(pF), Ldiode(nH),
% pre-engaged clamp R(ohm), L(nH), Vth(V), Rdrain(mOhm), Rg-internal(ohm).
states=[24 3 30 .9 1.50 12 120 2 1 2 1.65 3.65 2.1;
65 8 65 1.5 1.50 12 120 2 1 2 1.65 3.65 2.1;
65 8 65 1.5 1.35 12.6 350 10 1 2 1.65 3.65 2.1;
65 8 65 1.5 1.65 11.4 350 10 1 2 1.65 3.65 2.1;
65 8 65 1.5 1.35 13.2 350 10 1 2 1.65 3.65 2.1;
65 8 65 1.5 1.65 10.8 350 10 1 2 1.65 3.65 2.1;
65 8 65 1.5 1.35 13.2 350 10 1.5 15 1.65 3.65 2.1;
65 8 65 1.5 1.35 13.2 350 10 1 2 1.20 5.84 2.73;
65 8 65 1.5 1.35 13.2 350 10 .5 2 1.65 3.65 2.1;
65 8 65 1.5 1.65 10.8 350 10 .5 2 1.65 3.65 2.1;
65 8 65 1.5 1.35 13.2 350 10 .5 2 1.20 5.84 2.73;
65 8 65 1.5 1.65 13.2 350 10 .5 2 1.65 3.65 2.1];
labels={'nominal','long','prior_fast','prior_slow','fast10','slow10','weak_fast10','warm_fast10','tight_fast10','tight_slow10','warm_tight_fast10','tight_highpos_deepneg'};
if ~exist('runs','dir'),mkdir('runs');end
f=fopen('cases.csv','w');fprintf(f,'id,scenario,phase_A,static_transfer,ron_ohm,roff_ohm,bus_V,bus_nH,source_nH,gate_nH,cgd_nF,off_bias_magnitude_V,positive_V,diode_pF,diode_loop_nH,clamp_ohm,clamp_nH,VTO_V,Rterminal_mohm,Rgate_internal_ohm,step_ns\n');
for j=1:2
    amps=[11.432 13.190500937885];transfer=[.75 .65];phase=amps(j);
    for i=1:size(states,1)
        id=sprintf('r%02d',(j-1)*12+i);s=states(i,:);p=['runs/' id];if ~exist(p,'dir'),mkdir(p);end
        l=orig;k=cir;
        sfrom={'RHON GHPIN HOUT 100','RGATE GF GLPIN 100','ILOAD BUS SW DC 11.432','LBUS BPRE DH 65n','LSH SHI SW 8n','LSL SL SEXT 8n','LGH GHLEAD NEG 65n','LGATE OUT GF 65n','CGDH GHI DHINT 1.5n','CGDL GLO DL 1.5n','VNEG NEG SW -1.5','VNL NLOW SEXT -1.5','cjo=120p','LNC NCL GLPIN 2n','LHC HCL GHPIN 2n','RLOCAL GHPIN CCLAMP 1','LLOCAL CCLAMP NEG 2n','vto=1.65','RHD DH DHINT 3.65m','RLD SW DL 3.65m','RGIH GHI GHPIN 2.1','RGIL GLPIN GLO 2.1'};
        sto={'RHON GHPIN HOUT 90.9','RGATE GF GLPIN 90.9',sprintf('ILOAD BUS SW DC %.13g',phase),sprintf('LBUS BPRE DH %gn',s(1)),sprintf('LSH SHI SW %gn',s(2)),sprintf('LSL SL SEXT %gn',s(2)),sprintf('LGH GHLEAD NEG %gn',s(3)),sprintf('LGATE OUT GF %gn',s(3)),sprintf('CGDH GHI DHINT %gn',s(4)),sprintf('CGDL GLO DL %gn',s(4)),sprintf('VNEG NEG SW %g',-s(5)),sprintf('VNL NLOW SEXT %g',-s(5)),sprintf('cjo=%gp',s(7)),sprintf('LNC NCL GLPIN %gn',s(8)),sprintf('LHC HCL GHPIN %gn',s(8)),sprintf('RLOCAL GHPIN CCLAMP %g',s(9)),sprintf('LLOCAL CCLAMP NEG %gn',s(10)),sprintf('vto=%g',s(11)),sprintf('RHD DH DHINT %gm',s(12)),sprintf('RLD SW DL %gm',s(12)),sprintf('RGIH GHI GHPIN %g',s(13)),sprintf('RGIL GLPIN GLO %g',s(13))};
        for h=1:numel(sfrom),assert(numel(strfind(l,sfrom{h}))==1);l=strrep(l,sfrom{h},sto{h});end
        k=strrep(k,'from = -1.5 V, to = 12 V',sprintf('from = %g V, to = %g V',-s(5),s(6)));
        k=strrep(k,'step = 2 ns','step = 1 ns');
        k=strrep(k,'min = 2.196600 V, max = 2.246600 V',sprintf('min = %.6f V, max = %.6f V',1.65+.05*phase-.025,1.65+.05*phase+.025));
        fh=fopen([p '/cell.lib'],'w');fprintf(fh,'%s',l);fclose(fh);fh=fopen([p '/cell.circuit'],'w');fprintf(fh,'%s',k);fclose(fh);
        fprintf(f,'%s,%s,%.12g,%.2f,90.9,10,54',id,labels{i},phase,transfer(j));fprintf(f,',%.7g',s);fprintf(f,',1\n');
    end
end
fclose(f);fprintf('Created %d unique native trajectories.\n',2*size(states,1));
