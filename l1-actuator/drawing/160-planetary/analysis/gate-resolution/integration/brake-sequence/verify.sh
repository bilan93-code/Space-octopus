#!/bin/sh
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
# The public supervisor has early returns at top level and no internal loops.
# A one-iteration block makes those returns exit one scan in the native template.
sed '1d;$d;s/\<return\>/break/g' ../../../../../../models/brake_sequence.m > "$work/brake_step"
awk -v body="$work/brake_step" '/^%% REPLAY_BRAKE_STEP/{print "brake_pending=true;while brake_pending;brake_pending=false;";while ((getline line <body)>0) print line;close(body);print "end";next}{print}' system_cases.m > "$work/system.m"
runmat --no-jit --offline - < "$work/system.m" > results.txt
awk -v guard=../../controls/guarded_transaction.m '/^%% INCLUDE_GUARD_OPERATOR/{while ((getline line <guard)>0) print line;close(guard);next}{print}' guard_link.m > "$work/guard.m"
runmat --no-jit --offline - < "$work/guard.m" > guard-link.txt
runmat --no-jit --offline - < blackout.m > blackout.txt
runmat --no-jit --offline - < drive_actions.m > drive-actions.txt
