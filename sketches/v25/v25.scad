// v25: cable management options (massing sketch, nothing to print)
//  opt = "A"  separate cable box on the +Y strip, open bundle with clips to the ebox
//  opt = "B"  taller ebox with full-height slots, cables clipped on the lid
//  opt = "C"  cable box + closed duct between the top cartridges + ebox (one enclosed path)
include <../../scad/box.scad>
part = "none";
opt = "A";
show_cover = false;
$fn = 40;

TOPZ = ROOF_Z + LID_T;            // 218, lid top
CB_W = 2.4;                       // wall
CB_X = [60, 274];                 // cable box, x
CB_Y = [86, 119.5];               // y (top servos end at y 83, lid edge 121.9)
CB_H = 32;                        // outer height incl. floor, without cover
SLOT = 2.0;                       // vertical slot width (cables flat, stacked edge-up)
DUCT_X = [152.5, 176.5];          // duct between the top cartridges (gap x 148.7 .. 180)
DUCT_H = 22;
EB_Y1o = EB_C[1] + EB_OUT[1]/2;   // ebox +Y outer face
B_EXTRA = 16;                     // option B: ebox this much taller

module frame_ctx() color("Gainsboro", 0.5) import("../../stl/box_frame.stl", convexity = 12);
module carts() for (p = PORTS) port_frame(p) color("LightGreen")
  import(p[2] == OWN124 ? "../models/asm124.stl" : "../models/asm77.stl", convexity = 8);

// open-top tray with vertical slots from floor to top edge; slots = [[face, x], ...], face +1 / -1 (y)
module slotted_box(x, y, h, slots_y = [], slots_x = [], col = "SandyBrown") {
  color(col) difference() {
    translate([x[0], y[0], TOPZ]) cube([x[1] - x[0], y[1] - y[0], h]);
    translate([x[0] + CB_W, y[0] + CB_W, TOPZ + CB_W]) cube([x[1] - x[0] - 2*CB_W, y[1] - y[0] - 2*CB_W, h]);
    for (s = slots_y) translate([s[1] - SLOT/2, s[0] > 0 ? y[1] - CB_W - 1 : y[0] - 1, TOPZ + CB_W]) cube([SLOT, CB_W + 2, h]);
    for (s = slots_x) translate([s[0] > 0 ? x[1] - CB_W - 1 : x[0] - 1, s[1] - SLOT/2, TOPZ + CB_W]) cube([CB_W + 2, SLOT, h]);
  }
  if (show_cover) color("Peru", 0.6) translate([x[0], y[0], TOPZ + h]) cube([x[1] - x[0], y[1] - y[0], 2.4]);
}

// cable runs (orange): polyline of points
module run(pts, d = 4) color("OrangeRed") for (i = [0 : len(pts) - 2]) hull() { translate(pts[i]) sphere(d = d, $fn = 8); translate(pts[i + 1]) sphere(d = d, $fn = 8); }

LOBE_X = [104, 168, 232];
module lobe_runs(y_end, z_top) for (x = LOBE_X) run([[x + 6, Y_POS + 30, 150 + (x == 168 ? 60 : 0)], [x + 6, Y_POS + 4, 200], [x + 6, Y_POS + 4, z_top], [x + 6, y_end, z_top]]);
module topservo_runs(y_end) for (x = [100, 225]) run([[x, 70, 238], [x, y_end, 238]]);
module negy_runs() for (p = [[127, 108], [232, 156]]) run([[p[0], Y_NEG - 40, p[1] + 50], [p[0], Y_NEG - 4, 200], [p[0], Y_NEG - 4, TOPZ + 20], [p[0], EB_C[1] - EB_OUT[1]/2, TOPZ + 20]]);

frame_ctx();
color("Silver") lid_raw();
carts();

if (opt == "A" || opt == "C") {
  color("DimGray") ebox_tray();
  if (show_cover) color("SlateGray", 0.6) ebox_cover();
  // +Y face: 3 slots per lobe port; -Y face: 2 per top servo + exit to the ebox
  slotted_box(CB_X, CB_Y, CB_H,
    slots_y = concat([for (x = LOBE_X, d = [-6, 0, 6]) [1, x + d]],
                     [for (x = [94, 100, 219, 225]) [-1, x]],
                     opt == "A" ? [for (d = [-6, 0, 6]) [-1, 164.5 + d]] : []));
  lobe_runs(CB_Y[1] - 4, TOPZ + 15);
  topservo_runs(CB_Y[0] + 4);
  negy_runs();
}
if (opt == "A") {
  // bundle over the lid, held by the round clips
  run([[164.5, CB_Y[0], TOPZ + 8], [164.5, CB_Y[0] - 10, TOPZ + 4], [164.5, EB_Y1o + 6, TOPZ + 4], [164.5, EB_Y1o, TOPZ + 10]], d = 8);
  for (y = [-25, 15, 55]) color("Gold") translate([164.5, y, TOPZ]) cylinder(d = 15, h = 2);
}
if (opt == "C") {
  // closed duct: tray part between the cartridges, joins both boxes (openings in their walls)
  color("Tan") difference() {
    translate([DUCT_X[0], EB_Y1o - 0.01, TOPZ]) cube([DUCT_X[1] - DUCT_X[0], CB_Y[0] - EB_Y1o + 0.02, DUCT_H]);
    translate([DUCT_X[0] + CB_W, EB_Y1o - 1, TOPZ + CB_W]) cube([DUCT_X[1] - DUCT_X[0] - 2*CB_W, CB_Y[0] - EB_Y1o + 2, DUCT_H]);
  }
  if (show_cover) color("Peru", 0.6) translate([DUCT_X[0], EB_Y1o, TOPZ + DUCT_H]) cube([DUCT_X[1] - DUCT_X[0], CB_Y[0] - EB_Y1o, 2.4]);
  run([[164.5, CB_Y[0] + 6, TOPZ + 10], [164.5, EB_Y1o - 10, TOPZ + 10]], d = 10);
}
if (opt == "B") {
  // taller ebox (massing): same footprint, + B_EXTRA, full-height slots on +Y (6) and -Y (3)
  slotted_box([EB_C[0] - EB_OUT[0]/2, EB_C[0] + EB_OUT[0]/2], [EB_C[1] - EB_OUT[1]/2, EB_Y1o],
    EB_FLOOR + EB_H + B_EXTRA,
    slots_y = concat([for (x = [100, 106, 158.5, 164.5, 170.5, 225, 231]) [1, x]], [for (x = [121, 127, 226, 232]) [-1, x]]),
    col = "DimGray");
  for (x = LOBE_X) run([[x + 6, Y_POS + 30, 150 + (x == 168 ? 60 : 0)], [x + 6, Y_POS + 4, 200], [x + 6, Y_POS + 4, TOPZ + 4],
                         [x + 6, 100, TOPZ + 4], [164.5, 60, TOPZ + 4], [164.5, EB_Y1o + 4, TOPZ + 4], [164.5, EB_Y1o, TOPZ + 20]]);
  for (x = [100, 225]) run([[x, 70, 238], [x, 60, TOPZ + 20], [x + 3, EB_Y1o, TOPZ + 20]]);
  negy_runs();
  for (p = [[164.5, 100], [164.5, 55], [164.5, 15], [164.5, -25], [110, 100], [225, 100]]) color("Gold") translate([p[0], p[1], TOPZ]) cylinder(d = 15, h = 2);
}
