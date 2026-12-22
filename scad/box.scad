// ============================================================================
//  BOX = FRAME + 2 PORT PANELS + LID  -  replaces the stock top cover, sits directly on the motor unit
//
//  Coordinates = VMC4 coordinates (mm) = VMC3.step mirrored (seen from above: lobes +Y, vent bottom right).
//  Since 2026-11-14 the motor interface is PART OF THE FRAME (no sleeve, no tape joint):
//    z 0 .. 18.8   motor band (from scad/vmc_interface_gen.py, lobe B corrected)
//    z 18.8 .. Z_T smooth transition to the box walls (same generator)
//    z Z_T .. ROOF straight 3 mm walls, outer face = the VMC rectangle (scad/vmc2_outline.scad)
//
//  frame : band + transition (Python) + walls, seats, holes (this file, part "frame_upper"),
//          fused by scad/build_frame.py -> stl/box_frame.stl.
//          The ±Y walls are open windows (open to the top) with a rebate + seat.
//          Printed UPRIGHT (motor face on the bed, like the interface test band), no supports.
//  panel : the ±Y walls, flat 3 mm plates carrying the ports (bayonet holes with
//          cam, recess, anti-rotation pilot). Printed outer face down, like fit_plate77.
//          Screwed into the frame seats, sealed with silicone.
//  lid   : roof with the two top ports, lip inside the walls, screwed through the walls.
//
//  All screws = the user's 3 x 7.5 mm countersunk self-tapping screws (SCREW_* in vmc_params.scad).
//
//  part = "frame_upper" (walls only, for build_frame.py) | "panel_lobe" (+Y) | "panel_kitchen" (-Y) | "lid"  (print orientation)
//         "ebox_tray" | "ebox_cover" | "ebox_hose_test" | "ebox_motor_test" | "brace"
//         "assembly" | "exploded"
// ============================================================================
include <bayonet.scad>
include <vmc2_outline.scad>

part = "assembly";
$fn = $preview ? 72 : 160;

// ---------------- motor interface (generated) ----------------
Z_T       = 39;          // top of the generated band + transition = start of the straight walls
                         // (keep = FRAME_Z_T in vmc_interface_gen.py)

// ---------------- box ----------------
BOX_WALL  = 3.0;
ROOF_Z    = 215;                 // top of the walls = underside of the lid roof (was 230 with the sleeve)
LID_T     = 3.0;
LID_LIP   = 14;                  // lid lip depth inside the walls
LID_LIP_T = 2.4;
LID_FIT   = 0.15;                // per side: 0.3 on diameter, tight
LID_SCREW_Z = ROOF_Z - LID_LIP/2;
LID_BOSS  = 6;                   // boss depth on the lip (inwards): 7.5 screw = wall 3.2 + 4.3 bite

module O(d = 0) offset(r = d) polygon(vmc2_wall_outer);   // VMC wall outer face, offset by d
BO = 0;                          // wall outer face = the VMC rectangle
BI = -BOX_WALL;                  // wall inner face offset

// straight walls (outer faces)
Y_POS = 121.91 + BO;   Y_NEG = -138.85 - BO;
X_POS = 288.25 + BO;   X_NEG = 46.27 - BO;

// ---------------- port panels ----------------
PANEL_T  = BOX_WALL;
PANEL_FIT = 0.15;                // per edge, panel in its rebate
XR0 = 58;  XR1 = 278;            // panel extents in x (straight wall: 59.6 .. 275.7)
ZP0 = Z_T + 1;                   // panel bottom edge, just above the transition (was 55)
SEAT_W = 6;                      // seat behind the panel edges
SEAT_T = 6;                      // seat thickness (inwards): panel 3 + 4.5 bite of the 7.5 screw
XW0 = XR0 + SEAT_W;  XW1 = XR1 - SEAT_W;
SEAT_TOP = ROOF_Z - LID_LIP - 1; // side seats stop below the lid lip

// ---------------- ports ----------------
// [ [x, y, z] on the outer face, face ("+Y" | "-Y" | "top"), bayonet table, hole type, rot (deg) ]
TOP_Y = 5;                       // top ports (was -20, -5, -2): towards +Y, room for the (bigger) electronics box
// rot turns the cartridge about its axis; side walls: 270 (+Y) / 90 (-Y) = servo up.
PORTS = [
  // all side ports 15 mm lower than before (2026-11-14: no sleeve, panels start at z 40)
  [[104, Y_POS,  83],  "+Y",  STOCK77, "stock", 270],
  [[168, Y_POS, 157],  "+Y",  STOCK77, "stock", 270],
  [[232, Y_POS,  83],  "+Y",  STOCK77, "stock", 270],
  // -Y (kitchen side, mirrored 2026-11-13; spread out 2026-11-14): 124 low-left, 77 high-right,
  // diagonally away from the vent exhaust (bottom right, z 0..17)
  [[232, Y_NEG, 156],  "-Y",  STOCK77, "stock", 270],   // servo down, sensor pad towards +X (rot 90 points the pad at the 124)
  [[127, Y_NEG, 108],  "-Y",  OWN124,  "own",   90],
  [[105, TOP_Y, ROOF_Z + LID_T], "top", STOCK77, "stock", 90],
  [[230, TOP_Y, ROOF_Z + LID_T], "top", STOCK77, "stock", 90],
];
function face_rot(f) = f == "top" ? [0,0,0] : f == "+Y" ? [-90,0,0] : [90,0,0];
module port_frame(p) translate(p[0]) rotate(face_rot(p[1])) rotate(p[4]) children();
function side_ports(f) = [for (p = PORTS) if (p[1] == f) p];
function port_r(p) = wedge_space_d(p[2], p[3])/2 + 1;     // recess radius behind the hole

// in the port frame: z = 0 outer face, wall towards -z
module port_cut(p, wall) {
  T = p[2]; f = p[3];
  lip = hole_lip(T, f);
  translate([0,0,-wall - 1]) linear_extrude(wall + 2) { bayonet_hole_2d(T, f); lock_pilot_2d(T); }
  // recess from the inside: lip thickness left at the hole, room for the wedges to turn
  translate([0,0,-wall - 1]) cylinder(r = port_r(p), h = wall - lip + 1);
}
module port_ramp(p) let(T = p[2], f = p[3])
  translate([0,0,-hole_lip(T, f) + 0.01]) mirror([0,0,1]) lip_ramp(T, f, port_r(p) + 0.05);   // overlaps the recess wall

// ---------------- screws ----------------
// lid screws: [x, y, wall normal]; on ±Y they pass through the panels
LID_SCREWS = [
  [80, Y_POS, "+Y"], [168, Y_POS, "+Y"], [256, Y_POS, "+Y"],
  [80, Y_NEG, "-Y"], [168, Y_NEG, "-Y"], [256, Y_NEG, "-Y"],
  [X_POS, -60, "+X"], [X_POS, 40, "+X"], [X_NEG, -60, "-X"], [X_NEG, 40, "-X"]];
function screw_rot(n) = n == "+Y" ? [-90,0,0] : n == "-Y" ? [90,0,0] : n == "+X" ? [0,90,0] : [0,-90,0];
module screw_frame(s) translate([s[0], s[1], LID_SCREW_Z]) rotate(screw_rot(s[2])) children();  // +z outwards

// panel screws [x, z]: sides + bottom, automatically kept clear of the port recesses
PANEL_SIDE_Z = [ZP0 + 20, ZP0 + 70, ZP0 + 120];
function clear_of_ports(f, x, z) = len([for (p = side_ports(f)) if (norm([x - p[0][0], z - p[0][2]]) < port_r(p) + 5) 1]) == 0;
function panel_screws(f) = concat(
  [for (x = [XR0 + SEAT_W/2, XR1 - SEAT_W/2], z = PANEL_SIDE_Z) if (clear_of_ports(f, x, z)) [x, z]],
  [for (x = [80 : 44 : 260]) if (clear_of_ports(f, x, ZP0 + SEAT_W/2)) [x, ZP0 + SEAT_W/2]],
  // bottom corners, only where a side screw at z 75 was dropped (mirrored kitchen panel)
  [for (x = [XR0 + SEAT_W/2, XR1 - SEAT_W/2]) if (!clear_of_ports(f, x, PANEL_SIDE_Z[0]) && clear_of_ports(f, x, ZP0 + SEAT_W/2)) [x, ZP0 + SEAT_W/2]]);
function side_y(s) = s > 0 ? Y_POS : Y_NEG;
function side_f(s) = s > 0 ? "+Y" : "-Y";
// along the wall normal through (x, z) on side s: +z of the children = outwards
module side_frame(s, x, z) translate([x, side_y(s), z]) rotate(screw_rot(side_f(s))) children();

// ================= FRAME =================
module walls_upper() translate([0,0,Z_T]) linear_extrude(ROOF_Z - Z_T) difference() { O(BO); O(BI); }
// seats behind the panel edges (world coordinates); 45 deg chamfer UNDER them (frame printed upright)
module seat_strip(s, x0, x1, z0, z1) let(yin = s > 0 ? Y_POS - PANEL_T : Y_NEG + PANEL_T)
  hull() {
    translate([x0, s > 0 ? yin - SEAT_T : yin, z0]) cube([x1 - x0, SEAT_T, z1 - z0]);
    translate([x0, s > 0 ? yin - 0.5 : yin, z0 - SEAT_T]) cube([x1 - x0, 0.5, z1 - z0 + SEAT_T]);
  }
// Side seats (2026-11-15): extended sideways into the rounded corner and clipped to the outer face,
// so each bar is FUSED to the corner wall over ~10 mm instead of touching it along one edge (the rebate
// removes the wall behind the bar; in the first print the bars came loose from the corners higher up).
SEAT_CORNER_X0 = X_NEG + BOX_WALL - 1;    // side-seat bars run out to the ±X walls' inner face (+1 mm overlap)
SEAT_CORNER_X1 = X_POS - BOX_WALL + 1;
module seats(s) {
  intersection() {
    union() {
      seat_strip(s, SEAT_CORNER_X0, XW0, ZP0, SEAT_TOP);   // side seats, filling the inside of the corners
      seat_strip(s, XW1, SEAT_CORNER_X1, ZP0, SEAT_TOP);
    }
    translate([0, 0, ZP0 - SEAT_T - 1]) linear_extrude(SEAT_TOP - ZP0 + SEAT_T + 2) O(BO - 0.01);
  }
  seat_strip(s, XR0, XR1, ZP0, ZP0 + SEAT_W);             // bottom seat
}
// ---- removable print ribs (2026-11-14): one vertical rib inside each tall ±X wall, at mid-length,
// standing on the PRINT BED (z 0) and growing with the wall up to the top. Joined to the wall only
// by a NECK one extrusion line wide (0.45) along the whole height -> the wall prints as a T-section and can't
// sway; afterwards snap / cut the ribs off along the neck. Fused in by build_frame.py (part "print_ribs").
RIB_Y = (Y_POS + Y_NEG) / 2;     // mid-length of the ±X walls
RIB_D = 15;  RIB_T = 2.4;        // rib body depth (inwards) and thickness
RIB_NECK = 0.45;                 // contact width to the wall: ONE extrusion line (2026-11-15; 0.8 = 2 lines was hard to remove)
RIB_NECK_L = 1.0;                // free neck length between the innermost wall face and the rib body
RIB_FACE = [49.27, 285.25];      // innermost wall face at RIB_Y (straight wall, x = X_NEG + 3 / X_POS - 3)
RIB_IN = 1.5;                    // neck goes this far into the wall / band (the band face is ~1 mm further out)
RIB_PAD = [RIB_D, 8, 0.6];       // small foot on the bed for adhesion
module print_ribs() for (sx = [-1, 1]) let(f = sx < 0 ? RIB_FACE[0] : RIB_FACE[1], d = -sx)   // d = inwards
  translate([f, RIB_Y, 0]) mirror([sx > 0 ? 1 : 0, 0, 0]) {
    translate([-RIB_IN, -RIB_NECK/2, 0]) cube([RIB_IN + RIB_NECK_L + 0.01, RIB_NECK, ROOF_Z]);      // neck
    translate([RIB_NECK_L, -RIB_T/2, 0]) cube([RIB_D, RIB_T, ROOF_Z]);                            // body
    translate([RIB_NECK_L, -RIB_PAD[1]/2, 0]) cube(RIB_PAD);                                      // foot
  }
module frame() frame_body();
module frame_body() difference() {
  union() {
    walls_upper();
    for (s = [-1, 1]) seats(s);
  }
  for (s = [-1, 1]) {
    // rebate (panel outline) and the window (open to the top)
    translate([XR0, s > 0 ? Y_POS - PANEL_T : Y_NEG - 1, ZP0]) cube([XR1 - XR0, PANEL_T + 1, 300]);
    translate([XW0, s > 0 ? Y_POS - PANEL_T - SEAT_T - 1 : Y_NEG - 1, ZP0 + SEAT_W]) cube([XW1 - XW0, PANEL_T + SEAT_T + 2, 300]);
    // keep the seats out of the port recesses
    for (p = side_ports(side_f(s))) port_frame(p) translate([0,0,-PANEL_T - SEAT_T - 1]) cylinder(r = port_r(p) + 0.5, h = SEAT_T + 1.01);
    // anti-rotation screw of each cartridge: pilot continues through the seat if it lands there
    for (p = side_ports(side_f(s))) port_frame(p) translate([0,0,-PANEL_T - SEAT_T - 1]) linear_extrude(SEAT_T + 1.01) lock_pilot_2d(p[2], SCREW_PILOT_H_D);   // horizontal in the frame print
    // panel screw pilots
    for (q = panel_screws(side_f(s))) side_frame(s, q[0], q[1]) translate([0,0,-PANEL_T - SEAT_T - 0.5]) cylinder(d = SCREW_PILOT_H_D, h = SEAT_T + 1, $fn = 16);   // horizontal in the frame print
  }
  // lid screws through the ±X walls
  for (sc = LID_SCREWS) if (sc[2] == "+X" || sc[2] == "-X")
    screw_frame(sc) screw_csk_hole(BOX_WALL);
}

// ================= PORT PANELS =================
module panel_raw(s) difference() {
  translate([XR0 + PANEL_FIT, s > 0 ? Y_POS - PANEL_T : Y_NEG, ZP0 + PANEL_FIT])
    cube([XR1 - XR0 - 2*PANEL_FIT, PANEL_T, ROOF_Z - ZP0 - PANEL_FIT]);
  for (p = side_ports(side_f(s))) port_frame(p) port_cut(p, PANEL_T);
  for (q = panel_screws(side_f(s))) side_frame(s, q[0], q[1]) screw_csk_hole(PANEL_T);
  for (sc = LID_SCREWS) if (sc[2] == side_f(s))
    screw_frame(sc) screw_csk_hole(PANEL_T);
}
module panel(s) {
  panel_raw(s);
  for (p = side_ports(side_f(s))) port_frame(p) port_ramp(p);
}

// ================= LID =================
module lid_raw() difference() {
  union() {
    translate([0,0,ROOF_Z]) linear_extrude(LID_T) O(BO);
    translate([0,0,ROOF_Z - LID_LIP]) linear_extrude(LID_LIP + 0.01) difference() { O(BI - LID_FIT); O(BI - LID_FIT - LID_LIP_T); }
    // screw bosses on the lip
    intersection() {
      translate([0,0,ROOF_Z - LID_LIP]) linear_extrude(LID_LIP + 0.01) O(BI - LID_FIT);
      for (s = LID_SCREWS) screw_frame(s) translate([-5, -LID_LIP/2, -(BO - BI) - LID_BOSS]) cube([10, LID_LIP, LID_BOSS]);
    }
  }
  for (p = PORTS) if (p[1] == "top") port_frame(p) port_cut(p, LID_T);
  ebox_lid_holes();
  for (s = LID_SCREWS) screw_frame(s) translate([0,0,-(BO - BI) - LID_BOSS - 1]) cylinder(d = SCREW_PILOT_H_D, h = LID_BOSS + 2, $fn = 16);   // horizontal in the lid print, through the boss
}
module lid() {
  lid_raw();
  for (p = PORTS) if (p[1] == "top") port_frame(p) port_ramp(p);
}


// ================= ELECTRONICS BOX (on the lid, -Y side; redesigned 2026-11-24, sketches/v20..v24) =================
// Along +X: corrugated mains conduit (through the -X end wall, clamped between tray and cover) | TXL 025-05S PSU
// (terminals towards the conduit) | ESP32 relay board on the carrier PCB (relay end towards the PSU, antenna at +X).
// Tray screwed to the lid from INSIDE the box (4 screws up through the lid into the corner bosses), cover screwed from
// the top into the same bosses. Boards on posts with pins, clamped by tubes hanging from the cover: no PCB screws.
EB_WALL  = 2.4;  EB_FLOOR = 2.4;  EB_COVER_T = 2.4;
EB_IN    = [224, 78];              // inside
EB_H     = 36;                     // inside height, floor to cover
EB_OUT = [EB_IN[0] + 2*EB_WALL, EB_IN[1] + 2*EB_WALL];
EB_C   = [(X_NEG + X_POS)/2, Y_NEG + 5 + EB_OUT[1]/2];  // centred on the lid, 5 mm in from its -Y edge
EB_Z0  = ROOF_Z + LID_T;                               // tray floor sits on the roof
EB_X0 = EB_C[0] - EB_IN[0]/2;  EB_X1 = EB_C[0] + EB_IN[0]/2;   // inner faces
EB_Y0 = EB_C[1] - EB_IN[1]/2;  EB_Y1 = EB_C[1] + EB_IN[1]/2;
EB_BOSS_D = 8;  EB_BOSS_IN = [5.5, 4];                 // corner bosses (5.5: screw heads clear the lid-screw bosses under the lid)
function eb_boss_xy() = [for (i = [-1, 1], j = [-1, 1]) [EB_C[0] + i*(EB_IN[0]/2 - EB_BOSS_IN[0]), EB_C[1] + j*(EB_IN[1]/2 - EB_BOSS_IN[1])]];
module eb_rect(sz, r = 3) offset(r) offset(-r) square(sz, center = true);

// ---- conduit clamp. Measured 2026-11-24: OD 20, ridges 2.5 long; grooves OD 16, 1.5 long -> pitch 4.0, depth 2.0
EB_HOSE_D  = 20.4;                 // bore = conduit OD + 0.4
EB_HOSE_L  = 25;                   // length held inside
EB_HOSE_RIBS = 3;                  // locking rings
EB_HOSE_PITCH = 4.0;               // = ridge pitch
EB_HOSE_RIB = [1.0, 1.8];          // ring width (groove 1.5), height: ring ID 16.8 over the �16 groove
EB_HOSE_Y  = EB_Y1 - 22;           // axis
EB_HOSE_Z  = 13.5;                 // axis above the floor
EB_HOSE_BW = 25.6;                 // width of the clamp blocks
EB_SPLIT   = 0.3;                  // gap between the two clamp halves (so that the cover squeezes)
// motor cable
EB_MOT_D = 6.1;  EB_MOT_L = 11;  EB_MOT_BW = 11;  EB_MOT_CH = 0.5;   // bore, sleeve length incl. wall (10 of contact between the chamfers), sleeve width
EB_MOT_Y = EB_Y0 + 20;  EB_MOT_Z = 8;   // hole in the -X end wall, z above the floor

// ---- PSU Traco TXL 025-05S: case 79 x 51 x 28.5 + 14 terminal block (bottom 6 above the floor)
PSU = [79, 51, 28.5];  PSU_TB = 14;
PSU_X = EB_X0 + EB_HOSE_L + 11.5 + PSU_TB;             // case start
PSU_Y = EB_Y0 + 8;
PSU_FIT = 0.4;  PSU_WT = 2;  PSU_WH = 10;              // locating walls
PSU_PAD_D = 6;  PSU_PAD_GAP = 0.5;                     // cover pads (foam strip)

// ---- carrier (KiCad VMC_Esp_Carrier) + ESP32 relay board 80 x 45
ESP = [80, 45, 1.6];  ESP_HOLE_IN = 3;
EB_END = 6.5;                                          // ESP antenna end to the +X wall
PCB_Z = 5;  PCB_T = 1.6;  ESP_GAP = 6;
ESP_Z = PCB_Z + PCB_T + ESP_GAP;                       // underside of the ESP board above the floor
ESP_X1 = EB_X1 - EB_END;  ESP_X0 = ESP_X1 - ESP[0];
CAR_X = ESP_X1 - ESP_HOLE_IN - 33;                     // x of the carrier holes (33 to the antenna-side ESP holes, 41 to the others)
function kc(kx, ky) = [CAR_X + (ky - 90), EB_C[1] + (kx - 160.435)];   // KiCad -> world (servos at -Y, sensors at +Y)
ESP_Y = kc(160.27, 90)[1];                             // centred between the two 20-pin connectors
CAR_EDGE = [[122.41, 86.71], [198.52, 86.6], [198.52, 121.92], [173.32, 121.92], [171.56, 119.05], [148.84, 119.05], [146.84, 121.95], [122.35, 121.99]];
CAR_HOLES = [kc(130, 90), kc(190, 90)];                // Ø3.0
CAR_RESTS = [[kc(124.9, 120.6), -1], [kc(196, 120.6), 1]];   // free edge: plain rests, tied to the long walls
ESP_HOLES_R = [for (d = [-19.5, 19.5]) [ESP_X0 + ESP_HOLE_IN, ESP_Y + d]];   // relay end: posts with pins
ESP_HOLES_A = [for (d = [-19.5, 19.5]) [ESP_X1 - ESP_HOLE_IN, ESP_Y + d]];   // antenna end: D rests (1 mm from the carrier edge)
CAR_PIN_D = 2.6;  ESP_PIN_D = 2.2;                     // Ø3 holes; ESP loose: its position is set by the 2 x 20-pin connectors
PIN_TIP = 1;                                           // pin above the board
CLAMP_D = [6, 5];  CLAMP_GAP = 0.3;                    // cover tubes: carrier, ESP

// ---- cable slots at the top of the walls, closed by the cover. 3-wire = servo / sensor cable (flat, ~3.8 x 1.3)
EB_NOTCH   = [4.4, 2.0];           // width, depth
EB_NOTCH_P = 7;                    // pitch
EB_N_POS   = 0;                    // +Y wall: none since v27, the cables come in through the cable manager opening
EB_N_NEG   = 4;                    // -Y wall (kitchen side), beside the ESP32 relay end
function eb_notch_x(s) = s > 0 ? (EB_N_POS > 0 ? [for (i = [0 : EB_N_POS - 1]) ESP_X0 + 34 - i*EB_NOTCH_P] : [])
                                : (EB_N_NEG > 0 ? [for (i = [0 : EB_N_NEG - 1]) ESP_X0 + 13 + i*EB_NOTCH_P] : []);
// ---- opening in the +Y wall for the cable manager stem (scad/cable_manager.scad, v27)
CM_STEM_X = 164.5;  CM_STEM_W = 24;            // stem centre / outer width, between the top cartridges (gap x 148.7 .. 180)
CM_OPEN = [CM_STEM_W - 2*2.2, 15.6];            // = stem inside width; height above the ebox floor
// ---- side vents next to the PSU: two rows of small slots on both long walls
EB_VENT = [2, 5];  EB_VENT_N = 8;  EB_VENT_P = 6.5;  EB_VENT_Z = [12, 26];
// ---- fences keeping the cable slack away from the mains end of the ESP32 board
EB_FENCE = [2, 24];                // thickness, height
EB_TIE = [[EB_X0 + 18, EB_MOT_Y], [PSU_X + 66, EB_Y1 - 8], [ESP_X0 + 24, EB_Y0 + 7]];   // zip-tie anchors: motor cable, 2 slack bays

module eb_hose_bore(x0, x1, rings = true) translate([0, EB_HOSE_Y, EB_FLOOR + EB_HOSE_Z]) rotate([0, 90, 0]) difference() {
  translate([0, 0, x0]) cylinder(d = EB_HOSE_D, h = x1 - x0, $fn = 96);
  if (rings) for (i = [0 : EB_HOSE_RIBS - 1]) translate([0, 0, EB_X0 + EB_HOSE_L - 4 - i*EB_HOSE_PITCH]) difference() {
    cylinder(d = EB_HOSE_D + 2, h = EB_HOSE_RIB[0], $fn = 96);
    translate([0, 0, -1]) cylinder(d = EB_HOSE_D - 2*EB_HOSE_RIB[1], h = EB_HOSE_RIB[0] + 2, $fn = 96);
  }
}
module eb_fence(x, y, lx, ly) translate([x, y, EB_FLOOR - 0.5]) cube([lx, ly, EB_FENCE[1] + 0.5]);
module eb_boss_2d(b, g = 0) {      // boss joined to its corner
  sx = sign(b[0] - EB_C[0]);  sy = sign(b[1] - EB_C[1]);
  translate(b) circle(d = EB_BOSS_D + 2*g, $fn = 48);
  translate([sx > 0 ? b[0] - g : b[0] - EB_BOSS_IN[0] - g, sy > 0 ? b[1] - g : b[1] - EB_BOSS_IN[1] - g]) square([EB_BOSS_IN[0] + 2*g, EB_BOSS_IN[1] + 2*g]);
}

module ebox_tray() translate([0,0,EB_Z0]) difference() {
  union() {
    translate(EB_C) linear_extrude(EB_FLOOR + EB_H) difference() { eb_rect(EB_OUT); eb_rect(EB_IN, 1); }
    translate(EB_C) linear_extrude(EB_FLOOR) eb_rect(EB_OUT);
    linear_extrude(EB_FLOOR + EB_H) for (b = eb_boss_xy()) intersection() { eb_boss_2d(b); translate(EB_C) eb_rect([EB_OUT[0] - 1, EB_OUT[1] - 1]); }
    // conduit clamp, lower half
    translate([EB_X0 - 0.5, EB_HOSE_Y - EB_HOSE_BW/2, EB_FLOOR - 0.5]) cube([EB_HOSE_L + 0.5, EB_HOSE_BW, EB_HOSE_Z + 0.5]);
    // motor cable sleeve
    translate([EB_X0 - 0.5, EB_MOT_Y, 0]) {
      translate([0, -EB_MOT_BW/2, EB_FLOOR - 0.5]) cube([EB_MOT_L - EB_WALL + 0.5, EB_MOT_BW, EB_MOT_Z + 0.5]);
      translate([0, 0, EB_FLOOR + EB_MOT_Z]) rotate([0, 90, 0]) cylinder(d = EB_MOT_BW, h = EB_MOT_L - EB_WALL + 0.5, $fn = 64);
    }
    // PSU locating walls (corners open, terminal end: one stop on the Vout side only)
    for (y = [PSU_Y - PSU_FIT - PSU_WT, PSU_Y + PSU[1] + PSU_FIT]) translate([PSU_X + 8, y, EB_FLOOR - 0.5]) cube([55, PSU_WT, PSU_WH + 0.5]);
    translate([PSU_X + PSU[0] + PSU_FIT, PSU_Y + 8, EB_FLOOR - 0.5]) cube([PSU_WT, 35, PSU_WH + 0.5]);
    translate([PSU_X - PSU_FIT - PSU_WT, PSU_Y - PSU_FIT, EB_FLOOR - 0.5]) cube([PSU_WT, 8, PSU_WH + 0.5]);
    // carrier: 2 posts with pins + 2 rests
    for (h = CAR_HOLES) translate(h) {
      cylinder(d = 5, h = EB_FLOOR + PCB_Z, $fn = 32);
      cylinder(d = CAR_PIN_D, h = EB_FLOOR + PCB_Z + PCB_T + PIN_TIP, $fn = 24);
    }
    for (r = CAR_RESTS) {
      translate(r[0]) cylinder(d = 2.6, h = EB_FLOOR + PCB_Z, $fn = 24);
      translate([r[0][0] - 1.3, r[1] > 0 ? r[0][1] : EB_Y0 - 0.5, 0]) cube([2.6, r[1] > 0 ? EB_Y1 + 0.5 - r[0][1] : r[0][1] - EB_Y0 + 0.5, EB_FLOOR + PCB_Z]);
    }
    // ESP32 board
    for (h = ESP_HOLES_R) translate(h) {
      cylinder(d = 5, h = EB_FLOOR + ESP_Z, $fn = 32);
      cylinder(d = ESP_PIN_D, h = EB_FLOOR + ESP_Z + ESP[2] + PIN_TIP, $fn = 24);
    }
    for (h = ESP_HOLES_A) translate([CAR_X + 32.4, h[1] - 3, 0]) cube([ESP_X1 + 1 - (CAR_X + 32.4), 6, EB_FLOOR + ESP_Z]);
    // fences
    eb_fence(ESP_X0 - 2, ESP_Y + ESP[1]/2 + 1, CAR_X - 5 - ESP_X0 + 2, EB_FENCE[0]);
    eb_fence(ESP_X0 + 6, ESP_Y - ESP[1]/2 - 1 - EB_FENCE[0], CAR_X - 5 - ESP_X0 - 6, EB_FENCE[0]);
    eb_fence(ESP_X0 + 6, EB_Y0 - 0.5, EB_FENCE[0], ESP_Y - ESP[1]/2 - 1 - EB_Y0 + 0.5);
    // zip-tie anchors (tie passes along Y through the tunnel)
    for (a = EB_TIE) translate([a[0] - 4, a[1] - 3.5, EB_FLOOR - 0.5]) cube([8, 7, 5]);
  }
  for (a = EB_TIE) translate([a[0] - 2, a[1] - 5, EB_FLOOR + 0.6]) cube([4, 10, 2]);
  for (b = eb_boss_xy()) translate(b)
    translate([0,0,-1]) cylinder(d = SCREW_PILOT_D, h = EB_FLOOR + EB_H + 2, $fn = 16);   // through: screw from below + screw from the cover
  // conduit: bore + slot above it in the end wall (closed by the cover's tongue)
  eb_hose_bore(EB_X0 - EB_WALL - 1, EB_X0 + EB_HOSE_L + 1);
  translate([EB_X0 - EB_WALL - 1, EB_HOSE_Y - EB_HOSE_D/2, EB_FLOOR + EB_HOSE_Z]) cube([EB_WALL + 1, EB_HOSE_D, EB_H]);
  // motor cable
  translate([EB_X0 - EB_WALL - 1, EB_MOT_Y, EB_FLOOR + EB_MOT_Z]) rotate([0, 90, 0]) {
    cylinder(d = EB_MOT_D, h = EB_MOT_L + 2, $fn = 64);
    cylinder(d1 = EB_MOT_D + 2*EB_MOT_CH + 2, d2 = EB_MOT_D, h = EB_MOT_CH + 1, $fn = 64);
    translate([0, 0, 1 + EB_MOT_L - EB_MOT_CH]) cylinder(d1 = EB_MOT_D, d2 = EB_MOT_D + 2*EB_MOT_CH + 2, h = EB_MOT_CH + 1, $fn = 64);
  }
  // vents
  for (i = [0 : EB_VENT_N - 1], z = EB_VENT_Z, y = [EB_Y0 - EB_WALL - 1, EB_Y1 - 0.5]) let(x = PSU_X + 6 + i*EB_VENT_P)
    if (y < EB_C[1] || abs(x + EB_VENT[0]/2 - CM_STEM_X) > CM_OPEN[0]/2 + EB_VENT[0] + 2)   // not next to the cable opening
      translate([x, y, EB_FLOOR + z]) cube([EB_VENT[0], EB_WALL + 1.5, EB_VENT[1]]);
  // cable manager opening
  translate([CM_STEM_X - CM_OPEN[0]/2, EB_Y1 - 1, EB_FLOOR]) cube([CM_OPEN[0], EB_WALL + 2, CM_OPEN[1]]);
  translate([0,0,EB_FLOOR + EB_H]) eb_notches(0);
}
// slot cutters (z = 0 at the top of the walls)
module eb_notches(grow = 0) for (s = [1, -1], x = eb_notch_x(s))
  translate([x - EB_NOTCH[0]/2 - grow, EB_C[1] + s*EB_IN[1]/2 - (s > 0 ? 2.2 : EB_WALL + 1), -EB_NOTCH[1]]) cube([EB_NOTCH[0] + 2*grow, EB_WALL + 3.2, EB_NOTCH[1] + 1]);

module eb_tube(p, d, z, pin) translate([p[0], p[1], z - EB_H]) difference() {   // z = its lower end above the floor
  cylinder(d = d, h = EB_H - z + 0.5, $fn = 32);
  if (pin > 0) translate([0,0,-1]) cylinder(d = pin + 0.7, h = 1 + PIN_TIP + 1.5, $fn = 24);
}
module ebox_cover() translate([0,0,EB_Z0 + EB_FLOOR + EB_H]) difference() {
  union() {
    translate(EB_C) linear_extrude(EB_COVER_T) eb_rect(EB_OUT);
    // locating lip inside the walls, cut at the bosses, the slots and the conduit
    translate([0,0,-4]) linear_extrude(4.01) difference() {
      translate(EB_C) difference() { eb_rect([EB_IN[0] - 0.4, EB_IN[1] - 0.4], 1); eb_rect([EB_IN[0] - 3.6, EB_IN[1] - 3.6], 1); }
      for (b = eb_boss_xy()) eb_boss_2d(b, 0.6);
      for (s = [1, -1]) let(xs = eb_notch_x(s)) if (len(xs) > 0) translate([min(xs) - 3, s > 0 ? EB_Y1 - 3 : EB_Y0 - 1]) square([max(xs) - min(xs) + 6, 4]);   // no slivers between the slots
      translate([EB_X0 - 1, EB_HOSE_Y - EB_HOSE_D/2 - 2]) square([6, EB_HOSE_D + 4]);
    }
    // conduit clamp, upper half + tongue filling the slot in the end wall
    difference() {
      union() {
        translate([EB_X0 + 0.2, EB_HOSE_Y - EB_HOSE_BW/2, EB_HOSE_Z - EB_H + EB_SPLIT]) cube([EB_HOSE_L - 0.2, EB_HOSE_BW, EB_H - EB_HOSE_Z - EB_SPLIT + 0.5]);
        translate([EB_X0 - EB_WALL, EB_HOSE_Y - EB_HOSE_D/2 + 0.2, EB_HOSE_Z - EB_H + EB_SPLIT]) cube([EB_WALL + 1, EB_HOSE_D - 0.4, EB_H - EB_HOSE_Z - EB_SPLIT + 0.5]);
      }
      translate([0, 0, -EB_FLOOR - EB_H]) eb_hose_bore(EB_X0 - EB_WALL - 1, EB_X0 + EB_HOSE_L + 1);
    }
    // PSU hold-down pads (glue a thin foam strip on them)
    for (x = [8, PSU[0] - 8], y = [5, PSU[1] - 5]) eb_tube([PSU_X + x, PSU_Y + y], PSU_PAD_D, PSU[2] + PSU_PAD_GAP, 0);
    // board clamps
    for (h = CAR_HOLES)   eb_tube(h, CLAMP_D[0], PCB_Z + PCB_T + CLAMP_GAP, CAR_PIN_D);
    for (h = ESP_HOLES_R) eb_tube(h, CLAMP_D[1], ESP_Z + ESP[2] + CLAMP_GAP, ESP_PIN_D);
    for (h = ESP_HOLES_A) eb_tube(h, CLAMP_D[1], ESP_Z + ESP[2] + CLAMP_GAP, 0);
  }
  for (b = eb_boss_xy()) translate(concat(b, EB_COVER_T)) screw_csk_hole(EB_COVER_T);
}
// holes in the lid under the tray (existing lid: sketches/v24/lid_drilling_template_A4.pdf)
module ebox_lid_holes() for (b = eb_boss_xy()) translate([b[0], b[1], ROOF_Z]) mirror([0,0,1]) screw_csk_hole(LID_T);   // head on the underside

// contents (not printed)
module pcb_dummy() translate([0, 0, EB_Z0 + EB_FLOOR]) {
  color("DarkGreen") translate([0, 0, PCB_Z]) linear_extrude(PCB_T) difference() {
    polygon([for (p = CAR_EDGE) kc(p[0], p[1])]);
    for (h = CAR_HOLES) translate(h) circle(d = 3, $fn = 24);
  }
  for (kx = [130.35, 185.23]) color("Gold") translate(concat(kc(kx - 1.27, 94), PCB_Z + PCB_T)) cube([27, 7.62, 17]);   // servo / sensor plugs
  color("RoyalBlue") translate([0, 0, ESP_Z]) linear_extrude(ESP[2]) difference() {
    translate([ESP_X0, ESP_Y - ESP[1]/2]) square([ESP[0], ESP[1]]);
    for (h = concat(ESP_HOLES_R, ESP_HOLES_A)) translate(h) circle(d = 3, $fn = 24);
  }
  color("SteelBlue") translate([ESP_X0 + 6.5, ESP_Y - ESP[1]/2 + 1, ESP_Z + ESP[2]]) cube([ESP[0] - 13, ESP[1] - 2, PCB_Z - 3 + 27 - ESP_Z - ESP[2]]);   // 27 mm stack incl. solder tips
  color("Silver") translate([PSU_X, PSU_Y, 0]) cube(PSU);
  color("DimGray") translate([PSU_X - PSU_TB, PSU_Y + 10, 6]) cube([PSU_TB, 41, 14.5]);
}
// short test print of the conduit clamp: lower + upper half
module eb_hose_zone() translate([EB_X0 - EB_WALL - 1, EB_HOSE_Y - 13.9, EB_Z0 - 1]) cube([EB_WALL + EB_HOSE_L + 2, 27.8, 60]);
module ebox_hose_test() {
  translate([-EB_X0, -EB_HOSE_Y, -EB_Z0]) intersection() { ebox_tray(); eb_hose_zone(); }
  translate([-EB_X0 + 40, EB_HOSE_Y, EB_Z0 + EB_FLOOR + EB_H + EB_COVER_T]) rotate([180, 0, 0]) intersection() { ebox_cover(); eb_hose_zone(); }
}
// short test print of the motor cable sleeve
module ebox_motor_test() translate([-EB_X0, -EB_MOT_Y, -EB_Z0]) intersection() {
  ebox_tray();
  translate([EB_X0 - EB_WALL - 1, EB_MOT_Y - 8, EB_Z0 - 1]) cube([EB_MOT_L + 2, 16, 19]);
}

// ================= HANDLING BRACE (removable) =================
// Ladder across the top of the frame, screwed into the 4 lid-screw holes of the ±X walls with the
// same screws; keeps the tall ±X walls straight until the panels and the lid are fitted. Printed flat.
BR_W = 10;  BR_T = 8;            // bar width / height
BR_BLOCK = [8, 14, 12];          // end block at each screw: x (screw bite) , y, z
BR_FIT = 0.3;                    // clearance to the wall inner faces, per side
function br_ys() = [for (sc = LID_SCREWS) if (sc[2] == "+X") sc[1]];
module brace() let(x0 = X_NEG + BOX_WALL + BR_FIT, x1 = X_POS - BOX_WALL - BR_FIT, ys = br_ys(),
                   z0 = LID_SCREW_Z - BR_BLOCK[2]/2) difference() {
  union() {
    for (y = ys) translate([x0, y - BR_W/2, z0]) cube([x1 - x0, BR_W, BR_T]);                      // cross bars
    for (x = [x0 + RIB_D + 2, x1 - RIB_D - 2 - BR_W])                                               // side bars, inboard of the wall ribs
      translate([x, min(ys), z0]) cube([BR_W, max(ys) - min(ys), BR_T]);
    for (y = ys, x = [x0, x1 - BR_BLOCK[0]]) translate([x, y - BR_BLOCK[1]/2, z0]) cube(BR_BLOCK); // end blocks
  }
  for (sc = LID_SCREWS) if (sc[2] == "+X" || sc[2] == "-X")
    screw_frame(sc) translate([0,0,-BOX_WALL - BR_FIT - BR_BLOCK[0] - 1]) cylinder(d = SCREW_PILOT_H_D, h = BR_BLOCK[0] + 2, $fn = 16);
}

// ================= print layouts =================
module frame_print() frame();                                                              // upright (walls only; full frame = build_frame.py)
module panel_print(s) let(c = [(XR0 + XR1)/2, (ZP0 + ROOF_Z)/2])                           // outer face on the bed
  if (s > 0) rotate([-90,0,0]) translate([-c[0], -Y_POS, -c[1]]) panel(1);
  else rotate([90,0,0]) translate([-c[0], -Y_NEG, -c[1]]) panel(-1);
module lid_print() translate([0,0,ROOF_Z + LID_T]) rotate([180,0,0]) lid();                // roof on the bed
module brace_print() translate([-(X_NEG + X_POS)/2, 0, -(LID_SCREW_Z - BR_BLOCK[2]/2)]) brace();   // flat
module ebox_tray_print() translate([-EB_C[0], -EB_C[1], -EB_Z0]) ebox_tray();                  // floor on the bed
module ebox_cover_print() translate([-EB_C[0], EB_C[1], EB_Z0 + EB_FLOOR + EB_H + EB_COVER_T]) rotate([180,0,0]) ebox_cover();   // top face on the bed

if (part == "frame_upper" || part == "frame") frame_print();
else if (part == "panel_lobe") panel_print(1);
else if (part == "panel_kitchen") panel_print(-1);
else if (part == "lid") lid_print();
else if (part == "ebox_tray") ebox_tray_print();
else if (part == "ebox_cover") ebox_cover_print();
else if (part == "ebox_hose_test") ebox_hose_test();
else if (part == "ebox_motor_test") ebox_motor_test();
else if (part == "brace") brace_print();
else if (part == "print_ribs") print_ribs();
else if (part == "assembly") { color("Gainsboro") frame(); color("SkyBlue") { panel(1); panel(-1); } color("Silver") lid(); color("DimGray") ebox_tray(); pcb_dummy(); color("SlateGray", 0.6) ebox_cover(); }
else if (part == "exploded") {
  color("Gainsboro") frame();
  color("SkyBlue") { translate([0, 60, 30]) panel(1); translate([0, -60, 30]) panel(-1); }
  color("Silver") translate([0, 0, 100]) lid();
  translate([0, 0, 130]) { color("DimGray") ebox_tray(); pcb_dummy(); }
  color("SlateGray") translate([0, 0, 170]) ebox_cover();
}

echo(str("screw bite: lid ", BO - BI + LID_BOSS, " / ", SCREW_L, ", panel ", PANEL_T + SEAT_T, " / ", SCREW_L));
echo(str("box: outer ", X_POS - X_NEG, " x ", Y_POS - Y_NEG, " x ", ROOF_Z + LID_T, " mm (from the motor face); panel ",
         XR1 - XR0, " x ", ROOF_Z - ZP0, "; panel screws lobe ", panel_screws("+Y"), ", kitchen ", panel_screws("-Y")));
echo(str("ebox: outer ", EB_OUT, " x ", EB_FLOOR + EB_H + EB_COVER_T, " at ", EB_C, "; y ", EB_C[1] - EB_OUT[1]/2, " .. ", EB_C[1] + EB_OUT[1]/2,
         "; holes ", eb_boss_xy()));
