% Generate manufacturing BOM and audit the physical pin assignments from the native schematic.
s=fileread('pulse_coupon.circuit');
parts=regexp(s,'(?m)^    part "([^"]+)" = \{([\s\S]*?)^    \}','tokens');
refs=regexp(s,'component (\w+) = \{ part = "([^"]+)" \}','tokens');
connections=regexp(s,'connect = \[net\.(\w+), ([^\]]+)\]','tokens');
assert(numel(parts)==22&&numel(refs)==44&&numel(connections)==21);
bo=fopen('procurement-bom.tsv','w');fprintf(bo,'Quantity\tReferences\tManufacturer\tOrderable part number\tNative footprint\tDescription\n');
po=fopen('pins.tsv','w');fprintf(po,'Ref\tPad\tPin\tNet\n');
np=0;nc=0;qty=0;
for j=1:numel(parts)
    t=parts{j};mpn=char(t{1});b=char(t{2});maker=getval(b,'manufacturer = "([^"]+)"');descr=getval(b,'description = "([^"]+)"');pkg=getval(b,'package = "?([^,"\s]+)');
    pins=regexp(b,'name = (\w+), pad = "(\d+)", type = (\w+)','tokens');list={};
    for k=1:numel(refs)
        tt=refs{k};r=char(tt{1});
        if strcmp(tt{2},mpn)
            list{end+1}=r;
            for i=1:numel(pins)
                pin=pins{i};ep=[r '.' char(pin{1})];matches=0;net='';
                for w=1:numel(connections)
                    link=connections{w};allnodes=[', ' char(link{2}) ', '];
                    if ~isempty(strfind(allnodes,[', ' ep ', '])),net=char(link{1});matches=matches+1;end
                end
                if strcmp(char(pin{3}),'no_connect'),assert(matches==0);net='NC';nc=nc+1;else,assert(matches==1);end
                fprintf(po,'%s\t%s\t%s\t%s\n',r,char(pin{2}),char(pin{1}),net);np=np+1;
            end
        end
    end
    assert(numel(list)>0);qty=qty+numel(list);fprintf(bo,'%d\t%s\t%s\t%s\t%s\t%s\n',numel(list),strjoin(list,', '),maker,mpn,pkg,descr);
end
fclose(bo);fclose(po);assert(qty==44&&nc==3);
fprintf('%d unique fitted manufacturer parts, %d references, %d physical lands across %d named nets; %d intentional NC pins. Every other pin appears exactly once.\n',numel(parts),qty,np,numel(connections),nc);
function value=getval(text,pattern)
    m=regexp(text,pattern,'tokens','once');assert(~isempty(m));value=char(m{1});
end
