% Coupon variant at Ron=180, Roff=10, plus Kelvin-negative-rail Schottkys.
% Explicitly screen alternate diode capacitances and longer mounting loops.
names={'rated','rated42','long','longweak','long20','large_cgd','diode_low','diode_high','fine','long_large_cgd','delta_temp'};
% bus, current, power/common/gate inductance nH, Cgd nF, CJO pF, Schottky branch inductance nH, model Tnom/C
v=[54 11.432 24 3 30 .9 120 2 25;42 11.432 24 3 30 .9 120 2 25;54 11.432 65 8 65 .9 120 2 25;54 15.589 65 8 65 .9 120 2 25;54 20 65 8 65 .9 120 2 25;54 11.432 24 3 30 1.50 120 2 25;54 11.432 24 3 30 .9 30 2 25;54 11.432 24 3 30 .9 350 10 25;54 11.432 24 3 30 .9 120 2 25;54 11.432 65 8 65 1.50 120 2 25;54 11.432 24 3 30 .9 120 2 25];
mkdir('coupon-corners');f=fopen('coupon-corner-inputs.csv','w');fprintf(f,'case,Vbus_V,phase_A,Lbus_nH,Lsource_nH,Lgate_nH,Cgd_nF,diodeCjo_pF,clamp_L_nH,diode_Is_A\n');
for j=1:length(names)
    q=v(j,:);id=names{j};path=['coupon-corners/' id];mkdir(path);
    lib=fileread('railclamp/g02/cell.lib');d=fileread('railclamp/g02/cell.circuit');
    lib=strrep(lib,' 24n',sprintf(' %gn',q(3)));lib=strrep(lib,' 3n',sprintf(' %gn',q(4)));lib=strrep(lib,' 30n',sprintf(' %gn',q(5)));lib=strrep(lib,' 0.9n',sprintf(' %gn',q(6)));lib=strrep(lib,' 2n',sprintf(' %gn',q(8)));
    is=1e-6;if strcmp(id,'delta_temp'),is=4e-6;end
    lib=strrep(lib,'is=1u n=1.1 rs=.3 cjo=5p',sprintf('is=%g n=1.1 rs=.09 cjo=%gp',is,q(7)));
    lib=strrep(lib,'DC 11.432',sprintf('DC %.6g',q(2)));cs=1.65+.05*q(2);d=strrep(d,'2.1966 V, max = 2.2466 V',sprintf('%g V, max = %g V',cs-.025,cs+.025));d=strrep(d,'dc = 54 V',sprintf('dc = %g V',q(1)));
    if strcmp(id,'fine'),d=strrep(d,'step = 2 ns','step = 1 ns');end
    o=fopen([path '/cell.circuit'],'w');fprintf(o,'%s',d);fclose(o);o=fopen([path '/cell.lib'],'w');fprintf(o,'%s',lib);fclose(o);
    fprintf(f,'%s,%g,%g,%g,%g,%g,%g,%g,%g,%g\n',id,q(1:8),is);
end
fclose(f);
