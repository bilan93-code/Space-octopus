% Hard-commutation energy vs phase current at fixed bus; mirrored opposite switch
% for the other current sign; cases at nearly zero include displacement losses.
base={'static54','slow','mild08','coupon15'}; current=[.01 2.858 5.716 8.574 11.432 15.589 16.971];mkdir('bridge');
f=fopen('bridge-inputs.csv','w');fprintf(f,'case,driver,phase_A\n');
for j=1:numel(base)
    b=base{j};folder=['cases/' b]; if strcmp(b,'coupon15'),folder='bias/rated_15';end
    source=fileread([folder '/cell.lib']);dk=fileread([folder '/cell.circuit']);
    for k=1:numel(current)
      id=sprintf('%s_%02d',b,k);p=['bridge/' id];mkdir(p);
      t=strrep(source,'DC 11.432',sprintf('DC %.6g',current(k)));
      cs=1.65+.05*current(k);d=strrep(dk,'2.1966 V, max = 2.2466 V',sprintf('%g V, max = %g V',cs-.025,cs+.025));
      if ~strcmp(b,'coupon15'),d=strrep(d,'        measure on_gate =',[sprintf('        measure four_us_VGS = { of = edge, value = net.VGSLO, at = 4.208 us }\n        measure two_us_VGS = { of = edge, value = net.VGSLO, at = 2.208 us }\n') '        measure on_gate =']);end
      o=fopen([p '/cell.lib'],'w');fprintf(o,'%s',t);fclose(o);o=fopen([p '/cell.circuit'],'w');fprintf(o,'%s',d);fclose(o);fprintf(f,'%s,%s,%.6g\n',id,b,current(k));
    end
end
fclose(f);
