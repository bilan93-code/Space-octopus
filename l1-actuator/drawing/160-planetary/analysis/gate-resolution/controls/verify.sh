#!/bin/sh
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
# Compose native source locally to avoid the 0.7.2 nested-callable payload cap.
# The expanded body is the unmodified public workspace transaction.
sed '1d;$d;/if nargin<2/d' guard_profile.m > "$work/profile"
awk -v profile="$work/profile" -v guard=guarded_transaction.m '
/^%% PROFILE/{while ((getline line <profile)>0) print line;close(profile);next}
/^%% EXECUTE/{while ((getline line <guard)>0) print line;close(guard);next}
{print}' transaction_cases.m > "$work/tests.m"
runmat --no-jit --offline - < "$work/tests.m" > guard-tests.txt
awk -v profile="$work/profile" '/p=guard_profile\(rate\)/{while ((getline line <profile)>0) print line;close(profile);sub(/p=guard_profile\(rate\);/,"")}{print}' trajectory_windows.m > "$work/windows.m"
(echo 'engineeringCase=0;';cat "$work/windows.m") | runmat --no-jit --offline - > trajectory-windows.txt
runmat --offline - < emergency_reference.m > operating-ripple.txt
(cd phase-csa && runmat check --offline --json phase-csa.circuit > module-erc.json && runmat check --offline --json verify.circuit > analog.json && runmat --offline - < tolerance.m > tolerance.txt)
runmat --no-jit --offline - < watchdog_test.m > watchdog.txt
(cd phase-csa && runmat --offline - < torque_error.m > torque-error.txt)
runmat --no-jit --offline - < moving_loop.m > moving-loop.txt
sed -e 's/for rate=\[12000 20000\]/for rate=12000/' -e 's/for engineeringCase=\[0 1 2\]/for engineeringCase=[3 4]/' -e 's/count==462 \&\& angleCases==160/count==154 \&\& angleCases==64/' -e 's/Three current profiles at 12 and 20kHz/Two broad-sensor current profiles at unified 12kHz/' "$work/tests.m" > "$work/broad.m"
runmat --no-jit --offline - < "$work/broad.m" > broad-guard-tests.txt
runmat --no-jit --offline - < broad_loop.m > broad-loop.txt
awk -v profile="$work/profile" -v guard=guarded_transaction.m '
/^%% PROFILE/{while ((getline line <profile)>0) print line;close(profile);next}
/^%% EXECUTE/{while ((getline line <guard)>0) print line;close(guard);next}
{print}' transfer_cases.m > "$work/transfer.m"
runmat --no-jit --offline - < "$work/transfer.m" > transfer-tests.txt
runmat --offline - < transition_ripple.m > transition-ripple.txt
