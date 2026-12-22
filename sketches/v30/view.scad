include <../../scad/jbox.scad>
jb_part = "none";
view = "open";
if (view == "closed") { color("DimGray") jbox_base(); color("SlateGray") jbox_cover(); jb_contents(); }
if (view == "open") { color("DimGray") jbox_base(); jb_contents(); translate([0, 0, 45]) color("SlateGray") jbox_cover(); }
if (view == "plan") { color("DimGray") jbox_base(); jb_contents(); }
if (view == "cover_under") translate([0, 0, JB_H]) rotate([180, 0, 0]) color("SlateGray") jbox_cover();
if (view == "cut_hose") intersection() { union() { color("DimGray") jbox_base(); color("SlateGray") jbox_cover(); jb_contents(); } translate([-40, JB_HOSE_Y, -1]) cube([200, 60, 40]); }
if (view == "cut_wago") intersection() { union() { color("DimGray") jbox_base(); color("SlateGray") jbox_cover(); jb_contents(); } translate([-40, 13, -1]) cube([200, 60, 40]); }
if (view == "cut_exit") intersection() { union() { color("DimGray") jbox_base(); color("SlateGray") jbox_cover(); jb_contents(); } translate([-40, -16, -1]) cube([200, 60, 40]); }
if (view == "test") color("Peru") import("../../stl/Test/jbox_test.stl");
