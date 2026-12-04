function write_batch(dir,s)
% Reuse exactly four source templates across the current/polarity sweeps.
% Each placeholder is unique and chosen well outside the physical input range.
    persistent libs decks
    if isempty(libs),libs=cell(4,1);decks=cell(4,1);end
    ix=1+s(17)+2*(s(12)==0);
    seed=[11.233041 53.7132 12.3491 1.61427 71.2234 7.88522 23.4195 4.88241 12.7751 1.29834 4.52338 .73752 7.89214 1.43418 4.61233 2.56491 s(17) 4.73214 .43291 227.459 1.72642];
    if s(12)==0,seed(12)=0;end
    if isempty(libs{ix})
        tmp=getenv('LOCAL_TILE_STAGING');if isempty(tmp),tmp='/tmp/l1-tile-staging';end
        if ~exist(tmp,'dir'),mkdir(tmp);end
        per=[tmp '/seed' num2str(ix)];write_cell(per,seed);libs{ix}=fileread([per '/cell.lib']);decks{ix}=fileread([per '/cell.circuit']);
    end
    a=libs{ix};b=decks{ix};
    for i=[1:11 13:16 18:21]
        if i==1,fr=sprintf('%.12g',seed(i));tt=sprintf('%.12g',s(i));else,fr=sprintf('%g',seed(i));tt=sprintf('%g',s(i));end
        a=strrep(a,fr,tt);b=strrep(b,fr,tt);
    end
    if s(12)>0,a=strrep(a,sprintf('%g',seed(12)),sprintf('%g',s(12)));end
    a=strrep(a,sprintf('%.8g',seed(15)/1000),sprintf('%.8g',s(15)/1000));
    if s(17)==0,old=1.65+.05*seed(1);actual=1.65+.05*s(1);b=strrep(b,sprintf('%.6f',old-.025),sprintf('%.6f',actual-.025));b=strrep(b,sprintf('%.6f',old+.025),sprintf('%.6f',actual+.025));end
    if ~exist(dir,'dir'),mkdir(dir);end
    f=fopen([dir '/cell.lib'],'w');fprintf(f,'%s',a);fclose(f);f=fopen([dir '/cell.circuit'],'w');fprintf(f,'%s',b);fclose(f);
end
