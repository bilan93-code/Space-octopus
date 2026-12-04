% Run in this directory after populating the physical evidence record.
% This screen does not replace the raw-data coverage and inspection record.
lines = splitlines(string(fileread('measurement-record.csv')));
expected = 17;
pending = 0;
failed = 0;
for row=1:expected
    fields = split(lines(row+1),',');
    assert(numel(fields)==7 && str2double(fields(1))==row);
    label = char(fields(6));
    units = char(fields(7));
    observed = str2double(fields(2));
    uncertainty = str2double(fields(3));
    lo = str2double(fields(4));
    hi = str2double(fields(5));
    has_limit = isfinite(lo) || isfinite(hi);
    if ~isfinite(observed) || ~isfinite(uncertainty) || uncertainty<0 || ~has_limit
        pending = pending+1;
        fprintf('PENDING  %02d %s [%s]\n',row,label,units);
    elseif (isfinite(lo) && observed-uncertainty<lo) || (isfinite(hi) && observed+uncertainty>hi)
        failed = failed+1;
        fprintf('FAIL     %02d %s [%.6g +/- %.6g %s]\n',row,label,observed,uncertainty,units);
    else
        fprintf('PASS     %02d %s [%.6g +/- %.6g %s]\n',row,label,observed,uncertainty,units);
    end
end
fprintf('Numeric checks: %d passed, %d failed, %d pending.\n',expected-failed-pending,failed,pending);
assert(pending==0 && failed==0,'Physical evidence acceptance remains open.');
