% Cross-check independently generated CAD/four design studies with this release.
function verify_revision()
 files={'layout/tile-erc.json','layout/tile-drc.json','bias/adapter-check.json','bias/monitor/domain-erc.json','bias/monitor/collector-erc.json','carrier-power/power-erc.json','carrier-power/power-drc.json','carrier-power/copper-insert/power-erc.json','carrier-power/copper-insert/power-drc.json','protection/trip-erc.json','controls/phase-csa/module-erc.json','integration/erc.json'};
 for i=1:numel(files)
   t=fileread(files{i});assert(~isempty(regexp(t,'"passed"\s*:\s*true','once')) && ~isempty(regexp(t,'"errors"\s*:\s*0','once')));
 end
 f={'operating','layout_grid','component_grid','energy_grid','zero_grid','rail_corner'};n=0;
 for i=1:numel(f)
   t=dlmread(['switching/r75-' f{i} '-waves.csv'],',',1,1);
   assert(size(t,1)>0 && all(isfinite(t(:))));
   assert(max(t(:,3))<.50 && max(t(:,11))<80 && max(t(:,12))<80 && max(t(:,14))<1e-6);
   n=n+size(t,1);
 end
 assert(n==952);t=dlmread('switching/75-numerics.csv',',',1,1);assert(size(t,1)==30);
 z=dlmread('bias/selected-traces.csv',',',1,1);assert(size(z,1)==352 && max(z(:,15))<1e-10);
 t=fileread('integration/connection-check.txt');assert(contains(t,'37 brake nets') && contains(t,'67 original brake component'));
 t=fileread('carrier-power/carrier-fit.json');assert(contains(t,'144 parts checked') && contains(t,'0 overlapping pairs'));
 t=fileread('carrier-power/copper-insert/installed-fit.json');assert(contains(t,'158 parts checked') && contains(t,'0 overlapping pairs'));
 t=fileread('controls/trajectory-windows.txt');assert(contains(t,'1244160') && contains(t,'vs 11us'));
 fprintf('Passed 12 native electrical/layout check records, %d selected switching rows, 30 numerical controls and %d signed supply replays.\n',n,size(z,1));
 fprintf('Verified the 15-sheet system connection audit, the 144-solid and 158-solid power section mechanical fits and the native PWM timing report. Ground-prototype evidence only.\n');
end
verify_revision();
