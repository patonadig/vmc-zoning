// v19: interface merged into the frame (one part), box 15 mm lower, kitchen side spread out
include <../../scad/box.scad>
part = "none";
view = "kitchen";
$fn = 48;
S = "../../stl/";
module frame_stl() color("Gainsboro") import(str(S, "box_frame.stl"));
module lid_stl()   color("Silver") translate([0,0,ROOF_Z + LID_T]) rotate([180,0,0]) import(str(S, "box_lid.stl"));
module tray_stl()  color("DimGray") translate([EB_C[0], EB_C[1], EB_Z0]) import(str(S, "box_ebox_tray.stl"));
module cover_stl() color("SlateGray") translate([EB_C[0], EB_C[1], EB_Z0 + EB_FLOOR + EB_H + EB_COVER_T]) rotate([180,0,0]) import(str(S, "box_ebox_cover.stl"));
module carts() for (p = PORTS) port_frame(p) color(p[2] == OWN124 ? "PaleGreen" : "LightGreen") import(p[2] == OWN124 ? "../models/asm124.stl" : "../models/asm77.stl");
module panels() color("SkyBlue") { panel(1); panel(-1); }
module vent_mark() color("Red", 0.5) translate([172, Y_NEG - 40, 0]) cube([113, 40, 17]);   // exhaust zone (approx.)
if (view == "kitchen" || view == "lobe") { frame_stl(); panels(); lid_stl(); tray_stl(); cover_stl(); carts(); vent_mark(); }
else if (view == "frame") frame_stl();
else if (view == "brace") { frame_stl(); color("Orange") brace(); }
else if (view == "top") { frame_stl(); lid_stl(); tray_stl(); pcb_dummy(); carts(); }
else if (view == "ebox") { color("Silver") intersection() { lid_stl(); translate([EB_C[0] - 90, EB_C[1] - 50, 0]) cube([180, 100, 400]); } tray_stl(); pcb_dummy(); translate([0, 0, 50]) cover_stl(); }
else if (view == "ribs") { frame_stl(); color("Orange") brace(); }
