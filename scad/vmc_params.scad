// ============================================================================
//  VMC zoning project - shared parameters
//  Units: mm.  All measured values of the stock Equation parts are kept as-is;
//  print tolerances are separate parameters (FIT_*) so they can be tuned from
//  the fit tests without touching the measurements.
// ============================================================================

// ---------------- print tolerances ----------------
FIT_D   = 0.35;   // diametral clearance for a printed OD into a printed/stock ID
FIT_AX  = 0.20;   // axial clearance where a lip is trapped between flange and wedge
FIT_SLOT = 0.30;  // extra width of a notch over the wedge that passes through it

// ---------------- the ONE screw used everywhere (user's 3 mm countersunk self-tapping screws) ----------------
// Changed 2026-11-13 from the 2.4 x 15 pan-head screws; holes from screw_test3 (2026-11-13).
// Rule (user): pilots are THROUGH holes - the screw tip never bottoms on a wall.
// Countersink diameter not measured yet. SG90s keep their own screws.
SCREW_D       = 3.0;    // thread OD
SCREW_L       = 7.5;    // length under the head (countersunk: from the surface)
SCREW_PILOT_D = 2.6;    // hole the screw cuts its thread into, printed VERTICAL (PLA test "28"; ABS prints holes larger -> 2.6, 2026-11-15)
SCREW_PILOT_H_D = 2.9;  // same, printed HORIZONTAL (PLA test "31"; ABS -> 2.9, 2026-11-15)
SCREW_CLR_D   = 3.4;    // hole the screw passes through freely (screw test: "34")
SCREW_CSK_D   = 6.0;    // countersink diameter at the surface (head diameter)  - OK (user, 2026-11-14)
SCREW_CSK_A   = 90;     // countersink included angle                            - OK (user, 2026-11-14)
SCREW_CSK_SINK = 0.2;   // head sits this much below the surface
SCREW_HEAD_D  = SCREW_CSK_D;   // head / driver clearance where a head sits in a pocket

// clearance hole + countersink; head surface at z = 0, material towards -z (thickness t)
module screw_csk_hole(t, fn = 24) {
  dep = (SCREW_CSK_D - SCREW_CLR_D) / 2 / tan(SCREW_CSK_A / 2);
  translate([0,0,-t - 1]) cylinder(d = SCREW_CLR_D, h = t + 2, $fn = fn);
  translate([0,0,-SCREW_CSK_SINK - dep]) cylinder(d1 = SCREW_CLR_D, d2 = SCREW_CSK_D, h = dep + 0.001, $fn = fn);
  translate([0,0,-SCREW_CSK_SINK]) cylinder(d = SCREW_CSK_D, h = SCREW_CSK_SINK + 1, $fn = fn);
}

// ---------------- bayonet table ----------------
// index constants
B_OD = 0;   // tube outer diameter
B_FOD = 1;  // flange outer diameter
B_FT = 2;   // flange thickness
B_GAP = 3;  // gap flange -> wedge end (= lip thickness of the mating hole)
B_WW = 4;   // wedge base width (tangential, triangular section)
B_WH = 5;   // wedge max radial height
B_WL = 6;   // wedge axial length (height ramps 0 -> WH towards the flange)
B_INS = 7;  // tube length below (behind) the flange
B_HD = 8;   // hole (lip) inner diameter
B_ND = 9;   // diameter over the notch bottoms
B_NW = 10;  // notch width
B_LIP = 11; // lip thickness of the hole

// Stock Equation 77 spigot + box hole (MEASURED 2026-11-10)
STOCK77 = [77.5, 83.2, 1.5, 2.0, 3.0, 1.8, 7.5, 12.5, 78.5, 81.5, 2.0, 2.0];

// Our own 124 kitchen bayonet (no stock counterpart) - same style, scaled
OWN124  = [124.0, 130.0, 1.5, 2.0, 3.0, 1.8, 7.5, 12.5, 125.0, 128.0, 2.0, 2.0];

// Our printed wedges: rib with a semicircular top, taller than stock (better grip)
WEDGE_H_EXTRA = 0.3;      // added to B_WH on OUR males (stock 1.8 -> 2.1)
WEDGE_W       = 2.2;      // rib width = diameter of the semicircular top (was 1.7, +30%)
WEDGE_LAND    = 1.5;      // full-section length behind the flat back face, before the ramp
WEDGE_SHIFT   = 0.3;      // our wedges moved this much towards the flange (stiffer lock, 2026-11-16)

// Lip cam on OUR printed holes: inner face ramps up from each notch edge
LIP_RAMP_H     = 0.5;     // extra lip thickness at the peaks
LIP_RAMP_ANGLE = 30;      // ramp length from the notch edge to the peak (deg)
LIP_DETENT     = 0.35;    // the resting pocket between the peaks is this much thinner
LIP_DETENT_EDGE = 4;      // angle over which it drops from the peak into the pocket (deg)

WEDGE_ANGLES = [45, 135, 225, 315];   // wedge positions in the LOCKED state
LOCK_TWIST   = 45;                    // insert through notches, then twist 45 deg (either way)

// ---------------- SG90 micro servo (nominal - please verify on yours) ----------------
SG_BODY_L   = 22.8;   // body length (along the tabs)
SG_BODY_W   = 12.2;   // body width
SG_BODY_H   = 22.7;   // body height (bottom to top of the case, without gear tower)
SG_TAB_L    = 32.2;   // overall length over the mounting tabs
SG_TAB_T    = 2.5;    // tab thickness
SG_HOLE_SP  = 27.8;   // mounting hole spacing (user-confirmed)
SG_HOLE_D   = 2.0;    // mounting hole diameter (screw ~M2 self-tapping)
SG_SHAFT_FROM_END = 6.0;   // output shaft centre to the near end of the body (user-confirmed)
SG_HORN_FACE_TO_TAB = 13.0; // installed horn's outer flat face -> top face of the tabs (user-confirmed)
SG_TAB_FROM_BOTTOM = 15.9;  // underside of the tabs above the body bottom

// SG90 single-arm horn pocket (the horn is screwed onto the servo; the pocket carries torque)
HORN_HUB_D  = 7.2;    // horn hub diameter at the arm side
HORN_TIP_D  = 4.2;    // arm tip width
HORN_LEN    = 14.0;   // hub centre -> centre of the arm tip radius (trim the horn if longer)
HORN_T      = 1.4;    // arm thickness (servo position is based on this)
HORN_POCKET_DEPTH = HORN_T + 1.0;   // pocket depth: +1 mm room for a taller horn (2026-11-15); servo position unchanged
HORN_POCKET_CLR   = 0.8;            // pocket outline oversize on diameter (was 0.3; the horn struggled to fit, 2026-11-15)

// ---------------- temperature / humidity sensor: AM2302/DHT22 red module (measured 2026-11-11) ----------------
// Board 39 x 23. The sensor faces the duct (in a pocket); the board lies in a shallow recess on a pad.
// The header is moved to the board's back side, so the cable leaves outwards.
// Board frame: u = along the 39 side from the PIN edge, v = across (0 = centre line).
DHT_PCB_L  = 39.0;
DHT_PCB_W  = 23.0;
DHT_PCB_T  = 1.6;
DHT_S_U0   = 11.5;    // sensor starts this far from the pin edge
DHT_S_U1   = 39.0;    // ... and runs to the far edge (body + mounting tab)
DHT_S_W    = 15.1;    // sensor width (assumed centred on the board)
DHT_S_H    = 8.0;     // sensor height above the board
DHT_HOLE_U = 2.5;     // the two pin-end holes: distance from the pin edge (ESTIMATED)
DHT_HOLE_V = 9.0;     // ... +/- from the centre line (18 apart)
DHT_HOLE3_U = DHT_HOLE_U + 31.5;   // 3rd hole (sensor tab), on the centre line -> over the pocket, not used
DHT_HOLE_D = 1.8;
// fit
DHT_CLR    = 0.5;     // around the sensor in its pocket
DHT_PCB_CLR = 0.3;    // around the board in its recess
DHT_RECESS = 1.0;     // board recess depth (the board stands 0.6 proud)
DHT_RELIEF = 2.5;     // depth of the relief for the header solder joints + SMD parts
DHT_RELIEF_W = 12;    // relief width (between the two screws)
DHT_RIM    = 2.0;     // the window into the duct is this much smaller than the pocket on each side
DHT_PIN_HOLE_D = 2.0; // hole for a glued 1.75 filament pin (through the board's 1.8 hole, melted over)
DHT_PIN_DEPTH  = 6;

// ---------------- kitchen hose end (valve124) ----------------
HOSE_L      = 50;     // hose zone length
HOSE_BARBS  = 4;      // number of barbs
HOSE_BARB_H = 1.0;    // radial barb height above the tube
HOSE_TIP_CH = 1.5;    // lead-in chamfer at the tip
