% Native two-polarity cell. Power devices and the low-side shunt remain fixed.
% Only active gate/quiet gate and the physical load connection change polarity.
base=fileread('../../round-power/cases/static54/cell.circuit');
cut=strfind(base,'    simulation switching {');common=base(1:cut(1)-1);
first=strfind(common,'    part ');common=common(1:first(1)-1);
ports={'BUS','CMD','VDSH','VDSL','VGSH','VGSL','IHI','ILO','CROSS','VSH','CSA','ILMAG','POWER','RET'};
mon=ports(3:end-1);
common=[common sprintf('    part "SWITCH_CELL" = {\n        category = integrated_circuit, prefix = "U", package = "SOIC14",\n        manufacturer = "Project", description = "Instrumented numerical cell",\n        spice = { library = "cell.lib", model = switchcell, nodes = [%s] },\n        pins = [\n',strjoin(ports,','))];
for j=1:length(ports)
    sep=',';if j==length(ports),sep='';end
    common=[common sprintf('            {name = %s, pad = "%d", type = passive}%s\n',ports{j},j,sep)];
end
common=[common sprintf('        ]\n    }\n    sheet main {\n        component U1 = {part = "SWITCH_CELL"}\n        net BUS = {power_flag = true}\n        net GND = {power_flag = true}\n        connect = [net.BUS, U1.BUS]\n        connect = [net.GND, U1.RET]\n')];
for j=2:length(ports)-1
    n=ports{j};common=[common sprintf('        port %s : passive\n        connect = [net.%s, port.%s, U1.%s]\n',n,n,n,n)];
end
common=[common sprintf('    }\n    simulation switching {\n        sheet = main\n        source VBUS = { p = net.BUS, dc = 54 V }\n')];
mkdir('runs');fi=fopen('cases.tsv','w');fprintf(fi,'case\tdriver\tactive_FET\tload\tcorner\tstep_ns\tsupply_V\tcommand_A\twarm_pulse_us\ttest_edge_us\tLcomm_nH\tLsource_nH\tLgate_nH\tCgd_nF\tVthreshold_V\n');
for d=1:2
 for side=1:2
  for family=1:4
    steps=[2 1 .5];if family==4,steps=1;end
    for step=steps
      drivers={'drv8353','ucc21520'};dirs={'low','high'};families={'current','pulse','adverse','warmvt'};
      nm=sprintf('%s_%s_%s_%03d',drivers{d},dirs{side},families{family},round(100*step));folder=['runs/' nm];mkdir(folder);
      I=11.432;ld=24;ls=3;lg=30;cg=.9;vt=1.65;if family==3,ld=65;ls=8;lg=65;cg=1.5;end;if family==4,vt=1.2;end
      if d==1,bias=0;else,bias=-1.5;end
      loadtype='current';pw=0;edge=.2;stop=9.8;
      if family==2 || family==3,loadtype='inductor';if d==1,pw=64.28+.12*(side-1)+.04*(family==3);else,pw=65.20+.12*(side-1)+.23*(family==3);end;edge=.2+pw+5;stop=edge+9.6;end
      lib=sprintf('* SI netlist. Fixed physical high and low device, 10 microohm intrinsic-channel monitors.\n.subckt switchcell %s\n',strjoin(ports,' '));
      if side==1,la='BUS';lb='SW';active='L';quiet='H';vs='SEXT';vo='SW'; else,la='SW';lb='RET';active='H';quiet='L';vs='SW';vo='SEXT';end
      if strcmp(loadtype,'current')
        lib=[lib sprintf('IFIX %s %s DC %.6f\nBIL ILMAG RET V={%.6f}\n',la,lb,I,I)];
      else
        lib=[lib sprintf('RLOAD %s NWIND .100\nLLOAD NWIND %s 300u\nELOAD ILMAG RET %s NWIND 10\n',la,lb,la)];
      end
      lib=[lib sprintf('RBUS BUS BPRE .030\nLBUS BPRE DH %gn\nRHD DH DHINT .00365\nRHMON DHINT HDCH .00001\nMHI HDCH GHI SHI SHI DMOS L=1u W=1u\nDHI SHI DHINT DBODY\nCGSH GHI SHI 11.07n\nCGDH GHI DHINT %gn\nCDSH DHINT SHI .4n\nLSH SHI SW %gn\nRGIH GHI GHPIN 2.1\nRLD SW DL .00365\nRLMON DL LDCH .00001\nMLO LDCH GLO SL SL DMOS L=1u W=1u\nDLO SL DL DBODY\nCGSL GLO SL 11.07n\nCGDL GLO DL %gn\nCDSL DL SL .4n\nLSL SL SEXT %gn\nRGIL GLPIN GLO 2.1\nRSH SEXT RET .01\n',ld,cg,ls,cg,ls)];
      gp=['G' active 'PIN'];go=['G' quiet 'PIN'];
      if d==1
        lib=[lib sprintf('BOUT %s OUT I={limit((V(CMD,RET)-V(OUT,%s))/1,-0.3,0.15)}\nLGATE OUT GF %gn\nRGATE GF %s 4.7\nRHOFF %s OFFLEAD 5.2\nLHOFF OFFLEAD %s %gn\n',vs,vs,lg,gp,go,vo,lg)];
      else
        lib=[lib sprintf('BOUT %s OUT I={limit((V(CMD,RET)-V(OUT,%s))/1,-6,4)}\nLGATE OUT GF %gn\nRGATE GF %s 180\nDSINK %s DFAST DFAST\nRFAST DFAST GF 10\nRHON %s HOUT 180\nDHFAST %s HF DFAST\nRHFAST HF HOUT 10\nRDRV HOUT GHLEAD 1\nVNEG NEG %s -1.5\nLGH GHLEAD NEG %gn\nVNL NLOW %s -1.5\nDNA NLOW ACL DFAST\nLAC ACL %s 2n\nDNO NEG OCL DFAST\nLOC OCL %s 2n\n.model DFAST D(is=1e-06 n=1.1 rs=.09 cjo=120p)\n',vs,vs,lg,gp,gp,go,go,vo,lg,vs,gp,go)];
      end
      lib=[lib sprintf('RWEAK OUT %s 10meg\nRBL GLPIN SEXT 47k\nRBH GHPIN SW 47k\nEH VDSH RET DH SW 1\nEL VDSL RET SW SEXT 1\nEGH VGSH RET GHI SHI 1\nEGL VGSL RET GLO SL 1\nEIH IHI RET DHINT HDCH 100000\nEIL ILO RET DL LDCH 100000\nBCROSS CROSS RET V={max(0,min(V(IHI,RET),V(ILO,RET)))}\nESH VSH RET SEXT RET 1\nBCS CRAW RET V={limit(1.65+5*V(SEXT,RET),0.05,3.25)}\nRF CRAW CSA 1k\nCF CSA RET 54p\n',vs)];
      if side==1,lib=[lib sprintf('BPOW POWER RET V={V(SW,SEXT)*V(SW,DL)/.00365}\n')];else,lib=[lib sprintf('BPOW POWER RET V={V(DH,SW)*V(DH,DHINT)/.00365}\n')];end
      lib=[lib sprintf('.model DMOS NMOS(level=1 vto=%g kp=465 lambda=0)\n.model DBODY D(is=1n n=1.4 rs=3m tt=8n)\n.ends switchcell\n',vt)];
      dk=common;
      if strcmp(loadtype,'inductor'),dk=[dk sprintf('        option method = gear\n        option itl4 = 100\n')];end
      if strcmp(loadtype,'current'),src=sprintf('pulse = {from = %g V, to = 12 V, delay = .2 us, rise = 8 ns, fall = 8 ns, width = 6 us, period = 12 us}',bias);else
        t=[0 .2 .208 .2+pw .208+pw edge edge+.008 edge+6 edge+6.008 stop];v=[bias bias 12 12 bias bias 12 12 bias bias];pairs={};for n=1:numel(t),pairs{n}=sprintf('[%.5f us, %g V]',t(n),v(n));end;src=['pwl = [' strjoin(pairs,', ') ']'];end
      dk=[dk sprintf('        source DRIVER = {p = net.CMD, %s}\n        analysis edge = tran {stop = %.8g us, step = %.8g ns, max_step = %.8g ns}\n',src,stop,step,step)];
      if side==1,act='VGSL';off='VGSH';actd='VDSL';offd='VDSH';else,act='VGSH';off='VGSL';actd='VDSH';offd='VDSL';end
      names={'active_vgs_max','active_vgs_min','off_vgs_max','off_vgs_min','active_vds_max','off_vds_max','overlap_peak','overlap_avg','CSA_min','CSA_max','SHUNT_min','SHUNT_max','phase_edge','phase_on','phase_off','high_on','low_on','high_free','low_free','shunt_free','shunt_on','CSA_free','CSA_on','VDS_on','energy_proxy'};
      nets={act,act,off,off,actd,offd,'CROSS','CROSS','CSA','CSA','VSH','VSH','ILMAG','ILMAG','ILMAG','IHI','ILO','IHI','ILO','VSH','VSH','CSA','CSA',actd,'POWER'};
      ops={'max','min','max','min','max','max','max','average','min','max','min','max','value','value','value','value','value','value','value','value','value','value','value','value','average'};
      for m=1:numel(names)
        if strcmp(ops{m},'value')
          sample=edge+4.8;if m==13||m==18||m==19||m==20||m==22,sample=edge-.08;end;if m==15,sample=edge+8.8;end;win=sprintf('at = %.8g us',sample);
        else,win=sprintf('from = %.8g us, to = %.8g us',edge-.1,stop);end
        dk=[dk sprintf('        measure %s = {of = edge, %s = net.%s, %s}\n',names{m},ops{m},nets{m},win)];
      end
      dk=[dk sprintf('    }\n}\n')];
      if side==2 && strcmp(loadtype,'inductor')
        % Numerical reference at the positive bus. Drive and measured voltages
        % remain differential. The low-side shunt and physical supply do not move.
        dk=strrep(dk,'connect = [net.BUS, U1.BUS]','connect = [net.GND, U1.BUS]');
        dk=strrep(dk,'connect = [net.GND, U1.RET]','connect = [net.BUS, U1.RET]');
        dk=strrep(dk,'dc = 54 V','dc = -54 V');
        dk=strrep(dk,'source DRIVER = {p = net.CMD,','source DRIVER = {p = net.CMD, n = net.BUS,');
        outputs={'VDSH','VDSL','VGSH','VGSL','IHI','ILO','CROSS','VSH','POWER','CRAW','ILMAG','CSA'};
        for k=1:length(outputs),lib=strrep(lib,[' ' outputs{k} ' RET '],[' ' outputs{k} ' BUS ']);end
        lib=strrep(lib,'V(IHI,RET)','V(IHI,BUS)'); lib=strrep(lib,'V(ILO,RET)','V(ILO,BUS)');
      end
      f=fopen([folder '/cell.lib'],'w');fprintf(f,'%s',lib);fclose(f);f=fopen([folder '/cell.circuit'],'w');fprintf(f,'%s',dk);fclose(f);
      fprintf(fi,'%s\t%s\t%s\t%s\t%s\t%g\t54\t%.3f\t%.3f\t%.3f\t%g\t%g\t%g\t%g\t%g\n',nm,drivers{d},dirs{side},loadtype,families{family},step,I,pw,edge,ld,ls,lg,cg,vt);
    end
  end
 end
end
fclose(fi);
% Euler cross-check uses identical component values and PWL excitation.
mkdir('euler'); files=dir('runs');
for j=1:length(files)
 n=files(j).name; if ~isempty(strfind(n,'_pulse_')) || ~isempty(strfind(n,'_adverse_'))
    p=['euler/' n];mkdir(p);k=fileread(['runs/' n '/cell.circuit']);k=strrep(k,'option method = gear','option method = euler');
    o=fopen([p '/cell.circuit'],'w');fprintf(o,'%s',k);fclose(o);q=fileread(['runs/' n '/cell.lib']);o=fopen([p '/cell.lib'],'w');fprintf(o,'%s',q);fclose(o);
 end
end
