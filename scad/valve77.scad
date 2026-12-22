// ============================================================================
//  VALVE CARTRIDGE 77  -  intermediate damper between the box and a STOCK spigot
//
//  box side  : copy of the stock spigot bayonet (fits the stock box AND our box)
//  middle    : butterfly damper driven by an SG90 (servo bracket integrated) + sensor pad
//  outer side: copy of the stock box hole -> the stock spigot (with hose) locks in
//
//  Parts (select with `part`):
//    "assembly" | "exploded" | "section" | "dht_section"
//    "body"      - cartridge body, PRINT ORIENTATION (socket end on the bed)
//    "plate"     - butterfly plate (flat side on the bed)
//    "shaft"     - drive shaft + horn lever (horn face on the bed)
//    "dht_cover" - blank cover for the sensor pad (plate on the bed)
//    "print_all" - everything on one bed
//
//  Assembly:
//    1. Drop the plate in through either end, hub along the two wall holes.
//    2. Push a 1.75 mm filament pin through the small hole (-X) into the hub;
//       trim flush and melt/glue the outer end.
//    3. Screw the single-arm horn onto the SG90, set the servo to the "closed"
//       angle, press the horn into the lever pocket.
//    4. Push the shaft through the big hole (+X) into the hub's D socket and
//       screw the SG90 tabs to the two posts (SG90 screws).
//    5. Sensor: glue two 1.75 filament pins into the pad holes, put the AM2302 board
//       sensor-first into the recess, melt the pin ends over the board, seal the edges.
//       No sensor: same with the blank cover (dht_cover).
// ============================================================================
include <vmc_params.scad>
T = STOCK77;
OUTER = "socket";
include <valve_core.scad>

part = "assembly";
show(part);
