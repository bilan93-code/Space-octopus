function final_cell(dst,source,base_id,mode,cap_override,tt_override,cgs_override,els)
% Re-map nominal rail conditions to the candidate guarded point-of-load window.
% The four extrema come from a sign-specific fast/slow or negative-gate case.
 lib=fileread([source '/cell.lib']);deck=fileread([source '/cell.circuit']);
 j=mod(floor((base_id-1)/11),8)+1;
 if j==1,cap=33;pos=12.30;neg=1.455;oldp=12.3;oldn=1.46;elseif j==6 || j==7,cap=34.65;pos=12.15;neg=1.26;oldp=12.2;oldn=1.375;elseif j==5,cap=31.35;pos=12.45;neg=1.65;oldp=12.4;oldn=1.545;else,cap=31.35;pos=12.45;neg=1.26;oldp=12.4;oldn=1.375;end
 if cap_override>0,cap=cap_override;end
 if mode==1 && j~=1,lib=strrep(lib,'tt=8n','tt=16n');lib=strrep(lib,'11.07n','8.86n');end
 if tt_override>0,lib=regexprep(lib,'tt=[0-9.]+n',sprintf('tt=%gn',tt_override));end
 if cgs_override>0,lib=regexprep(lib,'(CGSH GHI SHI |CGSL GLO SL )[0-9.]+n',['$1' sprintf('%.4fn',cgs_override)]);end
 lib=strrep(lib,sprintf(' -%g',oldn),sprintf(' -%g',neg));deck=strrep(deck,sprintf('from = %g V, to = %g V',-oldn,oldp),sprintf('from = %g V, to = %g V',-neg,pos));
 lib=add_gate_caps(lib,cap,els,.07);
 lib=strrep(lib,'RBL GLO SL 47k',sprintf('RBL GLPIN SEXT 47k\nRBH GHPIN SW 47k'));
 if ~exist(dst,'dir'),mkdir(dst);end
 z=fopen([dst '/cell.lib'],'w');fprintf(z,'%s',lib);fclose(z);z=fopen([dst '/cell.circuit'],'w');fprintf(z,'%s',deck);fclose(z);
end
