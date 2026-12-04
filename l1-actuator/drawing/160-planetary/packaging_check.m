% Packaging values in mm, relative to brake rear-face Z datum.
board_OD=138; cold_plate_OD=142; enclosure_ID=148; enclosure_OD=156;
old_area=137*158;
board_area=pi*(board_OD/2)^2;
cold_plate_front=-40;
module_max_height=55.8;
cover_front=-104;
encoder_mount_aft=-32.1;
shaft_tip_aft=-22.5;
cartridge_edge_clearance=(enclosure_ID-cold_plate_OD)/2;
cap_axial_clearance=cold_plate_front-module_max_height-cover_front;
encoder_partition_clearance=encoder_mount_aft-cold_plate_front;
assert(cartridge_edge_clearance>0 && cap_axial_clearance>0 && encoder_partition_clearance>0);
assert((enclosure_OD-enclosure_ID)/2>0 && board_OD<cold_plate_OD);
fprintf('Board area %.1f mm2, or %.1f%% of the earlier rectangular outline.\n',board_area,100*board_area/old_area);
fprintf('Radial clearances: %.2f mm PCB-to-cold-plate rim, %.2f mm cold-plate edge-to-housing.\n', ...
    (cold_plate_OD-board_OD)/2,cartridge_edge_clearance);
fprintf('Axial allowances: %.2f mm tallest component-to-rear cover; %.2f mm nearest encoder mount-to-cold plate.\n', ...
    cap_axial_clearance,encoder_partition_clearance);
fprintf('Axial separation of shaft tip and PCB module: %.2f mm. No through-shaft board opening.\n',shaft_tip_aft-cold_plate_front);
fprintf('Nominal geometry screen. Reserve actual vent and cable termination clearances.\n');
