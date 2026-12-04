#!/bin/sh
# Consolidate native solver data without recalculation.
set -eu
native_header='case,HS_detect_ns,LS_detect_ns,HS_clamp_lead_ns,LS_clamp_lead_ns,quiet_die_max_V,quiet_pin_max_V,gate_min_die_or_pin_V,terminal_VDS_max_V,clamp_peak_A,release_contention_peak_A,source_to_clamp_contention_uJ,simultaneous_forward_channel_A,last_die_above_0p5_ns_from_OUT,max_any_on_gate_V,quiet_die_max_after_active_threshold_V,blank_diode_uJ,second_blank_diode_uJ,incoming_t4p5_ns,unused_rise2,unused_rise3,incoming_t90_ns,unused_rise90_2,unused_rise90_3,CLAMP_minus_VCC_max_V,unused_threshold,channel_50mA_last_ns_from_OUT,unused_precurrent,iterations,prior_event_residual_ns,max_step_ns'
printf '%s\n' "$native_header" > hot-handoffs.csv
printf '%s\n' "$native_header" > intermediate-handoffs.csv
printf '%s\n' 'case,CLAMP_minus_VEE_min_V,CLAMP_minus_VCC_max_V,OUT_minus_VEE_min_V,OUT_minus_VCC_max_V,pos_draw_min_A,pos_draw_max_A,neg_receive_min_A,neg_receive_max_A' > driver-pin-rails.csv
for file in rows/*R75*.row; do test ! -s "$file" || cat "$file" >> hot-handoffs.csv; done
for file in rows/c33*.row; do case "$file" in *R75*|*cp*) continue;; esac; test ! -s "$file" || cat "$file" >> intermediate-handoffs.csv; done
for file in rows/*R75*.pins; do test ! -s "$file" || cat "$file" >> driver-pin-rails.csv; done
printf '%s\n' 'id,hard_side,last_package_above_VEEplus1p5_ns,last_package_above_VEEplus1p8_ns,last_package_above_VEEplus2p1_ns,last_channel_50mA_ns,last_die_1p2V_ns,last_die_0p5V_ns,rise_die4p5_ns,rise_die90pct_ns,peak_active_die_V,peak_positive_draw_A,peak_negative_receive_A,peak_quiet_clamp_A,active_pos_uC,active_neg_uC,quiet_die_max_V,quiet_die_min_V' > single-pulses.csv
for file in rows/w*.pulse; do test ! -s "$file" || cat "$file" >> single-pulses.csv; done
