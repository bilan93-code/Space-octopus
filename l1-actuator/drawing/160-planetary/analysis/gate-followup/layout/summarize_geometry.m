f=fopen('geometry-results.csv','w'); fprintf(f,'case,off_max_V,off_min_V,peakVds_V,raw_peak_A,all_screens_pass\n');
for k=1:12
  id=sprintf('g%02d',k);t=fileread(['geometry-cases/' id '/result.json']);
  names={'offgate_max','offgate_min','drain_peak','rawpeak'};v=zeros(1,4);
  for i=1:numel(names)
    tok=regexp(t,['"name": "' names{i} '",\s+"value": ([-0-9.e+]+)'],'tokens','once');assert(~isempty(tok));v(i)=str2double(tok{1});
  end
  v(4)=v(4)*100;fprintf(f,'%s,%.5f,%.5f,%.5f,%.5f,%d\n',id,v,contains(t,'"passed": true'));
end
fclose(f);
