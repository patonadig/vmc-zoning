// ============================================================================
//  Cable routing clip: glued / fused onto the box, holds 1..3 flat cables.
//  Cable 1.2 x 3.8, lying flat (3.8 side on the base), stacked.
//  The cable goes in edge-on (1.2 side first) through the slit on top, then
//  turns flat inside the round bore, so it cannot fall out again.
//  Print: base down, no supports (teardrop bore, the slit removes its tip).
//
//  Export:  openscad -D N=1 -o stl/cable_clip_1.stl scad/cable_clip.scad  (N = 1, 2, 3)
// ============================================================================
include <vmc_params.scad>

N = 1;                 // cables per clip (1, 2 or 3)

CBL_T = 1.2;           // cable thickness
CBL_W = 3.8;           // cable width

BASE_D = 15;           // round base
BASE_T = 2;
HOLE_D = 3;            // fusing holes, through the base
HOLE_XY = [4.6, 2.6];  // 4 holes at (+-x, +-y); the cable runs along X

RING_L    = 4;         // ring length along the cable
RING_WALL = 1.6;       // 4 perimeters at 0.4
SLIT_W    = CBL_T + FIT_D;   // entry slit, cable edge-on

// round bore: the stack of N cables must turn inside it -> diagonal + clearance
function bore_d(n) = sqrt(pow(n * CBL_T, 2) + pow(CBL_W, 2)) + FIT_D;

module cable_clip(n = N) {
  ri = bore_d(n) / 2;
  ro = ri + RING_WALL;
  zc = BASE_T + ri;              // bore floor flush with the base top
  difference() {
    union() {
      cylinder(d = BASE_D, h = BASE_T, $fn = 72);
      // ring, filled down to the base (no overhang outside)
      rotate([0, 90, 0]) linear_extrude(height = RING_L, center = true)
        hull() {
          translate([-zc, 0]) circle(r = ro, $fn = 64);
          translate([-BASE_T - 0.01, -ro]) square([0.01, 2 * ro]);
        }
    }
    // teardrop bore (tip up), along X
    rotate([0, 90, 0]) linear_extrude(height = RING_L + 2, center = true)
      translate([-zc, 0]) hull() {
        circle(r = ri, $fn = 48);
        translate([-ri * sqrt(2), 0]) rotate(45) square(0.01, center = true);
      }
    // entry slit on top
    translate([-RING_L / 2 - 1, -SLIT_W / 2, zc]) cube([RING_L + 2, SLIT_W, ro + 1]);
    // fusing holes
    for (sx = [-1, 1], sy = [-1, 1])
      translate([sx * HOLE_XY[0], sy * HOLE_XY[1], -1]) cylinder(d = HOLE_D, h = BASE_T + 2, $fn = 32);
  }
}

cable_clip(N);
