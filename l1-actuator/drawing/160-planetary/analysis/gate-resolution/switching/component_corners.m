if ~exist('parts','dir'),mkdir('parts');end
f=fopen('component-inputs.csv','w');fprintf(f,'id,base_case,phase_A,cap_ESL_nH,cap_ESR_ohm,Cgs_nF,Cgd_nF,TT_ns\n');n=0;
for base={'w017','w019','w021','w023'}
 nm=base{1};q=['wide/' nm];lc=fileread([q '/cell.lib']);sp=fileread([q '/cell.circuit']);
 for les=[2 5 8]
  for rs=[.015 .15]
    for cg=[.29 1.5]
     n=n+1;id=sprintf('p%03d',n);p=['parts/' id];if ~exist(p,'dir'),mkdir(p);end
     lib=lc;lib=strrep(lib,'CHL 2n',sprintf('CHL %gn',les));lib=strrep(lib,'CLL 2n',sprintf('CLL %gn',les));lib=strrep(lib,' 0.07',sprintf(' %.6g',rs));lib=strrep(lib,'DHINT 1.5n',sprintf('DHINT %gn',cg));lib=strrep(lib,' DL 1.5n',sprintf(' DL %gn',cg));lib=strrep(lib,'RBL GLO SL 47k',sprintf('RBL GLPIN SEXT 47k\nRBH GHPIN SW 47k'));
     z=fopen([p '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);z=fopen([p '/cell.circuit'],'w');fprintf(z,'%s',sp);fclose(z);fprintf(f,'%s,%s,15,%g,%g,8.86,%g,16\n',id,nm,les,rs,cg);
    end
  end
 end
end
fclose(f);
