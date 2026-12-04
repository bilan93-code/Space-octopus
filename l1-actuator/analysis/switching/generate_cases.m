% Run from analysis/switching. Each row generates an independent native circuit.
% Columns: bus V, load A, source A, sink A, commutation nH, common-source nH,
% gate nH, off-device gate path ohm, Cgd nF, maximum transient step ns.
names = {'nominal','fine_step','bus42','peak_current','fast_driver','slow_driver', ...
    'long_loop','small_cgd','strong_off','compact_kelvin','local_clamp','fast_local','peak_local','slow_local','slow_gate_rework','slow_cap4n7','local_cap4n7','local_cap10','fast_cap10','peak_fine','peak_finer','local_cap10_peak','mixed_native','mixed_compact4n7','mixed_layout10','mixed_layout22','mixed_c4n7_peak','mixed_layout10_nomrg'};
cases = [54 15.242 .15 .30 24 3 30 7.3 .90 2;
         54 15.242 .15 .30 24 3 30 7.3 .90 1;
         42 15.242 .15 .30 24 3 30 7.3 .90 2;
         54 20     .15 .30 24 3 30 7.3 .90 2;
         54 15.242 .30 .60 24 3 30 7.3 .90 2;
         54 15.242 .05 .10 24 3 30 7.3 .90 2;
         54 15.242 .15 .30 65 8 65 7.3 .90 2;
         54 15.242 .15 .30 24 3 30 7.3 .29 2;
         54 15.242 .15 .30 24 3 30 2.8 .90 2;
         54 15.242 .15 .30 10 1 5 7.3 .90 2;
         54 15.242 .15 .30 10 1 5 2.8 .90 2;
         54 15.242 .30 .60 10 1 5 2.8 .90 2;
         54 20     .15 .30 10 1 5 2.8 .90 2;
         54 15.242 .05 .10 10 1 5 2.8 .90 2;
         54 15.242 .05 .10 24 3 30 2.8 .90 2;
         54 15.242 .05 .10 24 3 30 2.8 .90 2;
         54 15.242 .05 .10 10 1 5 2.8 .90 2;
         54 15.242 .05 .10 10 1 5 2.8 .90 2;
         54 15.242 .30 .60 10 1 5 2.8 .90 2;
         54 20 .15 .30 24 3 30 7.3 .90 1;
         54 20 .15 .30 24 3 30 7.3 .90 .5;
         54 20 .05 .10 10 1 5 2.8 .90 2;
         54 15.242 .05 .30 24 3 30 7.3 .90 2;
         54 15.242 .05 .30 10 1 5 2.8 .90 2;
         54 15.242 .05 .30 24 3 30 2.8 .90 2;
         54 15.242 .05 .30 24 3 30 2.8 .90 2;
         54 20 .05 .30 10 1 5 2.8 .90 2;
         54 15.242 .05 .30 24 3 30 7.3 .90 2];
added_nF = [zeros(1,15) 4.7 4.7 10 10 0 0 10 0 4.7 10 22 4.7 10];
template = fileread('cell.circuit');
library = fileread('cell.lib');
if ~isfolder('generated')
    mkdir('generated');
end
for n = 1:numel(names)
    p = cases(n,:);
    dir = ['generated/' names{n}];
    if ~isfolder(dir)
        mkdir(dir);
    end
    deck = strrep(template,'dc = 54 V',sprintf('dc = %g V',p(1)));
    deck = strrep(deck,'step = 2 ns',sprintf('step = %g ns',p(10)));
    % Select a settled 10 ns sample before turnoff. Allow 0.50 A error.
    center = 1.65 + p(2)*0.05;
    deck = strrep(deck,'2.3871 V, max = 2.4371 V',sprintf('%g V, max = %g V',center-.025,center+.025));
    lib = strrep(library, 'DC 15.242',sprintf('DC %g',p(2)));
    lib = strrep(lib, '-0.3,0.15',sprintf('-%g,%g',p(4),p(3)));
    lib = strrep(lib, ' 24n',sprintf(' %.8gn',p(5)));
    lib = strrep(lib, ' 3n',sprintf(' %.8gn',p(6)));
    lib = strrep(lib, ' 30n',sprintf(' %.8gn',p(7)));
    lib = strrep(lib, ' 5.2',sprintf(' %.8g',p(8)-2.1));
    if added_nF(n)>0
        lib = strrep(lib, ' 1f',sprintf(' %.8gn',added_nF(n)));
    end
    lib = strrep(lib, ' 0.9n',sprintf(' %.8gn',p(9)));
    if n==1
        % Native solver interpolates the six named waveforms on a 10 ns grid.
        probe_names = {'CMD','VDSLO','VGSLO','VGSHI','VSH','CSA'};
        sampled = '';
        for tns=0:10:9800
            for pin=1:numel(probe_names)
                name=probe_names{pin};
                sampled=[sampled sprintf('        measure wave_%s_%04d = { of = edge, value = net.%s, at = %d ns }\n',name,tns,name,tns)];
            end
        end
        deck = strrep(deck,'        probe = ',[sampled '        probe = ']);
    end
    fid = fopen([dir '/cell.lib'],'w'); fprintf(fid,'%s',lib); fclose(fid);
    fid = fopen([dir '/cell.circuit'],'w'); fprintf(fid,'%s',deck); fclose(fid);
end
fprintf('Generated %d switching-cell input pairs.\n',numel(names));
f=fopen('case-inputs.csv','w');
fprintf(f,'case,Vbus_V,phase_A,source_A,sink_A,commutation_nH,common_source_nH,gate_nH,off_gate_ohm,Cgd_nF,step_ns,added_gate_nF\n');
for n=1:numel(names)
    fprintf(f,'%s,%.6g,%.6g,%.6g,%.6g,%.6g,%.6g,%.6g,%.6g,%.6g,%.6g,%.6g\n',names{n},cases(n,:),added_nF(n));
end
fclose(f);
