% Use ./run_observed.sh from this directory to replay every selected trace.
[status,msg]=system('bash run_observed.sh');assert(status==0);disp(msg);
