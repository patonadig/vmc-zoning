// ============================================================================
//  CABLE MANAGER on the lid (sketch rounds v25 / v26, chosen 2026-11-28: "shield")
//  Flex arms + snap cover copied from the user's "Cable management/Wire Manager"
//  (printed and OK), 3 mm taller, on a shield-shaped base: wide edge along the
//  lid's +Y edge (lobe cables), stem between the top cartridges into the ebox.
//  - Arms 2.2 x 6.2, 4 mm cable gaps between them, solid low posts at the corners.
//  - Cover: flat top + snap skirt all round (open at the ebox end), ribs under the head.
//  - Base fused to the lid through Ø3 holes (drilling template: sketches/v27).
//  - The stem end butts against the ebox +Y wall, which has a matching opening (box.scad CM_*).
//  - Top cartridges: twist them OUTWARDS when locking (the servo would swing into the shield).
//
//  cm_part = "base" | "cover" | "assembly" (on the lid) | "none"
//  Print: base floor down; cover top face down. No supports.
// ============================================================================
include <box.scad>
part = "none";                      // box.scad's own selector off
cm_part = "assembly";

CM_FLOOR = 2.2;
CM_DZ    = 3;                       // extra height over the example (arms 17 -> 20)
CM_ARM_W = 6.2;                     // arm width along the wall
CM_GAP   = 4.0;                     // cable gap between arms (example: 6.0)
CM_POST  = 3;                       // corner post length along each edge (right-angle corners)
CM_POST_H = 11.5 + CM_DZ;           // below the cover skirt
CM_HOLE_D = 3;
CM_FIT   = 0.3;                     // gap to the ebox wall at the stem end
CM_Y_TOP = 119.5;                   // head edge (lid edge 121.9)
CM_TOPZ  = ROOF_Z + LID_T;
CM_X0 = CM_STEM_X - CM_STEM_W/2;  CM_X1 = CM_STEM_X + CM_STEM_W/2;
CM_Y0 = EB_C[1] + EB_OUT[1]/2 + CM_FIT;   // stem end

// outline, counter-clockwise; edge 0 = stem end at the ebox (open)
CM_P = [[CM_X0, CM_Y0], [CM_X1, CM_Y0], [CM_X1, 58], [211, 87], [236, CM_Y_TOP], [93, CM_Y_TOP], [118, 87], [CM_X0, 58]];
CM_HEAD_Y = 58;
// fusing holes (kept 7+ mm from the walls, clear of the lid-screw bosses at x 80/168/256, y > 112.7)
CM_HOLES = [[CM_STEM_X, -36], [CM_STEM_X, 2], [CM_STEM_X, 40],
            [CM_STEM_X, 72], [140, 88], [189, 88], [113, 108], [216, 108], [CM_STEM_X, 105]];

// ---- profiles from the example (u = inwards from the outer face, z up), +CM_DZ above z 5
function lift(pts) = [for (p = pts) [p[0], p[1] > 5 ? p[1] + CM_DZ : p[1]]];
CM_ARM_2D = lift([[0, 0], [0, 11.8], [0.26, 12.26], [2.82, 14.82], [2.2, 15.44], [2.2, 17], [3.76, 17], [5.31, 15.43],
                  [5.52, 14.76], [5.28, 14.18], [2.82, 11.67], [2.3, 10.62], [2.2, 9.85], [2.2, 0]]);
CM_TOP_Z = 17.1 + CM_DZ;            // cover top underside
CM_COVER_T = 1.8;
// skirt inner face u(z): 45-ish chamfer, snap bump, then straight (outer face at u = 0)
function cm_skirt_ui(z0) = let(z = z0 - CM_DZ)
  z < 14.5 ? 0.44 + (z - 12.85) * 1.92 / 1.65 : z < 14.93 ? 2.36 + (z - 14.5) * 0.1 / 0.43 : z < 15.4 ? 2.46 - (z - 14.93) * 0.36 / 0.47 : 2.1;
CM_SKIRT_Z0 = 12.85 + CM_DZ;
CM_RIB = [1.6, 3];                  // cover ribs: width, depth
CM_RIB_IN = 7;                      // ribs this far inside the walls (clear of the arm knobs)

// ---- geometry helpers
function cm_turn(P, i) = let(a = P[(i - 1 + len(P)) % len(P)], b = P[i], c = P[(i + 1) % len(P)], e1 = b - a, e2 = c - b)
  atan2(e1[0]*e2[1] - e1[1]*e2[0], e1*e2);                         // > 0: convex corner (ccw outline)
function cm_keep(P, i) = let(t = cm_turn(P, i), inner = 180 - t)   // free length along each edge at a corner
  CM_POST + CM_GAP + (t > 0 && inner < 100 ? 6 / tan(inner / 2) : 0);

module cm_arm() rotate([90, 0, 0]) linear_extrude(CM_ARM_W, center = true) polygon(CM_ARM_2D);

module cm_walls(P) for (i = [1 : len(P) - 1]) let(a = P[i], j = (i + 1) % len(P), b = P[j], d = b - a, L = norm(d), ang = atan2(d[1], d[0]),
    ka = cm_keep(P, i), kb = cm_keep(P, j), n = floor((L - ka - kb + CM_GAP) / (CM_ARM_W + CM_GAP)),
    span = n * CM_ARM_W + (n - 1) * CM_GAP, t0 = ka + (L - ka - kb - span)/2) {
  if (n > 0) for (k = [0 : n - 1]) let(t = t0 + CM_ARM_W/2 + k * (CM_ARM_W + CM_GAP))
    translate([a[0] + d[0]/L*t, a[1] + d[1]/L*t, 0]) rotate(ang + 90) cm_arm();
  // corner posts, from each corner along this edge (inside = left)
  // (at a concave corner the post runs 2.2 past the corner so that the two posts overlap)
  for (e = [[a, ang, ka, cm_turn(P, i)], [b, ang + 180, kb, cm_turn(P, j)]]) let(x0 = e[3] < 0 ? -2.2 : 0)
    translate(e[0]) rotate(e[1]) translate([x0, e[1] == ang ? 0 : -2.2, 0]) cube([e[2] - CM_GAP - x0, 2.2, CM_POST_H]);
}

module cm_base() difference() {
  union() {
    linear_extrude(CM_FLOOR) polygon(CM_P);
    cm_walls(CM_P);
  }
  for (h = CM_HOLES) translate([h[0], h[1], -1]) cylinder(d = CM_HOLE_D, h = CM_FLOOR + 2, $fn = 24);
}

module cm_cover() {
  translate([0, 0, CM_TOP_Z]) linear_extrude(CM_COVER_T) offset(r = 0.6) offset(delta = -0.6) polygon(CM_P);
  difference() {
    union() {
      // snap skirt, built in 0.1 mm layers following the example's section
      for (z = [CM_SKIRT_Z0 : 0.1 : CM_TOP_Z - 0.05]) translate([0, 0, z]) linear_extrude(0.1 + 0.01)
        difference() { polygon(CM_P); offset(delta = -cm_skirt_ui(z + 0.05)) polygon(CM_P); }
      // ribs under the head
      translate([0, 0, CM_TOP_Z - CM_RIB[1]]) linear_extrude(CM_RIB[1] + 0.01) intersection() {
        offset(delta = -CM_RIB_IN) polygon(CM_P);
        translate([0, CM_HEAD_Y - 10]) union() {
          for (x = [CM_STEM_X - 50 : 25 : CM_STEM_X + 50]) translate([x - CM_RIB[0]/2, 0]) square([CM_RIB[0], 100]);
          for (y = [26, 46]) translate([0, y]) square([400, CM_RIB[0]]);
        }
      }
    }
    // open at the ebox end
    translate([CM_X0 - 1, CM_Y0 - 1, 0]) cube([CM_STEM_W + 2, 1 + 2.6, 400]);
  }
}

module cm_assembly(cover = true) translate([0, 0, CM_TOPZ]) {
  color("SandyBrown") cm_base();
  if (cover) color("Peru", 0.6) cm_cover();
}

if (cm_part == "base") translate([-CM_STEM_X, -CM_HEAD_Y, 0]) cm_base();
else if (cm_part == "cover") translate([-CM_STEM_X, CM_HEAD_Y, CM_TOP_Z + CM_COVER_T]) rotate([180, 0, 0]) cm_cover();
else if (cm_part == "assembly") cm_assembly();
echo(str("cable manager: holes ", CM_HOLES, "; stem x ", CM_X0, "..", CM_X1, ", y from ", CM_Y0));
