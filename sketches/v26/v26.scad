// v26: cable manager with the "Wire Manager" flex arms + snap cover, T-shaped base (sketch)
//  shape = "T"       full-width head along the +Y edge (reference)
//  shape = "square"  square head between the top servos
//  shape = "shield"  pentagon head: wide edge on +Y, slanted sides down to the stem
//  view  = "lid" (on the box) | "close" (arms / corner detail, no box)
include <../../scad/box.scad>
part = "none";
shape = "shield";
view = "lid";
show_cover = false;
$fn = 24;

TOPZ   = ROOF_Z + LID_T;          // 218
FLOOR  = 2.2;
ARM_T  = 2.2;                     // arm thickness (wall)
ARM_W  = 6.2;                     // arm width along the wall (as the example)
GAP    = 4.0;                     // cable gap between arms (example: 6.0)
CORNER = 4.0;                     // no arm closer than this to a corner
STEM_X = [152.5, 176.5];          // 24 wide, between the top cartridges (gap x 148.7 .. 180)
EB_Y1o = EB_C[1] + EB_OUT[1]/2;   // ebox +Y outer face (-51.05)
Y_TOP  = 119.5;                   // +Y edge of the head (lid edge 121.9)

// outlines, counter-clockwise, in lid coordinates
function outline(s) =
  s == "T"      ? [[STEM_X[0], EB_Y1o], [STEM_X[1], EB_Y1o], [STEM_X[1], 86], [270, 86], [270, Y_TOP], [64, Y_TOP], [64, 86], [STEM_X[0], 86]] :
  s == "square" ? [[STEM_X[0], EB_Y1o], [STEM_X[1], EB_Y1o], [STEM_X[1], 50], [212, 50], [212, Y_TOP], [117, Y_TOP], [117, 50], [STEM_X[0], 50]] :
  /* shield */    [[STEM_X[0], EB_Y1o], [STEM_X[1], EB_Y1o], [STEM_X[1], 58], [211, 87], [236, Y_TOP], [93, Y_TOP], [118, 87], [STEM_X[0], 58]];

// arm profile from the example (u = inwards from the outer face, z up)
ARM_2D = [[0, 0], [0, 11.8], [0.26, 12.26], [2.82, 14.82], [2.2, 15.44], [2.2, 17], [3.76, 17], [5.31, 15.43],
          [5.52, 14.76], [5.28, 14.18], [2.82, 11.67], [2.3, 10.62], [2.2, 9.85], [2.2, 0]];

module arm() rotate([90, 0, 0]) linear_extrude(ARM_W, center = true) polygon(ARM_2D);   // outer face at u = 0 (x = 0), inwards +x

// arms along every edge, except the stem end at the ebox (edge 0)
module arms(P) for (i = [1 : len(P) - 1]) let(a = P[i], b = P[(i + 1) % len(P)], d = b - a, L = norm(d),
    n = floor((L - 2*CORNER + GAP) / (ARM_W + GAP)), span = n * ARM_W + (n - 1) * GAP, ang = atan2(d[1], d[0]))
  if (n > 0) for (k = [0 : n - 1]) let(t = (L - span)/2 + ARM_W/2 + k * (ARM_W + GAP))
    translate([a[0] + d[0]/L*t, a[1] + d[1]/L*t, 0]) rotate(ang + 90) arm();   // ccw outline: inside is to the left (local +x)

module base(P) translate([0, 0, TOPZ]) color("SandyBrown") { linear_extrude(FLOOR) polygon(P); arms(P); }
module cover(P) translate([0, 0, TOPZ]) color("Peru", 0.55) {
  translate([0, 0, 17.1]) linear_extrude(1.8) polygon(P);
  translate([0, 0, 12.85]) linear_extrude(4.3) difference() { polygon(P); offset(delta = -2.1) polygon(P); }
}

module carts() for (p = PORTS) port_frame(p) color("LightGreen")
  import(p[2] == OWN124 ? "../models/asm124.stl" : "../models/asm77.stl", convexity = 8);

P = outline(shape);
if (view == "lid") {
  color("Gainsboro", 0.5) import("../../stl/box_frame.stl", convexity = 12);
  color("Silver") lid_raw();
  carts();
  color("DimGray") ebox_tray();
  base(P);
  if (show_cover) cover(P);
} else {
  // corner of the head + a bit of stem, with a 1.2 x 3.8 cable through a gap
  intersection() { union() { base(P); if (show_cover) cover(P); } translate([STEM_X[0] - 60, 40, 0]) cube([90, 90, 400]); }
  color("OrangeRed") translate([STEM_X[1] + 30, 70, TOPZ + FLOOR + 0.2]) cube([1.2, 60, 3.8]);
}
echo(shape = shape, bbox = [min([for (p = P) p[0]]), max([for (p = P) p[0]]), min([for (p = P) p[1]]), max([for (p = P) p[1]])]);
