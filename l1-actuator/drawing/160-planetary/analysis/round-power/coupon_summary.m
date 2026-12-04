f=fopen('coupon-results.csv','w');fprintf(f,'family,case,VDSpeak_V,activeVGSmax_V,offVGSmax_V,offVGSmin_V,rawpeak_A,CSApeak_V,VGS_2us,VGS_4us,terminal_uJ,terminal_W_at20k,failed_screens\n');
sets={'coupon','railclamp','coupon-corners','bias'};n=0;
for j=1:length(sets)
  path=sets{j};files=dir(path);
  for k=1:length(files)
    name=files(k).name;
    if name(1)~='.' && files(k).isdir
      res=jsondecode(fileread([path '/' name '/result.json']));ms=res.measurements;keys={'drain_peak','lowgate_max','offgate_max','offgate_min','rawpeak','csa_peak','two_us_VGS','four_us_VGS','avg_terminal_power'};v=NaN(1,length(keys));
      for m=1:numel(ms)
          if iscell(ms),a=ms{m};else,a=ms(m);end
          ix=find(strcmp(keys,a.name),1);if ~isempty(ix),v(ix)=a.value;end
      end
      assert(all(isfinite(v)));v(5)=v(5)/.01;uJ=9.8*v(9);fprintf(f,'%s,%s,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%d\n',path,name,v(1:8),uJ,.02*uJ,res.errors);n=n+1;
      if strcmp(path,'bias') && strcmp(name,'long_large_cgd_15'),assert(v(3)<.3 && v(4)>-3 && res.errors==0);end
    end
  end
end
fclose(f);assert(n==53);fprintf('%d component-voltage-output coupon simulations retained, including all failed windows.\n',n);
