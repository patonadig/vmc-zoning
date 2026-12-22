// v24: printable ebox prototype
include <../../scad/box.scad>
part = "none";
view = "open";
$fn = 48;
module lid_cut() color("Silver") intersection() { lid_raw(); translate([0, -200, 0]) cube([400, 190, 400]); }
module hose() color("Plum") translate([EB_X0 + EB_HOSE_L - 4 + 0.5 + 4 - 1.25 + 0.5, EB_HOSE_Y, EB_Z0 + EB_FLOOR + EB_HOSE_Z]) rotate([0, -90, 0]) { cylinder(d = 16, h = 80); for (i = [0 : 19]) translate([0, 0, i*4]) cylinder(d = 20, h = 2.5); }
if (view == "open") { color("LightSteelBlue") ebox_tray(); pcb_dummy(); hose(); }
else if (view == "tray") color("LightSteelBlue") ebox_tray();
else if (view == "cover") color("SlateGray") rotate([180, 0, 0]) ebox_cover();
else if (view == "clamp") { color("LightSteelBlue") intersection() { ebox_tray(); eb_hose_zone(); } translate([45, 0, 0]) rotate([0, 0, 0]) color("SlateGray") translate([0, 0, 2*(EB_Z0 + EB_FLOOR) + 38]) mirror([0, 0, 1]) intersection() { ebox_cover(); eb_hose_zone(); } }
else if (view == "exploded") { lid_cut(); color("LightSteelBlue") ebox_tray(); pcb_dummy(); hose(); color("SlateGray") translate([0, 0, 70]) ebox_cover(); }
else if (view == "closed") { color("Silver") lid_raw(); color("LightSteelBlue") ebox_tray(); hose(); color("SlateGray") ebox_cover(); }
