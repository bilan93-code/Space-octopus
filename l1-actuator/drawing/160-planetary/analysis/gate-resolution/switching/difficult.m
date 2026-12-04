if ~exist('difficult','dir'),mkdir('difficult');end
f=fopen('difficult-inputs.csv','w');fprintf(f,'id,base_case,gate_source_nF,external_freewheel,external_diode_L_nH,diode_is_A,diode_n,diode_rs_ohm,Cjo_F\n');n=0;
% Strong source-coupled disturbances. Cap tolerances use low side for gate margin.
for cap=[4.465 9.5 20.9]
for alt=[0 1 2]
for base={'y004','y006','y016','y017'}
 nm=base{1};q=['sensitivity/' nm];n=n+1;id=sprintf('b%03d',n);p=['difficult/' id];if ~exist(p,'dir'),mkdir(p);end
 lib=fileread([q '/cell.lib']);str=sprintf(' %gn',cap);lib=strrep(lib,' 1f',str);
 % External power Schottky referred to PACKAGE power terminals and a separate
 % commutation route. It carries load current, distinct from the gate discharge diode.
 if alt==1,ld=3;Is=4e-6;nn=1.27;rs=.008;cc=1.5e-9;elseif alt==2,ld=8;Is=1e-6;nn=1.38;rs=.012;cc=3e-9;else,ld=0;Is=0;nn=0;rs=0;cc=0;end
 if alt>0
     branch=sprintf('LH_EXT SW HS_A %gn\nDH_EXT HS_A DH SCHFREE\nLL_EXT SEXT LS_A %gn\nDL_EXT LS_A SW SCHFREE\n.model SCHFREE D(is=%g n=%g rs=%g cjo=%g m=.5 vj=.7)\n',ld,ld,Is,nn,rs,cc);
     lib=strrep(lib,'.ends switchcell',[branch '.ends switchcell']);
 end
 z=fopen([p '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);z=fopen([p '/cell.circuit'],'w');fprintf(z,'%s',fileread([q '/cell.circuit']));fclose(z);fprintf(f,'%s,%s,%g,%d,%g,%g,%g,%g,%g\n',id,nm,cap,alt,ld,Is,nn,rs,cc);
end
end
end
fclose(f);
