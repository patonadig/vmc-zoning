// ============================================================================
//  VMC ZONING BOX - COMPLETE SYSTEM (assembly view, nothing to print here)
//  Frame (incl. the motor interface band) + 2 port panels + lid + electronics box + PCB + cable manager
//  + 7 damper cartridges (6 x 77, 1 x 124), all in their final LOCKED position.
//
//  - The frame comes from stl/box_frame.stl (it is fused in Python by scad/build_frame.py:
//    re-run that after changing box.scad or vmc_interface_gen.py). Everything else is live
//    geometry from box.scad, so parameter changes show up directly.
//  - Cartridges come from sketches/models/asm77.stl / asm124.stl (valve77/124.scad part
//    "assembly"; re-export them after changing the valves).
//  - Use preview (F5). A full render (F6) of imported STLs gives "mesh not closed" errors;
//    that is an OpenSCAD import limitation, not a fault in the print files.
//
//  view = "assembled" | "exploded" | "section_x" (cut at x = CUT_X) | "section_y" (cut at y = CUT_Y)
//         | "no_lid" (looks into the box) | "brace" (frame + handling brace, before the panels go on)
// ============================================================================
include <box.scad>
use <cable_manager.scad>    // cm_base() / cm_cover(), modules only
part = "none";              // switch off box.scad's own part selector
SHOW_CABLE_MANAGER = true;  // shield-shaped cable manager on the lid
view = "assembled";
SHOW_CARTRIDGES = true;
SHOW_VENT = true;           // red block = stock vent exhaust zone (approx.)
EXPLODE = 60;               // mm, for view = "exploded"
CUT_X = 168;  CUT_Y = 0;
$fn = 48;

module frame_part()  color("Gainsboro") import("../stl/box_frame.stl", convexity = 12);
module panels_part(e = 0) color("SkyBlue") { translate([0, e, 0]) panel(1); translate([0, -e, 0]) panel(-1); }
module lid_part()    color("Silver") lid();
module ebox_part(e = 0) {
  translate([0, 0, e])     { color("DimGray") ebox_tray(); pcb_dummy(); }
  translate([0, 0, 2 * e]) color("SlateGray", 0.7) ebox_cover();
}
module cable_manager_part(e = 0) if (SHOW_CABLE_MANAGER) translate([0, 0, ROOF_Z + LID_T]) {
  color("SandyBrown") cm_base();
  translate([0, 0, e]) color("Peru", 0.7) cm_cover();
}
module cartridges(e_side = 0, e_top = 0, top = true) if (SHOW_CARTRIDGES) for (p = PORTS) if (top || p[1] != "top")
  translate(p[1] == "+Y" ? [0, e_side, 0] : p[1] == "-Y" ? [0, -e_side, 0] : [0, 0, e_top])
    port_frame(p) color(p[2] == OWN124 ? "PaleGreen" : "LightGreen")
      import(p[2] == OWN124 ? "../sketches/models/asm124.stl" : "../sketches/models/asm77.stl", convexity = 8);
module vent_mark() if (SHOW_VENT) color("Red", 0.4) translate([172, Y_NEG - 40, 0]) cube([113, 40, 17]);

module system(e = 0, lid = true) {
  frame_part();
  panels_part(e);
  if (lid) { translate([0, 0, 1.5 * e]) { lid_part(); ebox_part(e / 2); cable_manager_part(e / 2); } }
  cartridges(e * 1.6, 1.5 * e, lid);
  vent_mark();
}
module cut(axis) intersection(convexity = 12) {
  children();
  if (axis == "x") translate([CUT_X, -250, -50]) cube([250, 500, 450]);
  else             translate([-50, CUT_Y, -50]) cube([450, 250, 450]);
}

if      (view == "assembled") system();
else if (view == "exploded")  system(EXPLODE);
else if (view == "no_lid")    system(0, false);
else if (view == "section_x") cut("x") system();
else if (view == "section_y") cut("y") system();
else if (view == "brace")     { frame_part(); color("Orange") brace(); }
