// ============================================================================
//  MOTOR JUNCTION BOX (sketch rounds v28 / v29, modelled 2026-11-29)
//  Taped (double-sided tape) to the side of the VMC motor; not on the VMC drawings.
//  - Clamshell: base + cover split at z = JB_SPLIT, which is the axis of every hole,
//    so with the cover off the conduit, both cables and the 3 Wagos lift out.
//  - Conduit (same corrugated conduit as the ebox) enters at -X, clamped on 3 rings.
//  - 2 cables (7.0 and 6.2) leave at +X through a 6 mm wall with 2 light ribs each.
//  - 3 x WAGO 221-413 lying flat, levers up, in a U round a central wiring court
//    (A middle facing +Y, B conduit end facing +X, C cable end facing -X):
//    the three cores of each cable run within about 8 mm of the same length.
//  - Wagos sit in 3 mm frames with friction bumps; ribs under the cover hold them down.
//  - 3 screws (the ONE screw type, SCREW_* in vmc_params.scad).
//
//  jb_part = "base" | "cover" | "test" | "assembly" | "open" | "print" | "none"
//  Print (ABS): base floor down, cover top down. No supports.
//  Test: stl/Test/jbox_test.stl = both ends of base and cover (screw them together).
// ============================================================================
include <vmc_params.scad>
jb_part = "open";

// ---------------- envelope ----------------
JB_L = 85;  JB_W = 50;  JB_H = 30;          // outer: X (conduit -> cables), Y, Z (Z = 0 is the taped back)
JB_T = 2.5;                                 // walls, floor and roof
JB_R = 3;                                   // outer corner radius
JB_SPLIT = 15;                              // parting plane = axis height of conduit and cables
JB_BACK_MIN = 10;                           // user: cables at least this far from the taped back

// ---------------- conduit (values as EB_HOSE_* in box.scad - keep in step; test printed OK 2026-11-24) ----------------
JB_HOSE_D = 20.4;                           // bore = conduit OD 20 + 0.4
JB_HOSE_L = 15;                             // held length from the outer face (= inner face of the hose block)
JB_HOSE_RIBS = 3;  JB_HOSE_PITCH = 4.0;
JB_HOSE_RIB = [1.0, 1.8];                   // ring width, height (ID 16.8 over the 16 groove)
JB_HOSE_Y = -3;                             // axis, shifted -Y to clear Wago B
JB_HOSE_SQ = 0.3;                           // bore halves offset so the closed bore is 0.3 lower than wide (as EB_SPLIT)

// ---------------- cables ----------------
JB_EXIT_T = 6;                              // exit wall thickness
JB_EXIT = [[-16, 7.0], [-5, 6.2]];          // [y, cable OD measured]; bore = OD
JB_EXIT_RIB = [0.8, 0.25];                  // rib width, radial height (ID = OD - 0.5): light grip only
JB_EXIT_RIB_X = [1.7, 3.5];                 // rib starts, from the inner face of the exit wall
JB_EXIT_CH = 0.5;                           // entry chamfer both ends
assert(JB_SPLIT - max([for (e = JB_EXIT) e[1]]) / 2 >= JB_BACK_MIN, "cables closer than JB_BACK_MIN to the back");

// ---------------- screws ----------------
JB_FLANGE = SCREW_L - 4.5;                  // cover material under the head -> 4.5 bite in the base
JB_SCR = [[8, 18.5], [8, -18.5], [JB_L - 4.5, 14]];
JB_BOSS_D = 7;                              // base boss of the exit-end screw
JB_POCKET_D = SCREW_HEAD_D + 0.4;           // head pocket from the cover top

// ---------------- lip ----------------
JB_LIP = [1.2, 2.0];                        // base lip thickness, height above the split
JB_LIP_CLR = 0.2;

// ---------------- Wagos ----------------
WG = [18.8, 18.6, 8.4];                     // WAGO 221-413: width (3 poles) x depth (wire direction) x height (datasheet)
JB_WG_CLR = 0.2;                            // per side in the frame
JB_CR = [1.2, 3];                           // frame wall, height
JB_BUMP = 0.3;                              // friction bump protrusion (0.1 interference)
JB_HOLD = [12, 1.6, 0.2];                   // hold-down rib length, thickness, gap over the Wago top

JB_IN = [JB_T, JB_L - JB_T, -JB_W/2 + JB_T, JB_W/2 - JB_T];   // inner x0, x1, y0, y1
JB_C_BACK = JB_SCR[2][0] - JB_BOSS_D/2;                       // Wago C frame stops at the screw boss
JB_B_FRONT = JB_HOSE_L + JB_WG_CLR + WG[1];
JB_C_FRONT = JB_C_BACK - JB_WG_CLR - WG[1];
JB_COURT_X = (JB_B_FRONT + JB_C_FRONT) / 2;
// [translate, rot z]; local Wago frame: footprint [0, WG0] x [0, WG1], wire openings on the +Y face, lever on top
JB_WAGOS = [[[JB_COURT_X - WG[0]/2, JB_IN[2] + JB_WG_CLR, JB_T], 0],               // A, openings +Y
            [[JB_HOSE_L + JB_WG_CLR, JB_IN[3] - JB_WG_CLR, JB_T], -90],            // B, openings +X
            [[JB_C_BACK - JB_WG_CLR, JB_IN[3] - JB_WG_CLR - WG[0], JB_T], 90]];    // C, openings -X
echo(str("JBOX court between B and C fronts: ", JB_C_FRONT - JB_B_FRONT, " mm; lowest cable edge ", JB_SPLIT - 3.5, " mm above the back"));

// ============================================================================
module jb_rbox(s, r) hull() for (x = [r, s[0] - r], y = [r, s[1] - r]) translate([x, y, 0]) cylinder(r = r, h = s[2], $fn = 32);
module jb_outer(z0, h) translate([0, -JB_W/2, z0]) jb_rbox([JB_L, JB_W, h], JB_R);
module jb_inner(z0, h, grow = 0) translate([JB_T - grow, -JB_W/2 + JB_T - grow, z0]) jb_rbox([JB_L - 2*JB_T + 2*grow, JB_W - 2*JB_T + 2*grow, h], max(0.5, JB_R - JB_T + grow));
module jb_wago_at(i) translate(JB_WAGOS[i][0]) rotate([0, 0, JB_WAGOS[i][1]]) children();

module jb_hose_bore(az) translate([-1, JB_HOSE_Y, az]) rotate([0, 90, 0]) difference() {
  cylinder(d = JB_HOSE_D, h = JB_HOSE_L + 2, $fn = 96);
  for (i = [0 : JB_HOSE_RIBS - 1]) translate([0, 0, 1 + JB_HOSE_L - 4 - i*JB_HOSE_PITCH]) difference() {
    cylinder(d = JB_HOSE_D + 2, h = JB_HOSE_RIB[0], $fn = 96);
    translate([0, 0, -1]) cylinder(d = JB_HOSE_D - 2*JB_HOSE_RIB[1], h = JB_HOSE_RIB[0] + 2, $fn = 96);
  }
}
module jb_exit_bores() for (e = JB_EXIT) translate([JB_L - JB_EXIT_T, e[0], JB_SPLIT]) rotate([0, 90, 0]) {
  difference() {
    translate([0, 0, -1]) cylinder(d = e[1], h = JB_EXIT_T + 2, $fn = 64);
    for (x = JB_EXIT_RIB_X) translate([0, 0, x]) difference() {
      cylinder(d = e[1] + 1, h = JB_EXIT_RIB[0], $fn = 64);
      translate([0, 0, -1]) cylinder(d = e[1] - 2*JB_EXIT_RIB[1], h = JB_EXIT_RIB[0] + 2, $fn = 64);
    }
  }
  translate([0, 0, -0.01]) cylinder(d1 = e[1] + 2*JB_EXIT_CH, d2 = e[1], h = JB_EXIT_CH, $fn = 64);
  translate([0, 0, JB_EXIT_T - JB_EXIT_CH + 0.01]) cylinder(d1 = e[1], d2 = e[1] + 2*JB_EXIT_CH, h = JB_EXIT_CH, $fn = 64);
}
// slots above (base) the hole axes through the lip
module jb_lip_gaps() {
  translate([-1, JB_HOSE_Y - JB_HOSE_D/2, JB_SPLIT]) cube([JB_HOSE_L + 2, JB_HOSE_D, JB_LIP[1] + 1]);
  for (e = JB_EXIT) translate([JB_L - JB_EXIT_T - 1, e[0] - e[1]/2, JB_SPLIT]) cube([JB_EXIT_T + 2, e[1], JB_LIP[1] + 1]);
}
module jb_lip(z0, h, clr = 0) difference() { jb_inner(z0, h, clr); jb_inner(z0 - 1, h + 2, -JB_LIP[0] - clr); }
module jb_end_blocks(z0, z1) {
  translate([JB_IN[0] - 0.01, JB_IN[2] - 0.01, z0]) cube([JB_HOSE_L - JB_T + 0.01, JB_W - 2*JB_T + 0.02, z1 - z0]);
  translate([JB_L - JB_EXIT_T, JB_IN[2] - 0.01, z0]) cube([JB_EXIT_T - JB_T + 0.01, JB_W - 2*JB_T + 0.02, z1 - z0]);
}
module jb_frame() {                          // local Wago frame: back + 2 sides, open towards the wire openings
  c = JB_WG_CLR; w = JB_CR[0];
  difference() {
    translate([-c - w, -c - w, 0]) cube([WG[0] + 2*c + 2*w, WG[1] + c + w, JB_CR[1]]);
    translate([-c, -c, -1]) cube([WG[0] + 2*c, WG[1] + c + 1, JB_CR[1] + 2]);
  }
  for (x = [-c, WG[0] + c]) translate([x, WG[1]/2, 0]) cylinder(r = JB_BUMP, h = JB_CR[1], $fn = 16);   // bump centred on the frame face: 0.1 into the Wago
}

module jbox_base() difference() {
  union() {
    difference() { jb_outer(0, JB_SPLIT); jb_inner(JB_T, JB_SPLIT); }
    jb_end_blocks(JB_T - 0.01, JB_SPLIT);
    translate([JB_SCR[2][0], JB_SCR[2][1], 0]) cylinder(d = JB_BOSS_D, h = JB_SPLIT, $fn = 32);
    for (i = [0:2]) jb_wago_at(i) translate([0, 0, -0.01]) jb_frame();
    jb_lip(JB_SPLIT - 0.01, JB_LIP[1] + 0.01);
  }
  jb_hose_bore(JB_SPLIT + JB_HOSE_SQ/2); jb_exit_bores(); jb_lip_gaps();
  for (s = JB_SCR) translate([s[0], s[1], -1]) cylinder(d = SCREW_PILOT_D, h = JB_SPLIT + 2, $fn = 24);   // through (user rule)
}

module jbox_cover() difference() {
  union() {
    difference() { jb_outer(JB_SPLIT, JB_H - JB_SPLIT); jb_inner(JB_SPLIT - 1, JB_H - JB_SPLIT - JB_T + 1); }
    jb_end_blocks(JB_SPLIT, JB_H - JB_T + 0.01);
    translate([JB_SCR[2][0] - 5, JB_SCR[2][1] - 4.8, JB_SPLIT]) cube([5 + JB_L - JB_T - JB_SCR[2][0], 9.6, JB_H - JB_T - JB_SPLIT + 0.01]);   // exit-screw boss (above Wago C)
    for (i = [0:2]) jb_wago_at(i) translate([WG[0]/2 - JB_HOLD[0]/2, WG[1]*0.55 - JB_HOLD[1]/2, WG[2] + JB_HOLD[2]])
      cube([JB_HOLD[0], JB_HOLD[1], JB_H - 2*JB_T - WG[2] - JB_HOLD[2] + 0.01]);
  }
  jb_hose_bore(JB_SPLIT - JB_HOSE_SQ/2); jb_exit_bores();
  jb_lip(JB_SPLIT - 1, JB_LIP[1] + JB_LIP_CLR + 1, JB_LIP_CLR);
  for (s = JB_SCR) translate([s[0], s[1], 0]) {
    translate([0, 0, JB_SPLIT + JB_FLANGE]) cylinder(d = JB_POCKET_D, h = JB_H, $fn = 32);
    translate([0, 0, JB_SPLIT + JB_FLANGE]) screw_csk_hole(JB_FLANGE + 1);
  }
}

// ---------------- dummies for views ----------------
module jb_wago() {
  color("Orange") cube(WG);
  color("WhiteSmoke") for (i = [0:2]) translate([WG[0]/6 + i*WG[0]/3, WG[1] - 1.99, WG[2]/2]) rotate([-90, 0, 0]) cylinder(d = 3.5, h = 2, $fn = 16);
  color("DarkOrange") translate([0.6, WG[1]*0.05, WG[2] - 0.01]) cube([WG[0] - 1.2, WG[1]*0.65, 0.6]);
}
module jb_contents() {
  for (i = [0:2]) jb_wago_at(i) jb_wago();
  color("Gray") translate([-30, JB_HOSE_Y, JB_SPLIT]) rotate([0, 90, 0]) for (i = [0 : 10]) translate([0, 0, i*4]) { cylinder(d = 20, h = 2.5, $fn = 48); cylinder(d = 16, h = 4, $fn = 48); }
  for (e = JB_EXIT) color("Black") translate([JB_L - JB_EXIT_T + 1, e[0], JB_SPLIT]) rotate([0, 90, 0]) cylinder(d = e[1], h = 30, $fn = 32);
}
module jbox_cover_print() translate([0, 0, JB_H]) rotate([180, 0, 0]) jbox_cover();
module jbox_test() {                         // both ends of base and cover, laid out for printing
  ends = [[-1, JB_HOSE_L + 3], [JB_L - JB_EXIT_T - 6, JB_L + 1]];
  for (k = [0:1]) translate([k*40 - ends[k][0], 0, 0]) {
    intersection() { jbox_base(); translate([ends[k][0], -40, -1]) cube([ends[k][1] - ends[k][0], 80, 50]); }
    translate([0, 60, 0]) intersection() { jbox_cover_print(); translate([ends[k][0], -40, -1]) cube([ends[k][1] - ends[k][0], 80, 50]); }
  }
}

if (jb_part == "base") jbox_base();
else if (jb_part == "cover") jbox_cover_print();
else if (jb_part == "test") jbox_test();
else if (jb_part == "assembly") { color("DimGray") jbox_base(); color("SlateGray") jbox_cover(); jb_contents(); }
else if (jb_part == "open") { color("DimGray") jbox_base(); jb_contents(); translate([0, 0, 45]) color("SlateGray") jbox_cover(); }
else if (jb_part == "print") { color("DimGray") jbox_base(); translate([0, 60, 0]) color("SlateGray") jbox_cover_print(); }
