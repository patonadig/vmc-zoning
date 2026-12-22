view = "iso";
module newi() color("Tan") import("../../stl/Test/vmc_interface.stl");
module band() color("Tan") import("../../stl/Test/vmc_interface_testband.stl");
if (view == "iso") newi();
if (view == "band") band();
if (view == "box") { newi(); color("Gainsboro", 0.6) translate([0,0,230]) rotate([180,0,0]) import("../../stl/box_frame.stl"); }
