number=str2double(getenv('TILE_CHUNK'));if isnan(number),number=0;end
if ~exist('enhanced','dir'),mkdir('enhanced');end
for k=1:176
 if number>0 && mod(k-1,4)+1~=number,continue;end
 id=sprintf('z%03d',k);orig=sprintf('v%03d',k);
 final_cell(['enhanced/' id],['qualified/' orig],k,1,0,0,0,2);
end
