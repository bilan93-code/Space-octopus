% Smeared-mass independent field-solver comparison on the current board outline.
src=fileread('../../electronics/round_laminate.part');
assert(contains(src,'distance = 1.800000 mm') && contains(src,'radius = 69.00000 mm'));
faces=''; geo=''; clamps='';
for k=1:6
    faces=[faces sprintf('    region seat_%d : face = { select = [feature.body.face.side(plan.mount_%d)], expect = exactly_one }\n',k,k)];
    geo=[geo sprintf('    region m%d : face { select name "seat_%d"; expect exactly_one }\n',k,k)];
    clamps=[clamps sprintf('    constraint seat%d { structural.fixed { target = geometry.disk.region.m%d } }\n',k,k)];
end
faces=[faces sprintf('    region upper : face = { select = [feature.body.face.end], expect = exactly_one }\n')];
src=strrep(src,'    output round_laminate', [faces '    output round_laminate']);
src=strrep(src,'part round_laminate','part disk');
save_text('disk.part',src);
mass=.16986; area=pi*(.069^2-6*.0016^2-6*.0027^2); rho=mass/(area*.0018);
p=mass*20*9.80665/area;
fprintf('Nominal populated mass %.5f kg, disk area %.8f m^2, uniform density %.2f kg/m^3; 20 g pressure %.3f Pa, area integral %.5f N.\n',mass,area,rho,p,p*area);
front=[sprintf('geometry disk {\n    file = "./disk.part"\n    region laminate : solid { select name "disk"; expect exactly_one }\n    region upper : face { select name "upper"; expect exactly_one }\n') geo sprintf('}\nmesh disk on geometry.disk { tetrahedra { order = quadratic; target_size = 0.9 mm; maximum_deviation = 0.04 mm } }\nmaterial populated { mass_density = %.5f kg/m^3\n    elastic { youngs_modulus = 20 GPa; poisson_ratio = 0.15 } }\nmodel coupon {\n    assign material.populated to geometry.disk.region.laminate\n',rho) clamps];
base=sprintf('}\nstudy board_review {\n    geometry = geometry.disk\n    model = model.coupon\n    mesh = mesh.disk\n');
save_text('static.fea',[front sprintf('    load twenty_g { pressure on geometry.disk.region.upper = %.6f Pa }\n',p) base sprintf('    analysis deflect { structural static {} }\n    output displacement = analysis.deflect.field.node.displacement\n    output vm = analysis.deflect.field.element.von_mises_stress\n}\n')]);
% GEVS transverse comparison, 20--80 Hz +6 dB/octave, 80--800 plateau,
% 800--2000 -6 dB/octave. Densely sample slopes for linear interpolation.
freq=[logspace(log10(20),log10(80),17),logspace(log10(800),log10(2000),17)];
psd=.16*min(1,min((freq/80).^2,(800./freq).^2))*9.80665^2;
freqs=cell(1,numel(freq));vals=cell(1,numel(freq));
for i=1:numel(freq);freqs{i}=sprintf('%.7f',freq(i));vals{i}=sprintf('[[%.8f]]',psd(i));end
exc=sprintf('    random_excitation launch {\n        frequencies = [%s] Hz\n        channels = [{ id = "z", quantity = base_acceleration, direction = [0, 0, 1] }]\n        spectral_density_real = [%s] m^2/s^3\n        convention = one_sided_per_hertz\n        interpolation = linear_frequency\n        extrapolation = reject\n        equivalent_degrees_of_freedom = 32\n    }\n',char(strjoin(freqs,', ')),char(strjoin(vals,', ')));
mode=sprintf('    analysis modes { structural modal { modes = 40 } retain basis }\n');
random=sprintf('    analysis vibration after analysis.modes { structural random_response { basis = analysis.modes.state.basis\n        excitation = model.random_excitation.launch\n        modal_damping_ratio = 0.03\n        minimum_cumulative_mass_ratio = 0.9 } }\n    output displacement = analysis.vibration.field.node.displacement\n}\n');
save_text('vibration.fea',[front exc base mode random]);
function save_text(name,value)
    fp=fopen(name,'w');assert(fp>=0);fprintf(fp,'%s',value);fclose(fp);
end
