// ============================================================================
//  VALVE CORE - shared by valve77.scad (cartridge, stock socket outer end) and
//  valve124.scad (kitchen spigot, hose outer end). Do not open directly:
//  the wrapper sets T (bayonet table) and OUTER ("socket" | "hose") first.
//
//  Frame: origin = box-side face of the flange, +Z outwards (towards the hose),
//  damper shaft along X at z = ZD, servo on +X, sensor pad on +Y.
// ============================================================================
include <bayonet.scad>

$fn = $preview ? 72 : 160;

// ---------------- main dimensions ----------------
WALL  = 2.2;                         // tube wall
OD    = T[B_OD];
BORE  = OD - 2*WALL;                 // 73.1
ZD    = 12;                          // damper shaft height above the flange face

PLATE_CLR = 0.5;                     // radial clearance plate -> bore
PLATE_D   = BORE - 2*PLATE_CLR;
PLATE_T   = 2.4;
HUB_D     = 10;
HUB_L     = PLATE_D - 1.0;
PLATE_Z0  = -3.7;
PLATE_RIB_X = OD > 100 ? [-HUB_L/4, HUB_L/4] : [];   // ribs on the kitchen plate only
PLATE_RIB_W = 1.6;
PLATE_RIB_H = 4.0;                    // rib height above the plate at the hub

SHAFT_D   = 5.0;                     // D shaft
SHAFT_FLAT = 0.8;                    // depth of the D flat
SHAFT_COMP = 0.20;                   // printed shaft oversize (diametral): +0.5 too thick, +0.35 still tight in the plate hub (ABS, 2026-11-15)
SHAFT_DP   = SHAFT_D + SHAFT_COMP;   // diameter actually modelled for the shaft (flat plane moves out too)
BEAR_D    = SHAFT_D + FIT_D + 0.05;  // 5.4 bearing hole in the wall
SOCK_D    = SHAFT_D + FIT_D;         // D socket in the hub
SOCK_DEPTH = 14;
PIN_D     = 1.75;                    // filament pin
PIN_WALL_D = 2.15;                   // free running hole in the wall
PIN_HUB_D  = 1.85;                   // tight hole in the hub
PIN_DEPTH  = 12;

BOSS_D    = 11;                      // drive-side bearing boss
BOSS_OUT  = OD/2 + 4;                // boss outer face (x)
PBOSS_D   = 6;  PBOSS_OUT = OD/2 + 2;

LEVER_GAP = 0.5;
LEVER_X0  = BOSS_OUT + LEVER_GAP;    // lever inner face
LEVER_T   = 5;
LEVER_X1  = LEVER_X0 + LEVER_T;      // lever outer face (horn side)
LEVER_R   = 16.4;                    // max reach of the lever (clears the far post)
LEVER_CLOSED = -10;                  // lever angle (deg, from +Z towards +Y) when closed
LEVER_OPEN   =  80;                  // lever angle when fully open

HORN_FACE = LEVER_X1 - HORN_T;       // horn outer face of a 1.4 mm horn (the pocket is 1 mm deeper: room for a taller horn)
X_TAB     = HORN_FACE + SG_HORN_FACE_TO_TAB;   // top face of the SG90 tabs

// servo layout along Y (shaft at y = 0, body towards +Y)
SG_C   = SG_BODY_L/2 - SG_SHAFT_FROM_END;      // body centre (y)
SG_H1  = SG_C - SG_HOLE_SP/2;                  // near hole  (-8.5)
SG_H2  = SG_C + SG_HOLE_SP/2;                  // far hole   (19.3)
POST_W = 4.4;                                  // post width along Y
POST_HZ = 5;                                   // post half depth along Z
POST_PILOT = 1.6;

POST_YMAX = max(abs(SG_H1), abs(SG_H2)) + POST_W/2;
POST_X0 = sqrt(pow(BORE/2, 2) - pow(POST_YMAX, 2)) - 1;   // posts start just inside the wall
POST_TOP = ZD + POST_HZ + (X_TAB - POST_X0);               // where the 45 deg gussets end

// outer end: "socket" = copy of the stock box hole (valve77), "hose" = hose spigot with barbs (valve124)
SOCK_HOLE = "stock";
CAV_D  = wedge_space_d(T, SOCK_HOLE);          // space for the stock wedges to turn
HOUS_D = OUTER == "socket" ? CAV_D + 2*WALL : OD;
ZS     = ZD + 13;                              // start of the 45 deg cone (clears the lever)
ZC     = ZS + (HOUS_D - OD)/2;                 // start of the housing
LIP    = hole_lip(T, SOCK_HOLE);



// ---------------- helpers ----------------
// cylinder along +X with a 45 deg "tear" towards +Z (self-supporting when printed +Z down)
module boss_x(d, x0, x1) hull() {
  translate([x0, 0, 0]) rotate([0,90,0]) cylinder(d = d, h = x1 - x0);
  translate([x0, -0.5, d/2 * 1.414 - 0.5]) cube([x1 - x0, 1, 0.5]);
}

module post(yc) {
  y0 = yc - POST_W/2;
  x0 = POST_X0;
  intersection() {
    hull() {
      translate([x0, y0, ZD - POST_HZ]) cube([X_TAB - x0, POST_W, 2*POST_HZ]);
      // 45 deg gusset towards +Z (towards the bed when printed)
      translate([x0, y0, ZD + POST_HZ + (X_TAB - x0)]) cube([0.01, POST_W, 0.01]);
    }
    translate([-200, -200, -1]) cube([400, 400, ZEND + 1]);
  }
}

// ---------------- humidity / temperature sensor chamber (+Y, 90 deg from the shaft) ----------------
// On the room side of the damper (z > ZD), so it still sees room air when the damper is nearly closed.
// Board long side along X (tangential), pin edge towards +X (servo side), so both cables leave together.
DHT_S_L   = DHT_S_U1 - DHT_S_U0;             // sensor length incl. tab
DHT_PX    = DHT_S_L/2 + DHT_S_U0;            // x of the pin edge (sensor centred on x = 0)
function dht_x(u) = DHT_PX - u;
DHT_PH    = DHT_S_W + 2*DHT_CLR;             // pocket along Z
DHT_ZC    = ZD + DHT_PH/2 + 1.5;             // pocket centre (pocket starts 1.5 above the shaft axis)
DHT_Y0    = BORE/2 + 1.0;                    // pocket floor plane (window rim)
DHT_YB    = DHT_Y0 + 0.3 + DHT_S_H;          // board underside (sensor face 0.3 above the rim)
DHT_YP    = DHT_YB + DHT_RECESS;             // pad face
DHT_PAD_X0 = dht_x(DHT_PCB_L) - DHT_PCB_CLR - 2.5;
DHT_PAD_X1 = dht_x(0) + DHT_PCB_CLR + 2.5;
DHT_Z0    = DHT_ZC - DHT_PCB_W/2 - DHT_PCB_CLR - 2.5;
DHT_Z1    = DHT_ZC + DHT_PCB_W/2 + DHT_PCB_CLR + 2.5;
DHT_YIN   = OD/2 - 12;                       // block root, inside the wall
DHT_TOP   = DHT_Z1 + (DHT_YP - OD/2);        // where the 45 deg underside meets the tube

// hose end (OUTER == "hose"): starts above the sensor block and the servo post gussets
ZH0    = max(DHT_TOP, POST_TOP, ZS) + 2;
ZEND   = OUTER == "socket" ? ZC + (T[B_INS] - LIP + 1.0) + LIP    // outer face (stock flange seats here)
                           : ZH0 + HOSE_L;                          // hose tip
module dht_block() intersection() {
  hull() {
    translate([DHT_PAD_X0, DHT_YIN, DHT_Z0]) cube([DHT_PAD_X1 - DHT_PAD_X0, DHT_YP - DHT_YIN, DHT_Z1 - DHT_Z0]);
    // 45 deg underside towards +Z (the bed side when printed)
    translate([DHT_PAD_X0, DHT_YIN, DHT_Z1]) cube([DHT_PAD_X1 - DHT_PAD_X0, 0.5, DHT_YP - DHT_YIN]);
  }
  translate([-200, -200, 0]) cube([400, 400, ZEND]);
}
module dht_cut() {
  // board recess
  translate([dht_x(DHT_PCB_L) - DHT_PCB_CLR, DHT_YB, DHT_ZC - DHT_PCB_W/2 - DHT_PCB_CLR])
    cube([DHT_PCB_L + 2*DHT_PCB_CLR, 20, DHT_PCB_W + 2*DHT_PCB_CLR]);
  // sensor pocket
  translate([dht_x(DHT_S_U1) - DHT_CLR, DHT_Y0, DHT_ZC - DHT_PH/2]) cube([DHT_S_L + 2*DHT_CLR, 20, DHT_PH]);
  // relief for the header solder joints and SMD parts, between the screws
  translate([dht_x(DHT_S_U0), DHT_YB - DHT_RELIEF, DHT_ZC - DHT_RELIEF_W/2]) cube([DHT_S_U0 - 1.5, 5, DHT_RELIEF_W]);
  // window into the duct
  translate([dht_x(DHT_S_U1) - DHT_CLR + DHT_RIM, BORE/2 - 6, DHT_ZC - DHT_PH/2 + DHT_RIM])
    cube([DHT_S_L + 2*DHT_CLR - 2*DHT_RIM, 10, DHT_PH - 2*DHT_RIM]);
  // filament pin holes (pin-end holes of the board): glue 1.75 filament in, melt it over the board
  for (v = [-DHT_HOLE_V, DHT_HOLE_V]) translate([dht_x(DHT_HOLE_U), DHT_YB + 0.01, DHT_ZC + v])
    rotate([90,0,0]) cylinder(d = DHT_PIN_HOLE_D, h = DHT_PIN_DEPTH, $fn = 16);
}
module dht_dummy(board = true) {
  color("White") translate([dht_x(DHT_S_U1), DHT_YB - DHT_S_H, DHT_ZC - DHT_S_W/2]) cube([DHT_S_L, DHT_S_H, DHT_S_W]);
  if (board) color("Red") difference() {
    translate([dht_x(DHT_PCB_L), DHT_YB, DHT_ZC - DHT_PCB_W/2]) cube([DHT_PCB_L, DHT_PCB_T, DHT_PCB_W]);
    for (p = [[DHT_HOLE_U, -DHT_HOLE_V], [DHT_HOLE_U, DHT_HOLE_V], [DHT_HOLE3_U, 0]])
      translate([dht_x(p[0]), DHT_YB - 1, DHT_ZC + p[1]]) rotate([-90,0,0]) cylinder(d = DHT_HOLE_D, h = 5, $fn = 16);
  }
  // header moved to the back side, pins pointing out along +X
  if (board) color("Black") translate([dht_x(4.5), DHT_YB + DHT_PCB_T, DHT_ZC - 3.8]) cube([2.5, 2.5, 7.6]);
  if (board) color("Gold") for (k = [-1:1]) translate([dht_x(4.5) + 1.25, DHT_YB + DHT_PCB_T + 1.25, DHT_ZC + k*2.54])
    rotate([0,90,0]) cylinder(d = 0.64, h = 8, $fn = 8);
}

// ---------------- body ----------------
module body() {
  body_raw();
  // lip cam on the inner face of the socket lip (towards the cavity)
  if (OUTER == "socket") translate([0,0,ZEND - LIP + 0.01]) mirror([0,0,1]) lip_ramp(T, SOCK_HOLE, CAV_D/2 + 0.01);
}
// hose barbs: sawtooth, the diameter grows towards the body, then a step back
module hose_barbs() {
  p = HOSE_L / HOSE_BARBS;
  for (k = [0:HOSE_BARBS - 1]) translate([0,0,ZEND - (k + 1)*p])
    cylinder(d1 = OD + 2*HOSE_BARB_H, d2 = OD, h = p * 0.8);
}
module body_raw() difference() {
  union() {
    bayonet_male(T);
    lock_tab(T);
    translate([0,0,T[B_FT]]) cylinder(d1 = T[B_FOD], d2 = OD, h = (T[B_FOD] - OD)/2);   // flange support
    if (OUTER == "socket") {
      cylinder(d = OD, h = ZS);
      translate([0,0,ZS]) cylinder(d1 = OD, d2 = HOUS_D, h = ZC - ZS);
      translate([0,0,ZC]) cylinder(d = HOUS_D, h = ZEND - ZC);
    } else {
      cylinder(d = OD, h = ZEND - HOSE_TIP_CH);
      translate([0,0,ZEND - HOSE_TIP_CH]) cylinder(d1 = OD, d2 = OD - 2*HOSE_TIP_CH, h = HOSE_TIP_CH);
      hose_barbs();
    }
    translate([0,0,ZD]) boss_x(BOSS_D, BORE/2 - 1, BOSS_OUT);
    translate([0,0,ZD]) mirror([1,0,0]) boss_x(PBOSS_D, BORE/2 - 1, PBOSS_OUT);
    post(SG_H1);
    post(SG_H2);
    dht_block();
  }
  dht_cut();
  // flow path
  if (OUTER == "socket") {
    translate([0,0,-T[B_INS] - 1]) cylinder(d = BORE, h = ZS + T[B_INS] + 1.01);
    translate([0,0,ZS]) cylinder(d1 = BORE, d2 = CAV_D, h = ZC - ZS + 0.01);
    translate([0,0,ZC]) cylinder(d = CAV_D, h = ZEND - LIP - ZC + 0.01);
    translate([0,0,ZEND - LIP - 0.02]) linear_extrude(LIP + 1) bayonet_hole_2d(T, SOCK_HOLE);
  } else translate([0,0,-T[B_INS] - 1]) cylinder(d = BORE, h = ZEND + T[B_INS] + 2);
  // shaft + pin holes
  translate([0,0,ZD]) rotate([0,90,0]) cylinder(d = BEAR_D, h = BOSS_OUT + 1);
  translate([0,0,ZD]) rotate([0,-90,0]) cylinder(d = PIN_WALL_D, h = PBOSS_OUT + 1);
  // servo screw pilots
  for (y = [SG_H1, SG_H2]) translate([X_TAB + 0.01, y, ZD]) rotate([0,-90,0]) cylinder(d = POST_PILOT, h = 10);
}

// ---------------- butterfly plate ----------------
// own frame: shaft along X through the origin; closed = plate normal +Z
module d_profile(d, flat, rot) rotate([rot,0,0]) difference() {
  rotate([0,90,0]) cylinder(d = d, h = 1, center = true);
  translate([-1, -d, d/2 - flat]) cube([2, 2*d, d]);
}
module plate() difference() {
  intersection() {
    union() {
      translate([0,0,PLATE_Z0]) cylinder(d = PLATE_D, h = PLATE_T);
      rotate([0,90,0]) cylinder(d = HUB_D, h = HUB_L, center = true);
      // stiffening ribs across the hub (big plates only), tapering to 0 at the rim
      // (end 3 mm inside the rim at the rib's own x: the half chord there, not PLATE_D/2)
      for (x = PLATE_RIB_X) let(ye = sqrt(pow(PLATE_D/2, 2) - pow(abs(x) + PLATE_RIB_W/2, 2)) - 3) hull() {
        translate([x - PLATE_RIB_W/2, -1, PLATE_Z0]) cube([PLATE_RIB_W, 2, PLATE_T + PLATE_RIB_H]);
        for (s = [-1, 1]) translate([x - PLATE_RIB_W/2, s*ye - 0.5, PLATE_Z0]) cube([PLATE_RIB_W, 1, PLATE_T]);
      }
    }
    translate([-100,-100,PLATE_Z0]) cube([200, 200, 100]);      // flat printable bottom
    translate([0,0,PLATE_Z0 - 1]) cylinder(d = PLATE_D, h = 100); // nothing outside the plate disc
  }
  // D socket on +X (flat normal = lever direction when closed)
  translate([HUB_L/2 - SOCK_DEPTH, 0, 0]) hull() for (x = [0, SOCK_DEPTH + 1])
    translate([x, 0, 0]) d_profile(SOCK_D, SHAFT_FLAT - FIT_D/2, LEVER_CLOSED_ROT);
  // filament pin hole on -X
  translate([-HUB_L/2 - 1, 0, 0]) rotate([0,90,0]) cylinder(d = PIN_HUB_D, h = PIN_DEPTH + 1);
}
LEVER_CLOSED_ROT = -LEVER_CLOSED;   // rotate([a,0,0]) maps +Z to angle -a

// ---------------- shaft + lever ----------------
// own frame: x = 0 at the lever OUTER face (horn side), shaft towards -X,
// lever arm along +Z, D flat normal along +Z
SHAFT_X_IN = (HUB_L/2 - SOCK_DEPTH) + 0.5;           // inner end of the shaft (cartridge x)
SHAFT_LEN  = LEVER_X0 - SHAFT_X_IN;
module lever_2d() intersection() {                   // in the (z, y) plane as 2D (x2d = +Z, y2d = Y)
  offset(r = 1.4 + (HORN_POCKET_CLR - 0.3)/2) hull() { circle(d = HORN_HUB_D); translate([HORN_LEN, 0]) circle(d = HORN_TIP_D); }   // keeps the wall round the bigger pocket
  circle(r = LEVER_R);
}
module horn_pocket_2d() hull() { circle(d = HORN_HUB_D + HORN_POCKET_CLR); translate([HORN_LEN, 0]) circle(d = HORN_TIP_D + HORN_POCKET_CLR); }

module shaft() difference() {
  union() {
    // lever: extrude along -X from x = 0
    rotate([0,-90,0]) linear_extrude(LEVER_T) lever_2d();
    // D shaft
    translate([-LEVER_T, 0, 0]) rotate([0,-90,0]) difference() {
      cylinder(d = SHAFT_DP, h = SHAFT_LEN);
      // local +x maps to +Z (lever direction): cut the D flat there
      translate([SHAFT_DP/2 - SHAFT_FLAT, -SHAFT_D, -1]) cube([SHAFT_D, 2*SHAFT_D, SHAFT_LEN + 2]);
    }
  }
  // horn pocket on the outer face, screw-head recess in the middle
  translate([0.01, 0, 0]) rotate([0,-90,0]) linear_extrude(HORN_POCKET_DEPTH + 0.01) horn_pocket_2d();
  translate([0.01, 0, 0]) rotate([0,-90,0]) cylinder(d = 5.5, h = HORN_POCKET_DEPTH + 1);
}

// ---------------- dummies ----------------
module sg90() color("SteelBlue") {
  bt = X_TAB - (SG_BODY_H - SG_TAB_FROM_BOTTOM - SG_TAB_T);   // body top (gear side) x
  translate([bt, -SG_SHAFT_FROM_END, ZD - SG_BODY_W/2]) cube([SG_BODY_H, SG_BODY_L, SG_BODY_W]);
  difference() {
    translate([X_TAB, SG_C - SG_TAB_L/2, ZD - SG_BODY_W/2]) cube([SG_TAB_T, SG_TAB_L, SG_BODY_W]);
    for (y = [SG_H1, SG_H2]) translate([X_TAB - 1, y, ZD]) rotate([0,90,0]) cylinder(d = SG_HOLE_D, h = 5);
  }
  translate([HORN_FACE + HORN_T + 1.5, 0, ZD]) rotate([0,90,0]) cylinder(d = 11.8, h = bt - HORN_FACE - HORN_T - 1.5);
}

module stock_spigot() color("Gold", 0.8) translate([0,0,ZEND]) difference() {
  union() {
    translate([0,0,-T[B_INS]]) cylinder(d = OD, h = T[B_INS] + 60);
    cylinder(d = T[B_FOD], h = T[B_FT]);
    for (a = WEDGE_ANGLES) rotate(a) hull() {
      translate([0,0,-T[B_GAP] - 0.01]) linear_extrude(0.01)
        polygon([[OD/2 - 0.4, -T[B_WW]/2 - 0.1], [OD/2 - 0.4, T[B_WW]/2 + 0.1], [OD/2 + T[B_WH], 0]]);
      translate([0,0,-T[B_GAP] - T[B_WL]]) linear_extrude(0.01) polygon([[OD/2 - 0.4, -0.2], [OD/2 - 0.4, 0.2], [OD/2, 0]]);
    }
  }
  translate([0,0,-T[B_INS] - 1]) cylinder(d = OD - 3.6, h = T[B_INS] + 62);
}

module hose_dummy() color("Silver", 0.45) translate([0,0,ZH0]) difference() {
  cylinder(d = OD + 2*HOSE_BARB_H + 1.5, h = HOSE_L + 40);
  translate([0,0,-1]) cylinder(d = OD + 2*HOSE_BARB_H - 0.5, h = HOSE_L + 42);
}

// ---------------- blank cover for a sensor pad without a sensor ----------------
// plate = board outline (sits in the recess), plug fills the sensor pocket down to the rim.
// Fixed like the board: two filament pins, glued / melted. Local frame = board frame (u = x from the
// pin edge, v = y), plate on z = 0. Print plate-down.
module dht_cover() difference() {
  union() {
    cube([DHT_PCB_L, DHT_PCB_W, DHT_PCB_T]);
    translate([DHT_S_U0 - DHT_CLR + FIT_D/2, DHT_PCB_W/2 - DHT_PH/2 + FIT_D/2, DHT_PCB_T - 0.01])
      cube([DHT_S_L + 2*DHT_CLR - FIT_D, DHT_PH - FIT_D, DHT_YB - DHT_Y0 + 0.01]);   // ends on the window rim
  }
  for (v = [-DHT_HOLE_V, DHT_HOLE_V]) translate([DHT_HOLE_U, DHT_PCB_W/2 + v, -1]) cylinder(d = DHT_HOLE_D, h = 5, $fn = 16);
}
// cover in place on the cartridge (for pictures): plate on the recess floor, plug pointing to -Y
module dht_cover_placed() color("Orange")
  multmatrix([[-1,0,0,DHT_PX],[0,0,-1,DHT_YB + DHT_PCB_T],[0,1,0,DHT_ZC - DHT_PCB_W/2],[0,0,0,1]]) dht_cover();

// moving parts at a given opening (0 = closed, 1 = open)
module moving(open = 0.4, ex = 0) {
  a = LEVER_CLOSED + open * (LEVER_OPEN - LEVER_CLOSED);     // lever angle
  color("Orange") translate([0,0,ZD]) rotate([-(a - LEVER_CLOSED),0,0]) plate();
  color("Silver") translate([LEVER_X1 + ex, 0, ZD]) rotate([-a,0,0]) shaft();
  color("White") translate([LEVER_X1 + ex*1.5, 0, ZD]) rotate([-a,0,0]) rotate([0,-90,0]) linear_extrude(HORN_T) horn_pocket_2d();
  color("Lime") translate([-PBOSS_OUT - 2 - ex, 0, ZD]) rotate([0,90,0]) cylinder(d = PIN_D, h = PBOSS_OUT + 2 - HUB_L/2 + PIN_DEPTH);
}

module assembly(ex = 0) {
  color("LightGreen") body();
  moving(0.4, ex);
  translate([ex*1.5, 0, 0]) sg90();
  if (OUTER == "socket") translate([0,0,ex]) stock_spigot();
  else translate([0,0,ex]) hose_dummy();
  translate([0, ex, 0]) dht_dummy();
}

// ---------------- print layouts ----------------
module body_print()  translate([0,0,ZEND]) rotate([180,0,0]) body();
module plate_print() translate([0,0,-PLATE_Z0]) plate();
module shaft_print() rotate([0,90,0]) shaft();          // horn face (x = 0) onto the bed


module dht_cover_print() dht_cover();

// ---------------- part selector (shared) ----------------
module show(part) {
  if (part == "assembly") assembly();
  else if (part == "exploded") assembly(40);
  else if (part == "section") intersection() { assembly(); translate([-250, 0, -50]) cube([500, 250, 300]); }
  else if (part == "dht_section") intersection() { assembly(); translate([0, -250, -50]) cube([250, 500, 300]); }
  else if (part == "assembly_cover") { color("LightGreen") body(); moving(0); sg90(); dht_cover_placed(); }
  else if (part == "cover_section") intersection() {
    union() { color("LightGreen") body(); moving(0); dht_cover_placed(); }
    translate([-250, -250, -50]) cube([500, 500, 50 + DHT_ZC]);
  }
  else if (part == "envelope") union() { body(); sg90(); dht_dummy(); }   // for clash checks
  else if (part == "body") body_print();
  else if (part == "plate") plate_print();
  else if (part == "shaft") shaft_print();
  else if (part == "dht_cover") dht_cover_print();
  else if (part == "print_all") {
    body_print();
    translate([HOUS_D/2 + PLATE_D/2 + 25, 0, 0]) plate_print();
    translate([0, HOUS_D/2 + 30, 0]) shaft_print();
    translate([HOUS_D/2 + 10, HOUS_D/2 + 10, 0]) dht_cover_print();
  }
}

echo(str("valve OD ", OD, " (", OUTER, "): overall ", ZEND + T[B_INS], " mm, protrudes ", ZEND,
         " mm from the box, max OD ", HOUS_D, ", hose zone from z=", OUTER == "hose" ? ZH0 : "-"));
