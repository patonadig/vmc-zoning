// ============================================================================
//  Bayonet joint compatible with the stock Equation VMC spigots
//  Frame: origin = box-side face of the flange, +Z away from the box,
//  the insertion tube goes to -Z.  Wedges shown in the LOCKED position.
// ============================================================================
include <vmc_params.scad>

// width of a triangular wedge at radial height dh above the tube surface
function wedge_w_at(t, dh) = t[B_WW] * (1 - dh / t[B_WH]);

// radial height of the lip edge above the tube surface
function lip_dh(t) = (t[B_HD] - t[B_OD]) / 2;

// ---- printed MALE bayonet (solid; caller subtracts the bore) ----
// Wedge = axial rib with a SEMICIRCULAR TOP (diameter WEDGE_W), height
// t[B_WH] + WEDGE_H_EXTRA. Flat back face towards the flange, full section for
// WEDGE_LAND, then the height ramps down to 0 at the tip.
function male_wh(t) = t[B_WH] + WEDGE_H_EXTRA;
function male_ww(t) = WEDGE_W;
module wedge_profile_2d(od, w, h) hull() {
  translate([od/2 - 0.4, -w/2]) square([0.01, w]);
  translate([od/2 + h - w/2, 0]) circle(d = w, $fn = 24);
}
module bayonet_male(t) {
  od  = t[B_OD];
  gap = t[B_GAP] + FIT_AX - WEDGE_SHIFT;           // lip t[B_GAP] + clearance, minus the stiffening shift
  translate([0,0,-t[B_INS]]) cylinder(d = od, h = t[B_INS] + 0.01);
  cylinder(d = t[B_FOD], h = t[B_FT]);
  for (a = WEDGE_ANGLES) rotate(a) {
    // flat back face at z = -gap, full section over the land
    translate([0,0,-gap - WEDGE_LAND]) linear_extrude(WEDGE_LAND) wedge_profile_2d(od, male_ww(t), male_wh(t));
    hull() {
      translate([0,0,-gap - WEDGE_LAND - 0.01]) linear_extrude(0.01) wedge_profile_2d(od, male_ww(t), male_wh(t));
      translate([0,0,-gap - t[B_WL]]) linear_extrude(0.01) polygon([[od/2 - 0.4, -0.2], [od/2 - 0.4, 0.2], [od/2 + 0.05, 0]]);
    }
  }
}

// ---- printed HOLE (2D) ----
// for = "stock" : receives STOCK spigots (and our male): notches widened for the
//                 stock wedge, which is wider than ours.
// for = "own"   : receives only our printed male (OWN124).
// our wedge (WEDGE_W) must pass every printed notch; stock holes must also pass the stock wedge
function hole_nw(t, f) = max(male_ww(t), f == "stock" ? wedge_w_at(t, lip_dh(t)) : 0) + FIT_SLOT;
// must clear the stock wedge (stock holes) and our taller wedge (all holes)
function hole_nd(t, f) = max(t[B_ND], t[B_OD] + 2*male_wh(t) + FIT_D,
                             f == "stock" ? t[B_OD] + 2*t[B_WH] + FIT_D : 0);
// lip thickness to print: a stock spigot clamps 2.0, our male clamps 2.0 + FIT_AX
function hole_lip(t, f) = f == "stock" ? t[B_LIP] - FIT_AX : t[B_LIP];

module bayonet_hole_2d(t, f = "stock") {
  circle(d = t[B_HD]);
  nw = hole_nw(t, f); nd = hole_nd(t, f);
  for (a = WEDGE_ANGLES) rotate(a - LOCK_TWIST)
    intersection() {
      translate([0, -nw/2]) square([nd/2 + 1, nw]);
      circle(d = nd);
    }
}

// ---- lip cam: ramp on the INNER face of a printed lip ----
// frame: lip inner face at z = 0, ramp grows towards +z, same angular frame as
// bayonet_hole_2d. Zero at each notch edge, LIP_RAMP_H after LIP_RAMP_ANGLE, flat between.
module ramp_sector(r0, r1, a0, a1, h0, h1, n = 16) {
  pts = [for (i = [0:n]) let(a = a0 + (a1 - a0)*i/n, h = max(0.01, h0 + (h1 - h0)*i/n))
           each [[r0*cos(a), r0*sin(a), 0], [r1*cos(a), r1*sin(a), 0],
                 [r1*cos(a), r1*sin(a), h], [r0*cos(a), r0*sin(a), h]]];
  faces = concat(
    [[0, 3, 2, 1]],
    [for (i = [0:n-1]) let(k = 4*i) each [
       [k+3, k+7, k+6, k+2],      // top
       [k+0, k+1, k+5, k+4],      // bottom
       [k+1, k+2, k+6, k+5],      // outer
       [k+0, k+4, k+7, k+3]]],    // inner
    [[4*n, 4*n+1, 4*n+2, 4*n+3]]);
  polyhedron(pts, faces);
}
// thickness profile between two notches: [angle from the first notch edge, extra thickness]
function lip_profile(span) = let(R = LIP_RAMP_ANGLE, E = LIP_DETENT_EDGE, H = LIP_RAMP_H, P = LIP_RAMP_H - LIP_DETENT)
  [[0, 0], [R, H], [R + E, P], [span - R - E, P], [span - R, H], [span, 0]];
module lip_ramp(t, f, r_out) {
  r0 = t[B_HD]/2;
  ha = asin((hole_nw(t, f)/2) / r0);              // half angle of a notch
  for (a = WEDGE_ANGLES) let(n0 = a - LOCK_TWIST + ha, span = 90 - 2*ha, pr = lip_profile(span))
    for (i = [0:len(pr) - 2])
      ramp_sector(r0, r_out, n0 + pr[i][0], n0 + pr[i+1][0], pr[i][1], pr[i+1][1],
                  pr[i][1] == pr[i+1][1] ? 4 : 16);
}

// diameter of the free space needed behind a lip for the wedges to turn
function wedge_space_d(t, f) = hole_nd(t, f) + 1.0;

// ---- anti-rotation screw tab on OUR flanges ----
LOCK_TAB_ANGLE = 150;     // in the locked frame (0 deg = +X)
LOCK_SCREW_D   = SCREW_CLR_D;     // clearance hole in the tab
LOCK_PILOT_D   = SCREW_PILOT_D;   // pilot hole in the box wall
function lock_screw_r(t) = t[B_OD]/2 + 6;
LOCK_TAB_D = SCREW_CSK_D + 3;    // tab end around the countersunk screw (was 8)

module lock_tab(t, th = 2.5) rotate(LOCK_TAB_ANGLE) difference() {
  union() {
    linear_extrude(th) hull() {
      translate([t[B_OD]/2 - 1, -5]) square([1, 10]);
      translate([lock_screw_r(t), 0]) circle(d = LOCK_TAB_D);
    }
    // 45 deg print support under the tab (towards +Z)
    hull() {
      translate([0,0,th - 0.01]) linear_extrude(0.01) hull() {
        translate([t[B_OD]/2 - 1, -5]) square([1, 10]);
        translate([lock_screw_r(t), 0]) circle(d = LOCK_TAB_D);
      }
      translate([t[B_OD]/2 - 1, -5, th + lock_screw_r(t) + 4 - t[B_OD]/2]) cube([0.5, 10, 0.01]);
    }
  }
  translate([lock_screw_r(t), 0, th]) screw_csk_hole(th);                              // countersunk from the head side
  translate([lock_screw_r(t), 0, th]) cylinder(d = SCREW_HEAD_D + 1, h = 50);           // screw head / driver access
}

module lock_pilot_2d(t, d = LOCK_PILOT_D) rotate(LOCK_TAB_ANGLE) translate([lock_screw_r(t), 0]) circle(d = d);
