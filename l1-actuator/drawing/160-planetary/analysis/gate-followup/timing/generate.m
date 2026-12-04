% Run from this directory. Raw solver decks and waveforms go to TMPDIR.
% Each transient contains HS->LS and LS->HS at an imposed output-command gap.
root='/tmp/l1-round-complement'; if exist(root,'dir')~=7; mkdir(root); end
templates={'../../round-power/cases/static54/','../../round-power/bias/rated_15/','../../round-power/bias/long_large_cgd_15/','../../round-power/cases/static54/','../../round-power/bias/long_large_cgd_15/','../../round-power/cases/static54/'};
names={'drv','coupon','couponL','drvStrong','couponLfine','drvStrongfine'}; testnum=0;
summary=fopen([root '/list.txt'],'w');
for kind=1:6
 for sign=[1 -1]
  gaps=[200 400]; if kind==2||kind==3; gaps=[238 381 400]; end; if kind==4;gaps=[200 400 800];end; if kind==5;gaps=381;end;if kind==6;gaps=200;end
  for gap=gaps
   label=sprintf('%s_s%d_g%d',names{kind},sign+2,gap);
   dest=[root '/' label]; if exist(dest,'dir')~=7; mkdir(dest); end
   cir=fileread([templates{kind} 'cell.circuit']); lib=fileread([templates{kind} 'cell.lib']);
   ix=strfind(cir,'        source DRIVER ='); pre=cir(1:ix(1)-1);
   lo=0; if kind==2||kind==3||kind==5;lo=-1.5;end
   % Native top-level CMD2, VDSLO used in this variant for a second driver input.
   pre=strrep(pre,'{ name = VDSLO, pad = "3", type = passive','{ name = CMDH, pad = "3", type = passive');
   pre=strrep(pre,'[BUS,CMD,VDSLO,VGSLO','[BUS,CMD,CMDH,VGSLO');
   pre=strrep(pre,'port VDSLO : passive','port CMDH : passive');
   pre=strrep(pre,'net.VDSLO, port.VDSLO, U1.VDSLO','net.CMDH, port.CMDH, U1.CMDH');
   % Two commands return to original state. Both electrical gaps are gap ns,
   % measured midpoint to midpoint. Logical transition ramp 8 ns.
   stim=sprintf(['        source LOW = { p = net.CMD, pulse = { from = %.2f V, to = 12 V, delay = %d ns, rise = 8 ns, fall = 8 ns, width = %d ns, period = 100 us } }\n',...
   '        source HIGH = { p = net.CMDH, pulse = { from = %.2f V, to = 12 V, delay = 200 ns, rise = 8 ns, fall = 8 ns, width = 6792 ns, period = %d ns } }\n',...
   '        analysis edge = tran { stop = 21 us, step = 2 ns, max_step = 2 ns }\n',...
   '        probe = [net.CMD,net.CMDH,net.VGSLO,net.VGSHI,net.CSA,net.POWER,net.VSH]\n'],lo,7000+gap,8000-gap-8,lo,14800+gap);
   if kind>=5;stim=strrep(stim,'step = 2 ns','step = 1 ns');end
   lib=strrep(lib,'.subckt switchcell BUS CMD VDSLO','.subckt switchcell BUS CMD CMDH');
   lib=strrep(lib,'EDS VDSLO RET SW SEXT 1','* Both active devices have independent commands.');
   if kind==2||kind==3||kind==5;lib=strrep(lib,'RBL GLO SL 47k',sprintf('RBL GLO SL 47k\nRBH GHI SHI 47k'));end
   % Retain both local diode clamps on the bipolar coupon.
   if kind==1||kind==4||kind==6
    lib=strrep(lib,'RHOFF GHPIN GHLEAD 5.2','RHON GHPIN GHLEAD 4.7');
    lib=strrep(lib,'LGH GHLEAD SW 30n',sprintf('LGH GHLEAD HOUTSRC 30n\nBHDRV SW HOUTSRC I={limit((V(CMDH,RET)-V(HOUTSRC,SW))/1,-0.3,0.15)}\nRHW HOUTSRC SW 10meg'));
   else
    lib=strrep(lib,'LGH GHLEAD NEG ',sprintf('EHDRV HCOMMAND SW CMDH RET 1\nLGH GHLEAD HCOMMAND '));
   end
   % TI typical 2 A opposite-gate strong sink during a 2 us TDRIVE
   % interval. The actual VGS handshake is still outside this cell.
   if kind==4||kind==6
    lib=strrep(lib,'ES VSH RET SEXT RET 1','* VSH supplies the test-only strong-sink timing.');
    lib=strrep(lib,'V(HOUTSRC,SW))/1,-0.3,0.15','V(HOUTSRC,SW))/1,-0.3-1.7*limit(V(VSH,RET),0,1)*limit(V(CMD,RET)/10,0,1),0.15');
    lib=strrep(lib,'V(OUT,SEXT))/1,-0.3,0.15','V(OUT,SEXT))/1,-0.3-1.7*limit(V(VSH,RET),0,1)*limit(V(CMDH,RET)/10,0,1),0.15');
    stim=[sprintf('        source STRONG = { p = net.VSH, pulse = { from = 0 V, to = 1 V, delay = %d ns, rise = 8 ns, fall = 8 ns, width = 1992 ns, period = 8 us } }\n',7000+gap) stim];
   end
   lib=strrep(lib,'ILOAD BUS SW DC 11.432',sprintf('ILOAD BUS SW DC %.3f',sign*11.432));
   assert(contains(lib,'HC')||contains(lib,'BHDRV')); assert(contains(lib,sprintf('ILOAD BUS SW DC %.3f',sign*11.432)));
   iH='max(V(GHI,SHI)-1.65,0)'; iHD='max(V(GHI,DHINT)-1.65,0)';
   iL='max(V(GLO,SL)-1.65,0)'; iLD='max(V(GLO,DL)-1.65,0)';
   % Intrinsic Level-1 channel current, both polarities. Gamma=lambda=0.
   % Positive upper and lower current simultaneously = bus-to-return channels.
   monitors=sprintf(['BICH CH RET V={232.5*(%s+%s)*(%s-%s)}\nBICL CL RET V={232.5*(%s+%s)*(%s-%s)}\n',...
   'BIOVER CSA RET V={max(0,min(V(CH,RET),V(CL,RET)))}\n',...
   'BTER POWER RET V={max(0,min(V(DH,DHINT)/0.00365,V(SW,DL)/0.00365))}\n'],iH,iHD,iH,iHD,iL,iLD,iL,iLD);
   ix=strfind(lib,'BPOWER POWER');jx=strfind(lib,'.model DMOS');
   lib=[lib(1:ix(1)-1) monitors lib(jx(1):end)];
   % Both body diode/recovery models preserved. Native max sees every solver sample.
   ms='';
   for ee=1:2
    from=7000+(ee-1)*8000; to=from+4400;
    for pp={'CSA','POWER'}
     pin=pp{1};ms=[ms sprintf('        measure peak%d_%s = { of = edge, max = net.%s, from = %d ns, to = %d ns }\n',ee,pin,pin,from,to)];
     ms=[ms sprintf('        measure avg%d_%s = { of = edge, average = net.%s, from = %d ns, to = %d ns }\n',ee,pin,pin,from,to)];
    end
    for j=0:220
     t=from+20*j;ms=[ms sprintf('        measure h%d_%03d = { of = edge, value = net.VGSHI, at = %d ns }\n        measure l%d_%03d = { of = edge, value = net.VGSLO, at = %d ns }\n',ee,j,t,ee,j,t)];
    end
   end
   f=fopen([dest '/cell.lib'],'w');fwrite(f,lib);fclose(f);f=fopen([dest '/cell.circuit'],'w');fwrite(f,[pre stim ms sprintf('    }\n}\n')]);fclose(f);
   fprintf(summary,'%s\n',label);testnum=testnum+1;
  end
 end
end
fclose(summary);assert(testnum==26);fprintf('Generated %d complementary switching transients.\n',testnum);
