function pass = score_hold(cases)
% Each row summarizes one hot, loaded, stabilized hold; columns defined in
% TEST-PROTOCOL.md. Unknown measurements and incomplete sweeps fail closed.
pass = false;
if size(cases,2) ~= 14 || size(cases,1) < 24
    return
end
if ~all(isfinite(cases(:)))
    return
end
for row = 1:size(cases,1)
    v = cases(row,:);
    % signed torque direction, electric angle, conservative signed-direction
    % minimum torque magnitude, absolute uncertainty, maximum hotspot + its
    % uncertainty, minimum plate temperature, max drift, dwell and time
    % constant; max measured shaft excursion, max phase peak, latched fault,
    % highest measured bus voltage.
    if abs(v(1)) ~= 1 || v(2) < 0 || v(2) >= 360 || v(4) <= 0 || v(3)-v(4) < 220
        return
    end
    if v(6) <= 0 || v(5)+v(6) > 100 || v(7) < 45 || v(7) > v(5)
        return
    end
    if abs(v(8)) > 1 || v(10) <= 0 || v(9) < max(1,5*v(10))
        return
    end
    if v(11) < 0 || v(11) > 0.1 || v(12) <= 0 || v(12) > 20 || v(13) ~= 0 || v(14) < 42 || v(14) > 54
        return
    end
end
for direction = [-1 1]
    for angle = 0:30:330
        % circular angle error, including measurements just below 360 deg
        delta = abs(mod(cases(:,2)-angle+180,360)-180);
        if ~any((cases(:,1)==direction) & (delta<=2))
            return
        end
    end
end
pass = true;
end
