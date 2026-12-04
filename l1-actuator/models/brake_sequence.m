function [next,torque_mode,release_allow,motion_allowed,coil_mode] = brake_sequence(state,request_run,manual_reset,interlock,proof,coil)
% Ground-fixture reference, called every 10 ms. Hardware E-stop is independent.
% State = [mode, age_ticks, proof_dwell_ticks, latched_reason].
% Interlock = [E-stop, drive_ready, independent_restraint_ready, feedback_valid, signed_load_valid].
% Proof = [brake_engaged, brake_released, output_stationary, slip, preload_proved, load_transfer_proved].
% Coil = [verified_zero_current, measured_pullin_current_in_band, measured_hold_current_in_band].
% coil_mode=0 no power, 1 regulated pull-in, 2 regulated hold. External
% hardware enforces the current ceiling and inhibit. The reference limits pull-in to 250 ms.
% Active-high mechanical proof inputs here are normalized by the harness adapter.
% Torque modes: 0 disabled, 1 stationary signed preload, 2 motion target,
% 3 controlled deceleration/hold, 4 controlled unload to zero under restraint.
% Modes: 0 fault, 1 parked, 2 preloading, 3 releasing, 4 driving,
% 5 stopping, 6 applying spring brake, 7 unloading motor into brake, 8 verifying reduced hold current.
% Reasons: 1 invalid argument, 2 interlock/slip, 3 contradictory contacts,
% 4 invalid signed load, 5 mechanical proof lost, 6 transition timed out.
next=[0 0 0 1]; torque_mode=0; release_allow=false; motion_allowed=false; coil_mode=0;
if numel(state)~=4 || numel(interlock)~=5 || numel(proof)~=6 || numel(coil)~=3 || ~isscalar(request_run) || ~isscalar(manual_reset)
    return
end
state=reshape(state,1,4); ins=reshape(interlock,1,5); p=reshape(proof,1,6);
coil=reshape(coil,1,3);
flags=[request_run manual_reset ins p coil];
if any((flags~=0)&(flags~=1)) || any(~isfinite(state)) || any(state~=floor(state)) || any(state<0) || state(1)>8 || state(4)>6 || (state(1)>0 && state(4)~=0)
    return
end
mode=state(1); age=state(2)+1; dwell=state(3);
eng=p(1); rel=p(2); stopped=p(3); preload=p(5); transferred=p(6);
if ins(1) || ~ins(2) || ~ins(3) || ~ins(4) || p(4)
    next=[0 0 0 2]; return
end
if (eng && rel) || sum(coil)>1
    next=[0 0 0 3]; return
end
if (~ins(5) && (mode>=2 || request_run))
    next=[0 0 0 4]; return
end
% New behavior is selected on the same scan as an input or state transition.
% Full-current release needs two fresh valid scans. Preload, reduced-current
% hold, apply and unload each need ten scans (100 ms).
reason=0;
switch mode
    case 0
        if manual_reset && dwell==1 && ~request_run && eng && stopped && coil(1)
            % A supervised reset starts only from a proved, supported parked load.
            if transferred
                mode=1;
            end
        end
        next=[mode 0 0 0];
        if mode==0
            % Observe a healthy released reset button before a new rising edge.
            next(3)=double(~manual_reset && ~request_run);
            next(4)=state(4);
        end
        return
    case 1
        if ~eng || ~stopped || ~coil(1)
            reason=5;
        elseif request_run && ~manual_reset
            mode=2;
        end
    case 2
        if ~eng || ~stopped || ~coil(1)
            reason=5;
        elseif ~request_run
            mode=7;   % abort while still engaged; unwind motor torque gently
        else
            dwell=(dwell+1)*double(preload);
            if dwell>=10
                mode=3;
            elseif age>=300
                reason=6;
            end
        end
    case 3
        if ~stopped || ~preload
            reason=5; % keep load secured by the independent restraint
        elseif ~request_run
            mode=6;
        elseif age>=25
            reason=6; % hard supervisory deadline even if evidence arrives on this scan
        else
            dwell=(dwell+1)*double(rel && coil(2));
            if dwell>=2
                mode=8;
            end
        end
    case 4
        if ~rel || ~coil(3)
            reason=5;
        elseif ~request_run
            mode=5;
        end
    case 5
        if ~rel || ~coil(3)
            reason=5;
        else
            dwell=(dwell+1)*double(stopped && preload);
            if dwell>=10
                mode=6;
            elseif age>=1000
                reason=6;
            end
        end
    case 6
        if ~stopped || ~preload
            reason=5;
        else
            dwell=(dwell+1)*double(eng && coil(1));
            if dwell>=10
                mode=7;
            elseif age>=100
                reason=6;
            end
        end
    case 7
        if ~stopped || ~eng || ~coil(1)
            reason=5;
        else
            dwell=(dwell+1)*double(transferred);
            if dwell>=10
                mode=1;
            elseif age>=300
                reason=6;
            end
        end
    case 8
        if ~stopped || ~preload || ~rel || (age>=25 && coil(2))
            reason=5;
        elseif ~request_run
            mode=6;
        elseif age>=170
            % A cold high-inductance coil can retain current above the
            % reduced band for >1.5 s with the normal recirculation bypass.
            reason=6;
        else
            dwell=(dwell+1)*double(coil(3));
            if dwell>=10
                mode=4;
            end
        end
end
if reason~=0
    next=[0 0 0 reason]; return
end
if mode~=state(1)
    age=0; dwell=0;
end
% Stable modes have no elapsed timeout and never accumulate an unbounded counter.
if mode==1 || mode==4
    age=0;
end
next=[mode age dwell 0];
if mode==2 || mode==3 || mode==6 || mode==8
    torque_mode=1;
elseif mode==4
    torque_mode=2;
elseif mode==5
    torque_mode=3;
elseif mode==7
    torque_mode=4;
end
if mode==3
    coil_mode=1;
elseif mode==4 || mode==5 || mode==8
    coil_mode=2;
end
release_allow=coil_mode~=0;
motion_allowed=mode==4 && rel && ~eng;
end
