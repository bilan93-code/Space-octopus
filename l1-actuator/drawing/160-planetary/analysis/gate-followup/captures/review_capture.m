function result=review_capture(path,windows,cal)
% Process one simultaneous pre-deskewed single-active-device commutation record.
% The quiet transistor is commanded OFF during BOTH supplied energy windows.
f=fopen(path,'r'); assert(f>=0); header=strtrim(fgetl(f)); fclose(f);
expected='t_s,gate_active_V,gate_quiet_V,vds_active_V,vds_quiet_V,id_active_A,id_quiet_A,phase_A';
assert(strcmp(header,expected),'Unexpected headers or units. Export the documented SI columns.');
a=dlmread(path,',',1,0); assert(size(a,2)==8 && size(a,1)>=20 && all(isfinite(a(:))));
t=a(:,1); dt=diff(t); assert(all(dt>0) && max(dt)<=cal.max_dt_s*(1+1e-8),'Invalid time ordering or excessive sample spacing.');
assert(isequal(size(windows),[2 2]) && all(isfinite(windows(:))) && all(windows(:,2)>windows(:,1)) && windows(2,1)>windows(1,2));
assert(windows(1,1)>t(1)+cal.skew_s+cal.boundary_s && windows(2,2)<t(end)-cal.skew_s-cal.boundary_s);
u=[cal.gate_V,cal.drain_V,cal.current_A,cal.skew_s,cal.slew_A_s,cal.boundary_s,cal.max_dt_s];
assert(all(isfinite(u)) && all(u>=0) && cal.max_dt_s>0);
% Signed drain current is positive INTO each drain. No polarity correction or
% absolute value is applied to measured power. Both probes must share a clock.
assert(max(max(abs(diff(a(:,6:7)))./repmat(dt,1,2)))<=cal.slew_A_s*(1+1e-6),'Declared current-slew bound is below a measured slope.');
E=zeros(2,2); U=E; gmin=Inf; gmax=-Inf; qmax=-Inf; vdmax=-Inf;
for w=1:2
    inside=t>windows(w,1) & t<windows(w,2); assert(sum(inside)>=8);
    tt=[windows(w,1);t(inside);windows(w,2)];
    s=zeros(numel(tt),7);
    for k=1:7; s(:,k)=interp1(t,a(:,k+1),tt,'linear'); end
    gmin=min([gmin; s(:,1); s(:,2)]); gmax=max([gmax; s(:,1); s(:,2)]);
    qmax=max(qmax,max(s(:,2))); vdmax=max([vdmax;s(:,3);s(:,4)]);
    % Expand current uncertainty for residual current/voltage channel skew.
    ui=cal.current_A+cal.skew_s*cal.slew_A_s;
    for device=1:2
        v=s(:,2+device); i=s(:,4+device); p=v.*i;
        E(w,device)=sum(diff(tt).*((p(1:end-1)+p(2:end))/2-diff(v).*diff(i)/6));
        % Conservative power error along a linearly interpolated interval.
        vmax=max(abs(v(1:end-1)),abs(v(2:end))); imax=max(abs(i(1:end-1)),abs(i(2:end)));
        U(w,device)=sum(diff(tt).*(cal.drain_V*imax+ui*vmax+cal.drain_V*ui));
        if cal.boundary_s>0
            extra=t>=windows(w,1)-cal.boundary_s-cal.max_dt_s & t<=windows(w,2)+cal.boundary_s+cal.max_dt_s;
            vp=max(abs(a(extra,3+device)))+cal.drain_V; ip=max(abs(a(extra,5+device)))+ui;
            U(w,device)=U(w,device)+2*cal.boundary_s*vp*ip;
        end
    end
end
result.edge_J=E; result.edge_uncertainty_J=U; result.sum_J=sum(E,1); result.sum_upper_J=sum(E+U,1);
result.offgate_upper_V=qmax+cal.gate_V; result.gate_lower_V=gmin-cal.gate_V; result.gate_upper_V=gmax+cal.gate_V;
result.drain_upper_V=vdmax+cal.drain_V;
result.within_pin_screens=(result.offgate_upper_V<=.5 && result.gate_lower_V>=-3 && result.gate_upper_V<=14 && result.drain_upper_V<=80);
result.phase_A=[min(a(:,8)) max(a(:,8))]; result.max_dt_s=max(dt);
fprintf('Two specified edge windows, signed Eon/Eoff in uJ; rows on/off, columns active/quiet.\n');disp(E*1e6);
fprintf('Upper uncertainty in uJ for each entry.\n');disp(U*1e6);
fprintf('Active/quiet signed terminal sums %.4f, %.4f uJ; upper bounds %.4f, %.4f uJ.\n',1e6*result.sum_J,1e6*result.sum_upper_J);
fprintf('Bounded pin VGS off upper %.4f V; both gates min/max %.4f/%.4f V; VDS upper %.4f V. Pin screens within limits = %d.\n',result.offgate_upper_V,result.gate_lower_V,result.gate_upper_V,result.drain_upper_V,result.within_pin_screens);
fprintf('Signed terminal energy includes displacement, diode and channel currents. Intrinsic gate, overlap, thermal allocation and hardware release require separate evidence.\n');
end
