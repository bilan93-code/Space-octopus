function write_cell(folder,s)
% SI component statements are adapted from the clean-sheet c151 native model.
% The motor current source is wired from supply to phase for hard low-side
% operation and from phase to return for hard high-side operation.
% I,Vbus,Vcc,|Vee|,Ron,Roff,Lbus,Lshared,Lgate,Cgd,Ldiode,Rclamp,Lclamp,
% VTO,Rdrain_mohm,Rgate_internal,direction(0 low),RdriverUp,RdriverDown,
% effective drive Cgd and diode C already defined, external diode C in pF, dt.
    old='../../gate-followup/population/native-readout/inputs/c151/';
    cu=fileread([old 'cell.circuit']);l=fileread([old 'cell.lib']);
    high=s(17)==1;if high,from='SW RET';ag='GHPIN';qg='GLPIN';as='SW';qs='SEXT';else,from='BUS SW';ag='GLPIN';qg='GHPIN';as='SEXT';qs='SW';end
    split=strsplit(l,sprintf('\n'));lines={};
    for i=1:numel(split)
        v=char(split{i});args=strsplit(v,' ');n=char(args{1});
        if strcmp(n,'ILOAD'),v=sprintf('ILOAD %s DC %.12g',from,s(1));
        elseif strcmp(n,'LBUS'),v=sprintf('LBUS BPRE DH %gn',s(7));
        elseif strcmp(n,'LSH'),v=sprintf('LSH SHI SW %gn',s(8));
        elseif strcmp(n,'LSL'),v=sprintf('LSL SL SEXT %gn',s(8));
        elseif strcmp(n,'CGDH'),v=sprintf('CGDH GHI DHINT %gn',s(10));
        elseif strcmp(n,'CGDL'),v=sprintf('CGDL GLO DL %gn',s(10));
        elseif strcmp(n,'RHD'),v=sprintf('RHD DH DHINT %gm',s(15));
        elseif strcmp(n,'RLD'),v=sprintf('RLD SW DL %gm',s(15));
        elseif strcmp(n,'RGIH'),v=sprintf('RGIH GHI GHPIN %g',s(16));
        elseif strcmp(n,'RGIL'),v=sprintf('RGIL GLPIN GLO %g',s(16));
        elseif strcmp(n,'RHON'),v=sprintf('RHON %s HOUT %g',qg,s(5));
        elseif strcmp(n,'DHFAST'),v=['DHFAST ' qg ' HF DFAST'];
        elseif strcmp(n,'RHFAST'),v=sprintf('RHFAST HF HOUT %g',s(6));
        elseif strcmp(n,'RDRV'),v=sprintf('RDRV HOUT GHLEAD %g',s(19));
        elseif strcmp(n,'CADDH'),v=sprintf('CADDH %s %s 1f',qg,qs);
        elseif strcmp(n,'VNEG'),v=sprintf('VNEG NEG %s %g',qs,-s(4));
        elseif strcmp(n,'LGH'),v=sprintf('LGH GHLEAD NEG %gn',s(9));
        elseif strcmp(n,'BOUT'),v=sprintf('BOUT %s OUT I={limit(max(0,(V(CMD,RET)-V(OUT,%s))/%g)+min(0,(V(CMD,RET)-V(OUT,%s))/%g),-10,10)}',as,as,s(18),as,s(19));
        elseif strcmp(n,'RWEAK'),v=sprintf('RWEAK OUT %s 10meg',as);
        elseif strcmp(n,'LGATE'),v=sprintf('LGATE OUT GF %gn',s(9));
        elseif strcmp(n,'RGATE'),v=sprintf('RGATE GF %s %g',ag,s(5));
        elseif strcmp(n,'DSINK'),v=['DSINK ' ag ' DFAST DFAST'];
        elseif strcmp(n,'RFAST'),v=sprintf('RFAST DFAST GF %g',s(6));
        elseif strcmp(n,'CADDL'),v=sprintf('CADDL %s %s 1f',ag,as);
        elseif strcmp(n,'VNL'),v=sprintf('VNL NLOW %s %g',as,-s(4));
        elseif strcmp(n,'LNC'),v=sprintf('LNC NCL %s %gn',ag,s(11));
        elseif strcmp(n,'LHC'),v=sprintf('LHC HCL %s %gn',qg,s(11));
        elseif strcmp(n,'RLOCAL'),if s(12)>0,v=sprintf('RLOCAL %s CCLAMP %g',qg,s(12));else,v='';end
        elseif strcmp(n,'LLOCAL'),if s(12)>0,v=sprintf('LLOCAL CCLAMP NEG %gn',s(13));else,v='';end
        elseif strcmp(n,'EGS'),if high,v='EGS VGSLO RET GHI SHI 1';end
        elseif strcmp(n,'EH'),if high,v='EH VGSHI RET GLO SL 1';end
        elseif strcmp(n,'EDS'),if high,v='EDS VDSLO RET DH SW 1';end
        elseif strcmp(n,'BPOWER'),if high,v=sprintf('BPOWER POWER RET V={V(DH,SW)*V(DH,DHINT)/%.8g}',s(15)/1000);else,v=sprintf('BPOWER POWER RET V={V(SW,SEXT)*V(SW,DL)/%.8g}',s(15)/1000);end
        elseif strcmp(n,'.model'),v=strrep(v,'vto=1.65',sprintf('vto=%g',s(14)));v=strrep(v,'cjo=120p',sprintf('cjo=%gp',s(20)));
        end
        lines{end+1}=v;
    end
    l=strjoin(lines,sprintf('\n'));k=strrep(cu,'dc = 54 V',sprintf('dc = %g V',s(2)));
    k=strrep(k,'from = -1.5 V, to = 12 V',sprintf('from = %g V, to = %g V',-s(4),s(3)));
    k=strrep(k,'step = 2 ns',sprintf('step = %g ns',s(21)));target=1.65+.05*s(1)*(~high);
    k=strrep(k,'min = 2.196600 V, max = 2.246600 V',sprintf('min = %.6f V, max = %.6f V',target-.025,target+.025));
    % DPT in an upper on-state has zero current in the low side shunt; average negative during freewheel.
    if ~exist(folder,'dir'),mkdir(folder);end
    x=fopen([folder '/cell.circuit'],'w');fprintf(x,'%s',k);fclose(x);x=fopen([folder '/cell.lib'],'w');fprintf(x,'%s',l);fclose(x);
end
