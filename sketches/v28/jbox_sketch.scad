// v28 - motor junction box, CONCEPT SKETCH ONLY (massing model, not a print part).
// Outer 80 (X) x 50 (Y) x 30 (Z). Conduit enters at -X, 2 cables leave at +X.
// view = "A_closed" | "A_open" | "A_cut_hose" | "A_cut_wago" | "B_open" | "W1" | "W2" | "W3"
view = "A_open";
$fn = 48;

L = 80; W = 50; H = 30; T = 2.5;               // outer size, wall
SPLIT_Z = 15;                                   // concept A: parting plane = all hole axes
B_AX_Z = 13.5;                                  // concept B: hole axes (tray + flat lid with tongues)
HOSE_D = 20.4; HOSE_GD = 16.8; HOSE_X1 = 20;    // conduit bore / ring ID (as ebox EB_HOSE_*), held 0..20
EXIT = [[13, 7.3], [-13, 6.5]];                 // [y, cable OD]
EXIT_X0 = 72;                                   // exit block starts here (8 of grip incl. wall)
SCR = [[11, 18.5], [11, -18.5], [76, 0]];       // 3 screws: 2 flanking the conduit, 1 between the cables
WG = [18.8, 18.6, 8.4];                         // WAGO 221-413: width (3 poles) x depth (wire dir) x height
WG2273 = [14, 16.7, 5.8];                       // WAGO 2273-203
RIB = 1.2;

module rbox(s, r = 3) hull() for (x = [r, s[0] - r], y = [r, s[1] - r]) translate([x, y, 0]) cylinder(r = r, h = s[2]);
module shell(z0, z1) translate([0, -W/2, z0]) difference() {
  rbox([L, W, z1 - z0]);
  translate([T, T, z0 == 0 ? T : -1]) rbox([L - 2*T, W - 2*T, z1 - z0 - T + 1], 1);
}
module hose_bore(az) translate([-1, 0, az]) rotate([0, 90, 0]) {
  cylinder(d = HOSE_D, h = HOSE_X1 + 2);
  for (i = [0:2]) translate([0, 0, HOSE_X1 - 3 - i*4]) cylinder(d = HOSE_D + 2, h = 1);   // ring grooves in the sketch = rings in reality
}
module exit_bores(az) for (e = EXIT) translate([EXIT_X0 - 1, e[0], az]) rotate([0, 90, 0]) cylinder(d = e[1], h = 12);
module blocks(z0, z1) {                          // solid end blocks, cut later
  translate([T - 0.01, -W/2 + T, z0]) cube([HOSE_X1 - T, W - 2*T, z1 - z0]);
  translate([EXIT_X0, -W/2 + T, z0]) cube([L - T - EXIT_X0 + 0.01, W - 2*T, z1 - z0]);
}
module screw_cut_base() for (s = SCR) translate([s[0], s[1], -1]) cylinder(d = 2.6, h = SPLIT_Z + 2);
module screw_cut_cover() for (s = SCR) translate([s[0], s[1], 0]) {
  translate([0, 0, SPLIT_Z + 3]) cylinder(d = 6.4, h = 20);                                  // head pocket from the top
  translate([0, 0, SPLIT_Z - 1]) cylinder(d = 3.4, h = 5);
  translate([0, 0, SPLIT_Z + 3 - 1.4]) cylinder(d1 = 3.4, d2 = 6.2, h = 1.4);
}

// ---------- concept A: clamshell, split at the hole axes ----------
module A_base() color("DimGray") difference() {
  union() {
    shell(0, SPLIT_Z); blocks(T, SPLIT_Z);
    difference() { translate([0, -W/2, SPLIT_Z - 0.01]) translate([T, T, 0]) rbox([L - 2*T, W - 2*T, 2], 1);      // locating lip
                   translate([T + 1.2, -W/2 + T + 1.2, SPLIT_Z - 1]) rbox([L - 2*T - 2.4, W - 2*T - 2.4, 4], 1); }
  }
  hose_bore(SPLIT_Z); exit_bores(SPLIT_Z); screw_cut_base();
  translate([-1, -HOSE_D/2, SPLIT_Z]) cube([HOSE_X1 + 2, HOSE_D, 5]);                     // lip gap over the conduit
  for (e = EXIT) translate([EXIT_X0 - 1, e[0] - e[1]/2, SPLIT_Z]) cube([12, e[1], 5]);
}
module A_cover() color("SlateGray", 0.9) difference() {
  union() {
    translate([0, 0, H]) mirror([0, 0, 1]) shell(0, H - SPLIT_Z);
    blocks(SPLIT_Z, H - T + 0.01);
    translate([28, -W/2 + 3.2, 22.6]) cube([32, 2, H - T - 22.6 + 0.01]);                  // hold-down ribs over the wago cassette
    translate([28, -W/2 + 17.5, 22.6]) cube([32, 2, H - T - 22.6 + 0.01]);
  }
  hose_bore(SPLIT_Z); exit_bores(SPLIT_Z); screw_cut_cover();
  translate([0, -W/2 + T - 0.01, SPLIT_Z - 1]) difference() { translate([T - 0.2, -0.2, 0]) rbox([L - 2*T + 0.4, W - 2*T + 0.4, 3.2], 1); }   // groove for the lip
}

// ---------- concept B: deep tray + flat lid with tongues ----------
module B_tray() color("DimGray") difference() {
  union() { shell(0, H - T); blocks(T, B_AX_Z); }
  translate([0, 0, B_AX_Z - SPLIT_Z]) { hose_bore(SPLIT_Z); exit_bores(SPLIT_Z); }
  translate([-1, -HOSE_D/2, B_AX_Z]) cube([T + 2, HOSE_D, 30]);
  for (e = EXIT) translate([L - T - 1, e[0] - e[1]/2, B_AX_Z]) cube([T + 2, e[1], 30]);
  for (s = SCR) translate([s[0], s[1], -1]) cylinder(d = 2.6, h = 40);
}
module B_lid() color("SlateGray", 0.9) difference() {
  union() {
    translate([0, -W/2, H - T]) rbox([L, W, T]);
    translate([T + 0.2, -HOSE_D/2 - 3, B_AX_Z]) cube([HOSE_X1 - T - 0.2, HOSE_D + 6, H - T - B_AX_Z + 0.01]);   // tongue over the conduit
    translate([0, -HOSE_D/2 + 0.2, B_AX_Z]) cube([T + 0.5, HOSE_D - 0.4, H - T - B_AX_Z + 0.01]);              // plug in the wall slot
    for (e = EXIT) translate([EXIT_X0, e[0] - e[1]/2 - 3, B_AX_Z]) cube([L - T - EXIT_X0 - 0.2, e[1] + 6, H - T - B_AX_Z + 0.01]);
    for (e = EXIT) translate([L - T - 0.5, e[0] - e[1]/2 + 0.2, B_AX_Z]) cube([T + 0.5, e[1] - 0.4, H - T - B_AX_Z + 0.01]);
  }
  translate([0, 0, B_AX_Z - SPLIT_Z]) { hose_bore(SPLIT_Z); exit_bores(SPLIT_Z); }
  for (s = SCR) translate([s[0], s[1], H - 2]) cylinder(d1 = 3.4, d2 = 6.4, h = 2.01);
  for (s = SCR) translate([s[0], s[1], 0]) cylinder(d = 3.4, h = 40);
}

// ---------- contents ----------
module conduit(az) color("Gray") translate([-30, 0, az]) rotate([0, 90, 0]) for (i = [0 : 11]) translate([0, 0, i*4]) {
  cylinder(d = 20, h = 2.5); cylinder(d = 16, h = 4);
}
module cables(az) for (e = EXIT) color("Black") translate([L - 10, e[0], az]) rotate([0, 90, 0]) cylinder(d = e[1], h = 35);
module wire(pts, c) color(c) for (i = [0 : len(pts) - 2]) hull() { translate(pts[i]) sphere(d = 2.6, $fn = 12); translate(pts[i+1]) sphere(d = 2.6, $fn = 12); }
module wago(s = WG, edge = false) {             // body; openings on the -Y face (local), lever on top
  color("Orange", 0.9) cube(s);
  color("WhiteSmoke") for (i = [0:2]) translate([s[0]/6 + i*s[0]/3, -0.01, s[2]/2]) rotate([-90, 0, 0]) cylinder(d = 3.5, h = 2, $fn = 16);
  color("Orange") translate([0.6, s[1]*0.35, s[2]]) cube([s[0] - 1.2, s[1]*0.6, 1.2]);
}
// W2 cassette: 3 x 221-413 standing on edge, openings towards +Y (wire street)
CAS = [28, -W/2 + T + 0.5];
module cassette(z0) translate([CAS[0], CAS[1], z0]) {
  color("Peru") difference() {
    cube([3*WG[2] + 4*RIB, WG[1] + RIB, 6]);
    for (i = [0:2]) translate([RIB + i*(WG[2] + RIB), RIB, 1]) cube([WG[2], WG[1] + 1, 10]);
  }
  for (i = [0:2]) translate([RIB + i*(WG[2] + RIB), RIB, 1]) wago_edge_py();
}
module wago_flat_py(s = WG) translate([0, s[1], 0]) mirror([0, 1, 0]) wago(s);          // footprint s0 x s1, openings at +Y
module wago_edge_py(s = WG) translate([s[2], 0, 0]) rotate([0, -90, 0]) wago_flat_py(s); // on its side, lever towards -X
module wiring(az, z_w) {
  ys = [-4, 0, 4]; cs = ["SaddleBrown", "RoyalBlue", "YellowGreen"];
  for (k = [0:2]) {
    xw = CAS[0] + RIB + WG[2]/2 + k*(WG[2] + RIB);
    yo = CAS[1] + RIB + WG[1];
    wire([[HOSE_X1 - 2, ys[k], az + 2], [HOSE_X1 + 6, 8 + 3*k, az + 3], [xw, 10 + 3*k, z_w + 6], [xw, yo + 4, z_w + 6], [xw, yo, z_w + 6]], cs[k]);
    for (e = EXIT) wire([[EXIT_X0 + 2, e[0] + (k - 1)*1.6, az], [EXIT_X0 - 6, e[0] > 0 ? 12 + 2*k : 4 + 2*k, az + 2], [xw + 1.6*(e[0] > 0 ? 1 : -1), 12 + 3*k, z_w + (e[0] > 0 ? 12 : 1.5)], [xw + 1.6*(e[0] > 0 ? 1 : -1), yo + 4, z_w + (e[0] > 0 ? 12 : 1.5)], [xw, yo, z_w + (e[0] > 0 ? 12 : 1.5)]], cs[k]);
  }
}
module label(t, p, s = 4) color("Black") translate(p) linear_extrude(0.4) text(t, size = s, halign = "center", valign = "center");

// ---------- top-view base layouts ----------
module base_plan() color("DimGray") difference() { union() { shell(0, SPLIT_Z); blocks(T, SPLIT_Z); } hose_bore(SPLIT_Z); exit_bores(SPLIT_Z); screw_cut_base(); }

if (view == "A_closed") { A_base(); A_cover(); conduit(SPLIT_Z); cables(SPLIT_Z); }
if (view == "A_open") {
  A_base(); conduit(SPLIT_Z); cables(SPLIT_Z); cassette(T); wiring(SPLIT_Z, T + 1);
  translate([0, 0, 45]) A_cover();
}
if (view == "A_cut_hose") intersection() { union() { A_base(); A_cover(); conduit(SPLIT_Z); cables(SPLIT_Z); } translate([-40, 0, -1]) cube([200, 40, 40]); }
if (view == "A_cut_wago") intersection() { union() { A_base(); A_cover(); cables(SPLIT_Z); cassette(T); } translate([-40, -12.5, -1]) cube([200, 60, 40]); }
if (view == "B_open") {
  B_tray(); conduit(B_AX_Z); cables(B_AX_Z);
  translate([0, 0, 40]) B_lid();
}
if (view == "W1") {                              // 3 x 221-413 flat in a row: does not fit
  base_plan(); conduit(SPLIT_Z); cables(SPLIT_Z);
  for (i = [0:2]) translate([HOSE_X1 + 1 + i*(WG[0] + RIB), -W/2 + T + 0.5, T]) wago_flat_py();
  color("Red", 0.5) translate([EXIT_X0, -W/2 + T, T]) cube([HOSE_X1 + 1 + 3*WG[0] + 2*RIB - EXIT_X0, WG[1] + 1, 12]);
  label("W1: 3 x 221 flat - 10 mm too long", [L/2, W/2 + 8, 0]);
}
if (view == "W2") {
  base_plan(); conduit(SPLIT_Z); cables(SPLIT_Z); cassette(T); wiring(SPLIT_Z, T + 1);
  label("W2: 3 x 221 on edge in a cassette", [L/2, W/2 + 8, 0]);
}
if (view == "W3") {                              // 3 x 2273-203 flat
  base_plan(); conduit(SPLIT_Z); cables(SPLIT_Z);
  for (i = [0:2]) translate([HOSE_X1 + 5 + i*(WG2273[0] + RIB), -W/2 + T + 0.5, T]) wago_flat_py(WG2273);
  label("W3: 3 x 2273-203 flat (push-in)", [L/2, W/2 + 8, 0]);
}
