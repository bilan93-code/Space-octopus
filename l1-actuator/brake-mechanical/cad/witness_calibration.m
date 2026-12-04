% B0 travel-witness tolerance allocation, mm. Live endpoints must be calibrated
% against independent metrology, never inferred from actuator commands.
nose_z = 53.8; pole_z = 40; armature_t = 10;
gap_set = [0.34 0.38 0.52]; gap_open = [0.06 0.08 0.10];
d_set = nose_z - (pole_z + armature_t + gap_set);
d_open = nose_z - (pole_z + armature_t + gap_open);
min_travel = min(d_open) - max(d_set);
assert(abs(min_travel - 0.24) < 1e-8);
err = 0.010; band = 0.015; hyst = 0.010;
assert(2*(err+band+hyst) < min_travel);
% At a reported released threshold, distance to the true calibrated released
% position may be 0.025 mm, pending measured upper bounds on all terms.
min_clear = (min_travel-band-err)/2 - 0.020 - 0.035;
assert(min_clear > 0);
fprintf('Set nose-target %.3f to %.3f mm (nominal %.3f); open %.3f to %.3f mm (nominal %.3f).\n',min(d_set),max(d_set),d_set(2),min(d_open),max(d_open),d_open(2));
fprintf('Minimal endpoint separation %.3f mm. Proposed calibrated endpoint band %.3f mm, channel error <= %.3f mm, hysteresis %.3f mm.\n',min_travel,band,err,hyst);
fprintf('Earliest RELEASED report gives %.4f mm conservative per-face running clearance under stated geometry and qualified tilt/measurement bounds.\n',min_clear);
fprintf('At nominal calibrated endpoints: ASSERT applied <= %.3f mm, release >= %.3f mm.\n',d_set(2)+band,d_open(2)-band);
