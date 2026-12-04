% Signed linear voltage and current ramps give a product with analytical integral.
% Exercise fractional-sample windows, mixed current signs and guard-band rejection.
n=301;t=(0:n-1)'*1e-9; x=t*1e9;
a=[t, 11+0*x, .20+0*x, 20+.02*x, 51-.01*x, 3+.01*x, -.4+.001*x, 10+0*x];
name=[tempname '.csv'];f=fopen(name,'w');assert(f>=0);
fprintf(f,'t_s,gate_active_V,gate_quiet_V,vds_active_V,vds_quiet_V,id_active_A,id_quiet_A,phase_A\n');
for k=1:n;fprintf(f,'%.15g,%.15g,%.15g,%.15g,%.15g,%.15g,%.15g,%.15g\n',a(k,:));end
fclose(f);
win=[20.5 94.2;181.3 260.5]*1e-9;
c=struct('gate_V',0,'drain_V',0,'current_A',0,'skew_s',0,'slew_A_s',1.001e7,'boundary_s',0,'max_dt_s',1.01e-9);
r=review_capture(name,win,c); truth=zeros(2,2);
for j=1:2
    z=win(j,:)*1e9;
    u1=60*z+.26*z.^2/2+.0002*z.^3/3;
    u2=-20.4*z+.055*z.^2/2-.00001*z.^3/3;
    truth(j,:)=[diff(u1) diff(u2)]*1e-9;
end
assert(max(abs(r.edge_J(:)-truth(:)))<1e-17 && r.within_pin_screens && all(r.sum_upper_J==r.sum_J));
c.gate_V=.31;c.drain_V=.50;c.current_A=.12;c.skew_s=.5e-9;c.boundary_s=1e-9;
r=review_capture(name,win,c);assert(~r.within_pin_screens && all(r.sum_upper_J>r.sum_J) && r.sum_J(2)<0);
delete(name);fprintf('Analytic signed energy, clipping at fractional samples, both polarities of measured energy, skew/error budgets and guard-band rejection verified. Synthetic input only.\n');
