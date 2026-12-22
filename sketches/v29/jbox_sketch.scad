// v29 - motor junction box, CONCEPT SKETCH (massing model, not a print part).
// Concept A: clamshell split at z = 15 through all hole axes. Outer 80 (X) x 50 (Y) x 30 (Z), ABS, taped to the motor.
// Conduit in at -X (2-ring clamp), cables 7.0 / 6.2 out at +X. 3 x WAGO 221-413 flat, levers up, in a U around a wiring court.
// view = "closed" | "open" | "plan" | "cut_cable" | "cut_hold"
view = "open";
$fn = 48;

L = 80; W = 50; H = 30; T = 2.5; SPLIT_Z = 15;
HOSE_D = 20.4; HOSE_GD = 16.8; HOSE_X1 = 11; HOSE_Y = 0;     // conduit bore, ring ID, held 0..11 (2 rings)
EXIT_X0 = L - 6;                                              // 6 mm thick exit wall
EXIT = [[-16, 7.0], [-5, 6.2]];                               // [y, cable OD]  bore = OD, 2 ribs ID OD-0.5
SCR = [[6, 18.5], [6, -18.5], [76.5, 14]];                    // 3 screws
WG = [18.8, 18.6, 8.4]; RIB = 1.2;                            // 221-413 W (3 poles) x D (wire dir) x H
// wago placements: [translate, rot z]   (wago_flat_py footprint 18.8 x 18.6, openings at +Y)
WAGOS = [[[33.1, -W/2 + T + 0.5, T], 0],          // A: mid, openings +Y
         [[11.5,  W/2 - T - 0.5, T], -90],        // B: left, openings +X
         [[L - 6 - 0.5, 3.2, T], 90]];            // C: right, openings -X
WCOL = ["YellowGreen", "SaddleBrown", "RoyalBlue"];          // A = PE, B = L, C = N (sketch only)

module rbox(s, r = 3) hull() for (x = [r, s[0] - r], y = [r, s[1] - r]) translate([x, y, 0]) cylinder(r = r, h = s[2]);
module shell(z0, z1) translate([0, -W/2, z0]) difference() {
  rbox([L, W, z1 - z0]);
  translate([T, T, z0 == 0 ? T : -1]) rbox([L - 2*T, W - 2*T, z1 - z0 - T + 1], 1);
}
module hose_bore() translate([-1, HOSE_Y, SPLIT_Z]) rotate([0, 90, 0]) difference() {
  cylinder(d = HOSE_D, h = HOSE_X1 + 2);
  for (i = [0:1]) translate([0, 0, 1 + HOSE_X1 - 3 - i*4]) difference() { cylinder(d = HOSE_D + 1, h = 1); translate([0, 0, -1]) cylinder(d = HOSE_GD, h = 3); }
}
module exit_bores() for (e = EXIT) translate([EXIT_X0 - 1, e[0], SPLIT_Z]) rotate([0, 90, 0]) difference() {
  cylinder(d = e[1], h = 8);
  for (z = [2.5, 5]) translate([0, 0, z]) difference() { cylinder(d = e[1] + 1, h = 0.8); translate([0, 0, -1]) cylinder(d = e[1] - 0.5, h = 3); }
}
module blocks(z0, z1) {
  translate([T - 0.01, -W/2 + T, z0]) cube([HOSE_X1 - T, W - 2*T, z1 - z0]);
  translate([EXIT_X0, -W/2 + T, z0]) cube([L - T - EXIT_X0 + 0.01, W - 2*T, z1 - z0]);
}
module bosses(z0, z1) for (s = SCR) if (s[0] > 40) translate([s[0] - 4.8, s[1] - 4.8, z0]) cube([5, 9.6, z1 - z0]);   // cover only: head pocket wider than the exit wall
module wago(s = WG) {
  color("Orange", 0.95) cube(s);
  color("WhiteSmoke") for (i = [0:2]) translate([s[0]/6 + i*s[0]/3, -0.01, s[2]/2]) rotate([-90, 0, 0]) cylinder(d = 3.5, h = 2, $fn = 16);
  color("DarkOrange") translate([0.6, s[1]*0.3, s[2] - 0.01]) cube([s[0] - 1.2, s[1]*0.65, 0.6]);   // lever
}
module wago_flat_py() translate([0, WG[1], 0]) mirror([0, 1, 0]) wago();
module cradle_py() difference() {                              // 3 mm frame, open at the wire side
  translate([-RIB - 0.2, -RIB - 0.2, 0]) cube([WG[0] + 2*RIB + 0.4, WG[1] + RIB + 0.2, 3]);
  translate([-0.2, -0.2, -1]) cube([WG[0] + 0.4, WG[1] + 5, 5]);
  translate([WG[0]/2 - 4, -RIB - 1, -1]) cube([8, 3, 5]);       // finger notch to lift it out
}
module placed(i) translate(WAGOS[i][0]) rotate([0, 0, WAGOS[i][1]]) children();

module base() color("DimGray") difference() {
  union() {
    shell(0, SPLIT_Z); blocks(T, SPLIT_Z);
    for (i = [0:2]) placed(i) translate([0, 0, -0.01]) cradle_py();
    difference() { translate([T, -W/2 + T, SPLIT_Z - 0.01]) rbox([L - 2*T, W - 2*T, 2], 1);                     // locating lip
                   translate([T + 1.2, -W/2 + T + 1.2, SPLIT_Z - 1]) rbox([L - 2*T - 2.4, W - 2*T - 2.4, 4], 1); }
  }
  hose_bore(); exit_bores();
  for (s = SCR) translate([s[0], s[1], -1]) cylinder(d = 2.6, h = SPLIT_Z + 2);
  translate([-1, HOSE_Y - HOSE_D/2, SPLIT_Z]) cube([HOSE_X1 + 2, HOSE_D, 5]);
  for (e = EXIT) translate([EXIT_X0 - 1, e[0] - e[1]/2, SPLIT_Z]) cube([12, e[1], 5]);
}
module cover() color("SlateGray", 0.9) difference() {
  union() {
    translate([0, 0, H]) mirror([0, 0, 1]) shell(0, H - SPLIT_Z);
    blocks(SPLIT_Z, H - T + 0.01); bosses(SPLIT_Z, H - T + 0.01);
    for (i = [0:2]) placed(i) translate([WG[0]/2 - 6, WG[1]*0.25, WG[2] + 0.2]) cube([12, 2, H - T - WG[2] - T - 0.2 + 0.01]);   // hold-down rib on each wago
  }
  hose_bore(); exit_bores();
  for (s = SCR) translate([s[0], s[1], 0]) {
    translate([0, 0, SPLIT_Z + 3]) cylinder(d = 6.4, h = 20);
    translate([0, 0, SPLIT_Z - 1]) cylinder(d = 3.4, h = 5);
    translate([0, 0, SPLIT_Z + 3 - 1.4]) cylinder(d1 = 3.4, d2 = 6.2, h = 1.4);
  }
  translate([T - 0.2, -W/2 + T - 0.2, SPLIT_Z - 1]) rbox([L - 2*T + 0.4, W - 2*T + 0.4, 3.2], 1);                   // lip groove
}

// ---------- contents ----------
module conduit() color("Gray") translate([-30, HOSE_Y, SPLIT_Z]) rotate([0, 90, 0]) for (i = [0 : 9]) translate([0, 0, i*4]) { cylinder(d = 20, h = 2.5); cylinder(d = 16, h = 4); }
module cables() for (e = EXIT) color("Black") translate([EXIT_X0 + 2, e[0], SPLIT_Z]) rotate([0, 90, 0]) cylinder(d = e[1], h = 30);
module wire(pts, c) color(c) for (i = [0 : len(pts) - 2]) hull() { translate(pts[i]) sphere(d = 2.4, $fn = 10); translate(pts[i+1]) sphere(d = 2.4, $fn = 10); }
OPN = [[42.5, -3.4], [30.1, 12.6], [54.9, 12.6]];      // opening centres
NRM = [[0, 1], [1, 0], [-1, 0]];
module wiring() {
  zo = T + WG[2]/2;
  for (i = [0:2]) {
    f = OPN[i] + 8*NRM[i]; o = OPN[i];
    wire([[HOSE_X1 - 3, HOSE_Y - 3 + 3*i, SPLIT_Z], [22, -1 + 1.5*i, zo + 3], [f[0] - 2, f[1], zo + 2], [o[0] - 2*NRM[i][1], o[1] - 2*NRM[i][0], zo]], WCOL[i]);
    for (k = [0:1]) let(e = EXIT[k], s = (k == 0 ? 1 : -1))
      wire([[EXIT_X0 + 1, e[0] + (i - 1)*1.8, SPLIT_Z], [EXIT_X0 - 8, -2 - 2*i - 3*k, zo + 3 + 2*k], [f[0] + 2*s, f[1] + 2*s*NRM[i][0], zo + 2 + 2*k],
            [o[0] + 6*s*NRM[i][1], o[1] + 6*s*NRM[i][0], zo]], WCOL[i]);
  }
}
module label(t, p, s = 3.5, c = "Black") color(c) translate(p) linear_extrude(0.4) text(t, size = s, halign = "center", valign = "center");
module wagos() for (i = [0:2]) placed(i) wago_flat_py();

if (view == "closed") { base(); cover(); conduit(); cables(); }
if (view == "open") { base(); wagos(); conduit(); cables(); wiring(); translate([0, 0, 48]) cover(); }
if (view == "plan") {
  base(); wagos(); conduit(); cables(); wiring();
  label("A", [42.5, -14, 12]); label("B", [20.8, 14, 12]); label("C", [64.2, 14, 12]);
  label("court", [42.5, 18, 16], 3, "White");
  label("7.0", [92, -16, 16], 3); label("6.2", [92, -5, 16], 3);
}
if (view == "cut_cable") intersection() { union() { base(); cover(); cables(); wagos(); } translate([-40, EXIT[1][0], -1]) cube([200, 60, 40]); }
if (view == "cut_hold") intersection() { union() { base(); cover(); conduit(); wagos(); } translate([-40, 12.6, -1]) cube([200, 60, 40]); }
