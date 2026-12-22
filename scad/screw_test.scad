// ============================================================================
//  SCREW TEST - find the holes for the screw used everywhere
//  SCREW_SET = 3   : 3 x 7.5 countersunk self-tappers (current, 2026-11-13)
//  SCREW_SET = 2.4 : 2.4 x 15 pan-head (first test, 2026-11-12: clearance "30", pilot vertical "26",
//                    horizontal "23".."24")
//  - base plate : VERTICAL pilot holes (as in flat parts: panels, ebox, lock pilots), blind, 6 deep
//  - upright    : HORIZONTAL pilot holes (frame seats, lid bosses), blind, 6 deep
//  - tab        : CLEARANCE holes, through 3 mm (the screw must pass freely)
//  - csk tab    : COUNTERSINKS (90 deg) of different head diameters over a clearance hole, 3 mm
//                 plate, printed countersink side DOWN like the panels (pick the one where the head
//                 sits flush or 0.2 below)
//  Labels = diameter x10. Print as is, no supports. Then set SCREW_* in vmc_params.scad.
// ============================================================================
SCREW_SET = 3;
$fn = 48;
PILOTS_V = SCREW_SET == 3 ? [2.8, 2.9, 3.0, 3.1, 3.2, 3.3, 3.4] : [2.0, 2.1, 2.2, 2.3, 2.4, 2.5];
PILOTS_H = SCREW_SET == 3 ? [2.6, 2.7, 2.8, 2.9, 3.0, 3.1, 3.2] : PILOTS_V;
CLRS     = SCREW_SET == 3 ? [3.2, 3.4, 3.6, 3.8] : [2.6, 2.8, 3.0];
CSKS     = SCREW_SET == 3 ? [5.4, 5.8, 6.2, 6.6, 7.0] : [];
CSK_CLR  = 3.6;   CSK_A = 90;
DEPTH = 6;                      // pilot depth (> the 4.5 mm bite of a 7.5 screw in a 3 mm part)
P = 10;                         // hole pitch
N = max(len(PILOTS_V), len(PILOTS_H));
L = N * P + 4;
BASE_T = DEPTH + 1.5;           // blind vertical holes: 1.5 mm floor
module label(s, sz = 3.0) linear_extrude(0.6) text(s, size = sz, halign = "center", valign = "center");
module csk(d, t) {
  dep = (d - CSK_CLR) / 2 / tan(CSK_A / 2);
  translate([0,0,-1]) cylinder(d = CSK_CLR, h = t + 2);
  translate([0,0,-0.01]) cylinder(d1 = d + 0.4, d2 = CSK_CLR, h = dep + 0.2 + 0.01);   // head side = bed side, 0.2 sink
}

difference() {
  union() {
    cube([L, 22, BASE_T]);                                         // base plate
    translate([0, 22, 0]) cube([L, DEPTH + 1.5, 20]);              // upright wall
    translate([L, 0, 0]) cube([len(CLRS) * 9 + 3, 22, 3]);         // clearance tab
    if (len(CSKS) > 0) translate([0, -14, 0]) cube([len(CSKS) * 11 + 3, 14.01, 3]);   // countersink tab
  }
  for (i = [0 : len(PILOTS_V) - 1]) let(x = 2 + P/2 + i*P) {
    translate([x, 7, BASE_T - DEPTH]) cylinder(d = PILOTS_V[i], h = DEPTH + 1);                       // vertical, blind
    translate([x, 16, BASE_T - 0.6 + 0.01]) label(str(round(PILOTS_V[i] * 10)));
  }
  for (i = [0 : len(PILOTS_H) - 1]) let(x = 2 + P/2 + i*P) {
    translate([x, 22 + DEPTH + 1.5 - DEPTH, 13]) rotate([-90, 0, 0]) cylinder(d = PILOTS_H[i], h = DEPTH + 1);  // horizontal, from the back face
    translate([x, 22 + (DEPTH + 1.5)/2, 20 - 0.6 + 0.01]) label(str(round(PILOTS_H[i] * 10)), 2.6);   // on top of the wall
  }
  for (i = [0 : len(CLRS) - 1]) let(x = L + 6 + i*9) {
    translate([x, 7, -1]) cylinder(d = CLRS[i], h = 10);
    translate([x, 16, 3 - 0.6 + 0.01]) label(str(round(CLRS[i] * 10)), 2.6);
  }
  for (i = [0 : len(CSKS) - 1]) let(x = 6.5 + i*11) {
    translate([x, -8, 0]) csk(CSKS[i], 3);
    translate([x, -2.2, 3 - 0.6 + 0.01]) label(str(round(CSKS[i] * 10)), 2.4);
  }
}
