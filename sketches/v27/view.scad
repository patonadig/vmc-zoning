include <../../scad/cable_manager.scad>
cm_part = "none";
view = "open";
$fn = 32;
module carts() for (p = PORTS) port_frame(p) color("LightGreen") import(p[2] == OWN124 ? "../models/asm124.stl" : "../models/asm77.stl", convexity = 8);
if (view == "open" || view == "closed") {
  color("Gainsboro", 0.5) import("../../stl/box_frame.stl", convexity = 12);
  color("Silver") lid_raw(); carts(); color("DimGray") ebox_tray(); pcb_dummy();
  if (view == "closed") color("SlateGray") ebox_cover();
  cm_assembly(view == "closed");
}
if (view == "joint") { color("DimGray") ebox_tray(); pcb_dummy(); cm_assembly(false); }
if (view == "print") { color("SandyBrown") import("../../stl/cable_manager_base.stl"); translate([160, 0, 0]) color("Peru") import("../../stl/cable_manager_cover.stl"); }
