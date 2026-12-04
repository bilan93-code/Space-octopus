function [gate_request,duty,next,observable] = foc_step(state,enabled,healthy,reset_request,raw_angle,offset,encoder_sign,phase_A,dc_V,omega_e,iq_request_A)
% Numeric reference at one 50 us sample. Actual IO, hard inhibit and
% time validation are external. Arguments are specified in foc-interface.md.
% State: [d_integrator_V, q_integrator_V, fault_latch, slew_limited_iq_A].
gate_request = false;
duty = [0 0 0];
next = [0 0 1 0];
observable = [0 0 0];
if numel(state)~=4 || numel(phase_A)~=3
    return
end
state = reshape(state,1,4);
phase_A = reshape(phase_A,1,3);
flags = [enabled,healthy,reset_request,state(3)];
if any((flags~=0) & (flags~=1))
    return
end
values = [state, raw_angle,offset,encoder_sign,phase_A,dc_V,omega_e,iq_request_A];
if ~all(isfinite(values)) || abs(encoder_sign)~=1 || floor(raw_angle)~=raw_angle || raw_angle<0 || raw_angle>=16384
    return
end
if ~healthy || dc_V<42 || dc_V>54 || max(abs(phase_A))>=20 || abs(sum(phase_A))>1.0
    return
end
if ~enabled
    if reset_request
        next = [0 0 0 0];
    else
        next = [0 0 state(3) 0];
    end
    return
end
if state(3)~=0 || reset_request
    return
end
% 10 pole pairs. offset is measured in electrical radians at the A phase flux axis.
theta = mod(10*encoder_sign*(raw_angle*2*pi/16384)-offset,2*pi);
c = cos(theta); s = sin(theta);
alpha = (2*phase_A(1)-phase_A(2)-phase_A(3))/3;
beta = (phase_A(2)-phase_A(3))/sqrt(3);
id = c*alpha+s*beta;
iq = -s*alpha+c*beta;
Ts = 1/20000;
kp = 2*pi*500*(0.39e-3/2);
ki = 2*pi*500*(0.083/2)*(1+0.00393*(65-25));
l = 0.39e-3/2;
flux = 17.1*sqrt(2/3)/(1000*(2*pi/60)*10);
% Commissioning limit for the installed 160:1 planetary joint and 0.75
% assumed static torque transfer. Confirm torque per amp on the fixture.
max_ref = sqrt(2)*220/(160*0.75*(0.252*0.9));
if abs(state(4)) > max_ref + 1e-10
    return
end
wanted = min(max(iq_request_A,-max_ref),max_ref);
ref = state(4)+min(max(wanted-state(4),-200*Ts),200*Ts);
ed = -id; eq = ref-iq;
vd = kp*ed+state(1)-omega_e*l*iq;
vq = kp*eq+state(2)+omega_e*(l*id+flux);
% 54% phase voltage spread preserves the provisional all-low ADC aperture.
limit = 0.54*dc_V/sqrt(3);
scale = min(1,limit/max(1e-12,sqrt(vd^2+vq^2)));
vd_use = scale*vd; vq_use = scale*vq;
va = c*vd_use-s*vq_use;
vb = s*vd_use+c*vq_use;
phase_V = [va,-0.5*va+sqrt(3)/2*vb,-0.5*va-sqrt(3)/2*vb];
common = (max(phase_V)+min(phase_V))/2;
duty = 0.5+(phase_V-common)/dc_V;
anti = 2*pi*500;
next = [state(1)+Ts*(ki*ed+anti*(vd_use-vd)), state(2)+Ts*(ki*eq+anti*(vq_use-vq)), 0, ref];
gate_request = true;
observable = [id iq theta];
end
