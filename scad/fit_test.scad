// ============================================================================
//  FIT TESTS - print these first, tune FIT_* in vmc_params.scad if needed
//
//  "ring77"   : male bayonet (-> stock box) + stock-type socket (<- stock spigot)
//               Test 1: plug it into the STOCK box and twist-lock.
//               Test 2: plug a STOCK spigot into it and twist-lock.
//  "plate77"  : a piece of the NEW box wall with the 77 hole (recessed 1.8 mm lip)
//               Test 3: stock spigot AND ring77 must both lock into it.
//  "ring124"  : our kitchen male bayonet (short)
//  "plate124" : a piece of the NEW box wall with the 124 hole
//               Test 4: ring124 must lock into plate124.
//  "all77" / "all124" : both parts of a test on one bed
//
//  All parts are already in print orientation.
// ============================================================================
include <bayonet.scad>
include <vmc2_outline.scad>

part = "all77";
$fn = $preview ? 72 : 160;

WALL = 2.2;

// ---- ring77: same ends as the valve cartridge, no damper ----
module ring77() {
  T = STOCK77; od = T[B_OD]; bore = od - 2*WALL;
  cav = wedge_space_d(T, "stock"); hod = cav + 2*WALL;
  lip = hole_lip(T, "stock");
  zs = T[B_FT] + (T[B_FOD] - od)/2;
  zc = zs + (hod - od)/2;
  zend = zc + (T[B_INS] - lip + 1.0) + lip;
  translate([0,0,zend]) rotate([180,0,0]) difference() {           // socket end on the bed
    union() {
      bayonet_male(T);
      translate([0,0,T[B_FT]]) cylinder(d1 = T[B_FOD], d2 = od, h = (T[B_FOD] - od)/2);
      cylinder(d = od, h = zs);
      translate([0,0,zs]) cylinder(d1 = od, d2 = hod, h = zc - zs);
      translate([0,0,zc]) cylinder(d = hod, h = zend - zc);
    }
    // (lip cam added below, outside the difference)
    translate([0,0,-T[B_INS] - 1]) cylinder(d = bore, h = zs + T[B_INS] + 1.01);
    translate([0,0,zs]) cylinder(d1 = bore, d2 = cav, h = zc - zs + 0.01);
    translate([0,0,zc]) cylinder(d = cav, h = zend - lip - zc + 0.01);
    translate([0,0,zend - lip - 0.02]) linear_extrude(lip + 1) bayonet_hole_2d(T, "stock");
  }
  // lip cam on the inner face of the socket lip
  translate([0,0,zend]) rotate([180,0,0]) translate([0,0,zend - lip + 0.01]) mirror([0,0,1]) lip_ramp(T, "stock", cav/2 + 0.01);
}

// ---- piece of box wall with a bayonet hole (outer face on the bed) ----
BOX_WALL = 3.0;
module wall_plate(T, f, size) {
  wall_plate_raw(T, f, size);
  // lip cam on the inner face of the lip
  translate([0,0,hole_lip(T, f) - 0.01]) mirror([0,1,0]) lip_ramp(T, f, (wedge_space_d(T, f) + 2)/2 + 0.01);
}
module wall_plate_raw(T, f, size) difference() {
  translate([0,0,0]) linear_extrude(BOX_WALL) offset(r = 5) square(size - 10, center = true);
  // the plate's outer face is at z = 0 (outside = -Z), i.e. the male frame seen mirrored
  translate([0,0,-1]) linear_extrude(BOX_WALL + 2) mirror([0,1,0]) { bayonet_hole_2d(T, f); lock_pilot_2d(T); }
  // recess from the inside so the lip has the right thickness and the wedges can turn
  translate([0,0,hole_lip(T, f)]) cylinder(d = wedge_space_d(T, f) + 2, h = BOX_WALL);
}

// ---- ring124: our kitchen male, short ----
module ring124() {
  T = OWN124; od = T[B_OD]; bore = od - 2*2.4;
  h = 8;
  translate([0,0,h]) rotate([180,0,0]) difference() {               // tube end on the bed
    union() {
      bayonet_male(T);
      intersection() { lock_tab(T); translate([-200,-200,-50]) cube([400, 400, 50 + h]); }
      translate([0,0,T[B_FT]]) cylinder(d1 = T[B_FOD], d2 = od, h = (T[B_FOD] - od)/2);
      cylinder(d = od, h = h);
    }
    translate([0,0,-T[B_INS] - 1]) cylinder(d = bore, h = h + T[B_INS] + 2);
  }
}

// box-over-VMC fit: a short piece of the box sleeve + the STOP LEDGE, printed ledge-down.
// The VMC3 wall (same outline as VMC2) is 2 mm thick and its top edge butts against the ledge.
BOX_RING_H = 8;          // sleeve length in this test (the real box overlaps 14 mm)
BOX_LEDGE_T = 2.0;       // stop ledge thickness
BOX_LEDGE_W = 3.0;       // ledge width inwards from the VMC wall's outer face (wall is 2.0)
module box_ring() difference() {
  linear_extrude(BOX_LEDGE_T + BOX_RING_H) offset(r = FIT_D/2 + BOX_WALL) polygon(vmc2_wall_outer);
  // ledge opening
  translate([0,0,-1]) linear_extrude(BOX_LEDGE_T + 2) offset(r = -BOX_LEDGE_W) polygon(vmc2_wall_outer);
  // sleeve
  translate([0,0,BOX_LEDGE_T]) linear_extrude(BOX_RING_H + 1) offset(r = FIT_D/2) polygon(vmc2_wall_outer);
  // 0.8 mm lead-in chamfer at the open end
  translate([0,0,BOX_LEDGE_T + BOX_RING_H + 0.01]) hull() {
    linear_extrude(0.01) offset(r = FIT_D/2 + 0.8) polygon(vmc2_wall_outer);
    translate([0,0,-0.8]) linear_extrude(0.01) offset(r = FIT_D/2) polygon(vmc2_wall_outer);
  }
}

if (part == "ring77") ring77();
else if (part == "box_ring") box_ring();
else if (part == "plate77") wall_plate(STOCK77, "stock", 110);
else if (part == "ring124") ring124();
else if (part == "plate124") wall_plate(OWN124, "own", 160);
else if (part == "all77") { ring77(); translate([110, 0, 0]) wall_plate(STOCK77, "stock", 110); }
else if (part == "all124") { ring124(); translate([160, 0, 0]) wall_plate(OWN124, "own", 160); }
