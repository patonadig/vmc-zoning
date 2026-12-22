# VMC zoning box: requirements and design spec

Status: 2026-11-10, concept agreed and valve cartridge (77) and fit tests designed.
Folders (reorganised 2026-11-14):
- **Complete system view:** `scad/assembly.scad` (F5). It shows the frame, panels, lid, ebox, PCB and all 7 locked cartridges. Views: assembled, exploded, section_x/y, no_lid, brace.
- `scad/`: the parametric sources (`.scad`, `vmc_interface_gen.py`, `build_frame.py`) and `vmc2_outline.scad`, the measured VMC outline that box.scad, fit_test.scad and the generator include.
- `stl/`: current print files. `stl/Test/`: fit tests, screw test and the interface test band. `stl/Test/obsolete/`: retired tests (`fit_box_ring`, `screw_test24`).
- `sketches/v18`, `sketches/v19`: current sketch rounds. `sketches/models/`: cartridge assembly and envelope STLs (asm77/124 re-exported 2026-11-14; env77/124 from v12) used by the sketches and clash checks. `sketches/obsolete/`: v1–v17, concept.scad, vmc_outline.scad.
- `renders/obsolete/`: early valve and fit renders (2026-11-10/11, older than the screw change).
- `VMC Interface/`: the stock motor-unit models (VMC3, the mirrored VMC4, measurements). `VMC Interface/Obsolete/`: VMC2.

## 1. Goal

Replace the top cover of an Equation simple-flux VMC with a printed box that has
6 × Ø77 + 1 × Ø124 (kitchen) extract ports, each with a butterfly damper driven by
an SG90 servo (one per port). Minimum flow is enforced in firmware (no mechanical stop).

## 2. Interfaces

| Interface | Definition |
|---|---|
| VMC body | `VMC Interface/VMC3.step` (2026-11-11; VMC2 is obsolete), printed by the user. Ends in a rounded-rectangle 2 mm wall, **z 35–50**, 242 × 261 mm. The outline is identical to VMC2 (`scad/vmc2_outline.scad`); VMC3 is just 20 mm lower. **VMC3 is modelled mirrored** (user mirrors it in the slicer). The corrected file is `VMC Interface/VMC4_mirrored.step` / `vmc4_mirrored.stl` (2026-11-13), mirrored about x = 167.26 by `mirror_vmc.py`, so the top outline is unchanged. It also fixes VMC3's inside-out upper solid. The 2 bodies overlap at z 17–18.9; OpenSCAD can't union them, a slicer can. **Rebuilt interface** (2026-11-13): `scad/vmc_interface_gen.py` (Python: numpy + shapely + manifold3d) → `stl/Test/vmc_interface.stl` and `stl/Test/vmc_interface_testband.stl` (z 0–22).
  - **Input:** `VMC Interface/vmc4_measured.json`.
  - **Lobe B** moved 1 mm left and 1 mm down; centre (244.52, 73.0) → (243.52, 72.0), r 43. It is re-trimmed against the top arc and the right waist arc.
  - **Profile copied from VMC4** (d = distance outwards from the inner face R):
    - skirt z 0–11.8: inner face d 4.0→3.16, outer d 6.0→5.0 at z 13.8;
    - shelf at z 11.8;
    - r 3 fillet up to a 2 mm wall;
    - tabs (z 0–4) and the vent cut-out (x 172–285, tapered) as measured.
  - **Transition** z 18.8–35: smooth, tangent at both ends (`RAMP` 0.15), wall ≥ 2 mm measured square to the surface. Max overhang 62° (printed upright) at the two top cusps; over 45° on 16% of the outline. VMC3 had about 58°.
  - **Volume:** 120 cm³ vs VMC4 117 cm³.
  - **Status:** test band printed, fits OK (2026-11-14). |
| New box → motor unit | **Since 2026-11-14 the interface is part of the box frame** (no sleeve, no tape). The motor band is the rebuilt VMC4 (lobe B corrected; test band fits OK). Until 2026-11-13 there was a sleeve over VMC3 with a 14 mm overlap and a stop ledge (`box_ring` test). |
| Stock Ø77 spigots | Bayonet (measured below). Hoses stay on the stock spigots. |
| Kitchen Ø124 | No stock removable spigot. Our own spigot + damper with the same bayonet style; the hose goes directly on it. |

### Stock Ø77 bayonet (measured)

| | value |
|---|---|
| Tube OD / wall | 77.5 / 1.8 |
| Flange OD / thickness | 83.2 / 1.5 |
| Tube length behind flange | 12.5 |
| Wedges | 4, axial ribs, triangular section, 3 wide at the base, 7.5 long, radial height ramps 0 → 1.8 towards the flange, ending 2.0 from the flange |
| Box hole | ID 78.5, diameter over notches 81.5, 4 notches 2 wide, lip 2.0 |
| Locking | insert through the notches, twist ~45° either way, no clicks |

### Changes on OUR printed parts (after the first fit test, 2026-11-11)

- **Our wedges** (updated 2026-11-11, 2nd test): a rib with a semicircular top, 2.2 wide (`WEDGE_W`, about the
  stock wedge's width at the lip, so a slight squeeze through the stock 2.0 notches), 2.1 high (stock + 0.3,
  `WEDGE_H_EXTRA`). It has a **flat back face** (towards the flange) and full section for 1.5 mm (`WEDGE_LAND`)
  before ramping down to the tip. The notches in our holes are 2.5 wide. Since 2026-11-16 the wedges sit 0.3
  closer to the flange (`WEDGE_SHIFT`): flange-to-wedge gap 2.0 + 0.2 − 0.3 = 1.9, for a stiffer joint.
- **Lip cam with detent on our holes:** the lip's inner face rises from 0 at the notch edge to +0.5 at 30°
  (`LIP_RAMP_H`, `LIP_RAMP_ANGLE`), drops by 0.35 over 4° (`LIP_DETENT`, `LIP_DETENT_EDGE`) into a resting pocket
  at +0.15 up to 60°, then mirrors back down to the next notch. Used on the test plate, the cartridge socket and
  (later) the box holes.
- **Box ring fit test (2026-11-12): fits OK** on the printed VMC3, so the sleeve fit (0.35 on diameter) is confirmed.
- **3rd fit test (2026-11-11): passed.** ring77 in plate77 fits very well, and so does a stock spigot in plate77. ring77 in the stock box works fairly well.
  The 124 test is skipped (same tolerances).
- **Shaft 2nd print:** +0.5 was 0.15 too thick, so `SHAFT_COMP` became 0.35. **3rd print fits perfectly** (PLA).
- **ABS (2026-11-15):** the shaft was tight in the plate hub, so `SHAFT_COMP` is now 0.20 (diameter −0.15). Horn pocket: 1 mm deeper (`HORN_POCKET_DEPTH` = 2.4, room for a taller horn, servo position unchanged) and 0.5 wider on diameter (`HORN_POCKET_CLR` 0.3 → 0.8). The lever outline grows with it. The pocket now opens at the arm tip (~1.5 mm), because the lever reach is limited by `LEVER_R`.
- **1st damper print (2026-11-11):** about 45° of free play between the shaft and the plate. The shaft printed at Ø4.75
  (5.0 modelled), and the holes at 5.4. Fix: the shaft is now modelled 0.5 larger (`SHAFT_COMP`), so it should print at about 5.25.

### Own Ø124 bayonet

Tube 124, flange 130, hole 125, over notches 128, otherwise as above.

## 3. Parts

1. **Valve cartridge 77** (×6), `scad/valve77.scad`: an adapter.
   Box side = copy of the stock spigot bayonet, so it fits the stock box *and* the new box.
   Middle = butterfly damper + SG90 bracket.
   Outer side = copy of the stock box hole, so the stock spigot with its hose locks in.
2. **Kitchen spigot 124** (×1), `scad/valve124.scad`, designed 2026-11-11:
   - Own 124 bayonet with an anti-rotation screw tab.
   - The same damper, SG90 bracket and sensor pad as the 77.
   - 50 mm hose zone with 4 sawtooth barbs (+1.0 radial) and a 1.5 mm lead-in chamfer.
   - 110 mm overall, protrudes 97 mm. Printed hose tip down, no supports.
   - When open, its plate reaches about 50 mm into the box behind the port; the 77 plate reaches about 24 mm.
   - Both bodies come from `scad/valve_core.scad` (`T` + `OUTER` = "socket" | "hose").
2b. **Sensor blank cover**, `stl/dht_cover.stl`: a board-shaped plate plus a plug that fills the sensor pocket down to the window rim. Fixed with the same 2 filament pins.
3. **Box = frame + 2 port panels**, `scad/box.scad` (option A, chosen 2026-11-11):
   - **Outer:** 242 × 261 mm. The outer face is the VMC rectangle, 3 mm walls. Height 218 mm from the motor face to the top of the lid (was 233).
   - **Frame** (`stl/box_frame.stl`, printed upright, no supports):
     - ONE part: motor band z 0–18.8, plus a smooth transition z 18.8–39 (max overhang 57°), plus straight walls to z 215;
     - built by `python scad/build_frame.py`: `vmc_interface_gen.py` mode "frame" + box.scad part "frame_upper", fused with manifold3d;
     - printed UPRIGHT on the motor face, no supports. Panel seats have a 45° chamfer underneath; below z 39 the OpenSCAD part is clipped to the inside of the transition's outer face (it used to poke out as a fin between the lobes);
     - the STLs re-imported into the sketch files give "mesh not closed" errors only in an OpenSCAD F6 render. All print STLs have 0 open edges (checked).
     - corners and the plain ±X walls;
     - ±Y windows open to the top, with a 3 mm rebate and a 6 × 6 mm seat, panel bottom at z 40 (was 55). The seats are cut back around the port recesses.
     - The side seat bars run sideways into the rounded corners, which fuses them to the corner wall over ~10 mm (2026-11-15). In the first print they touched the corner along one edge only and came loose higher up.
   - **Port panels** (`stl/box_panel_lobe.stl` +Y, `stl/box_panel_kitchen.stl` −Y):
     - 220 × 175 × 3 mm, printed outer face down like fit_plate77;
     - screwed into the seats (7 / 9 screws, placed clear of the ports) and sealed with silicone.
   - Ports (x, z), 2026-11-14:
     - +Y: 77 at (104, 83), (168, 157), (232, 83).
     - −Y: kitchen 124 at (127, 108), low-left. 77 at (232, 156), high-right, rot 270 (servo down, sensor pad towards +X). They sit diagonally away from the vent exhaust (bottom right, z 0–17).
     - Gaps: 8.9 mm on −Y (flange to flange at the wall); recesses ≥ 3 mm inside the panel edges.
     - Panel screws: 7 lobe side, 8 kitchen side (side screws at ZP0 + 20 / 70 / 120).
   - Wall-port servos point up, except the −Y 77. Lobe-side neighbours are 5–7 mm apart (checked). All cartridges are modelled LOCKED (45° twist from the insertion notches, `LOCK_TWIST`).
4. **Lid** (`stl/box_lid.stl`, roof down): 3 mm roof, 14 mm lip (0.3 on diameter).
   - 10 screws through the frame/panel walls into the lip bosses.
   - Two 77 ports at (105, 5) and (230, 5), servos towards +Y; moved from y −20 to give the electronics box room (17 mm to the top hoses). Roof underside at z 215.
4e. **Removable print ribs** (in `box_frame.stl`, `print_ribs()` in box.scad, fused by build_frame.py):
   - one per ±X wall at mid-length (y ≈ −8.5), body 15 × 2.4 mm on a 15 × 8 × 0.6 foot;
   - stands on the PRINT BED inside the motor opening and grows with the wall up to z 215;
   - joined to the wall/band only by a 0.45 mm neck (ONE extrusion line; 0.8 = 2 lines was hard to remove in the first print, 2026-11-15), from z 11.8 up, so the tall walls print as a T-section. The slicer must keep thin walls (Arachne / "detect thin walls");
   - snap or cut off along the neck after printing. They replaced the permanent ribs and the V ties.
4d. **Handling brace** (`stl/box_brace.stl`, printed flat): a ladder across the frame top, screwed into the 4 lid-screw holes of the ±X walls. It keeps the tall walls straight until the panels and the lid are fitted, then comes out.
4b. **Screws:** ONE type everywhere. Since 2026-11-13 these are the user's **3 mm countersunk self-tappers, 7.5 mm under the head** (they replace the 2.4 × 15 pan heads).
   - **Holes** (screw_test3, 2026-11-13): pilot 2.8 vertical / 3.1 horizontal, clearance 3.4 (PLA). **ABS (2026-11-15):** holes print larger, so the pilots are now **2.6 vertical / 2.9 horizontal**. Clearance unchanged. Countersink Ø6.0 at 90° (confirmed OK by the user 2026-11-14), head sunk 0.2.
   - **Rule:** pilots are always THROUGH holes, so the tip comes out the back and never bottoms on a wall.
     - Lid bosses: drilled right through.
     - Ebox corner bosses: one pilot over the full height, used by the screw from below and the cover screw.
   - **Bite:** 4.5 mm in every joint:
     - panel 3 + seat 6;
     - frame/panel wall 3.2 + lid lip and boss (boss 6);
     - ebox floor boss from below through the lid, and from the cover.
   - **Anti-rotation tabs:** 2.5 thick, countersunk, tab end Ø9. The screw passes the 3 mm panel/lid wall and shows 2 mm inside.
   - **Used for:** lid, panels, anti-rotation tabs and the ebox. The SG90s keep their own screws.
   - **Test:** `scad/screw_test.scad` with `SCREW_SET` = 3 (or 2.4 for the old test).
4c. **Electronics box** (redesigned 2026-11-24, sketches v20-v24), on the lid's −Y side, centre (167.3, −92.5). `ebox_*` in `scad/box.scad`. Prototype, not yet printed.
   - **Size:** outer 228.8 × 82.8 × 40.8; inside 224 × 78 × 36. Centred on the lid in x, 5 mm in from its −Y edge, 12.3 mm to the top ports.
   - **Along +X:** conduit (25 mm held) | 11.5 wiring | TXL 025-05S PSU (14 terminals + 79 case, terminals towards the conduit) | 8 | ESP32 relay board 80 × 45 on the carrier (relay end towards the PSU, antenna at +X) | 6.5.
   - **PSU:** 10 mm locating walls (0.4 per side), 4 cover pads 0.5 above it (foam strip). Mains to the relay board and 5 V run along the 8 mm −Y gap.
   - **Boards:** 27 mm stack including solder tips. Carrier 5 mm above the floor, 2 pins Ø2.6 + 2 rests. ESP board 6 mm above the carrier; holes 33 / 41 from the carrier holes, 39 across; 2 posts with Ø2.2 pins (relay end), 2 D rests (antenna end). Clamped by 6 tubes from the cover.
   - **Conduit:** corrugated, measured OD 20, ridges 2.5 long, grooves OD 16 × 1.5 long (pitch 4.0). Clamped between tray and cover: bore Ø20.4, 3 rings 1.0 wide, ID 16.8 (`EB_HOSE_*`). Test: `stl/Test/ebox_hose_test.stl`.
   - **Cables (v27):** the 10 +Y slots are replaced by one opening 19.6 × 15.6 at x 164.5 for the cable manager stem (`CM_*`); vents next to it dropped. Previously: 10 slots (4.4 × 2.0) on +Y, 4 on −Y, next to PSU / ESP32, with slack bays and 24 mm fences towards the relay end. Motor cable (Ø6): Ø6.1 sleeve in the −X wall, 11 long (10 of contact); test part `ebox_motor_test`. Conduit clamp test printed OK (user, 2026-11-24). 3 zip-tie anchors.
   - **Vents:** 2 rows of 8 slots (2 × 5) on both long walls.
   - **Fixing:** 4 corner bosses at x 60.76 / 273.76, y −127.45 / −57.45 (clear of the lid-screw bosses). The existing lid is drilled with `sketches/v24/lid_drilling_template_A4.pdf`; seal the 4 old holes.
   - **Print:** tray floor down; cover top face down. No supports.
4f. **Cable manager** (`scad/cable_manager.scad`, sketches v25–v27, 2026-11-28): `stl/cable_manager_base.stl` + `stl/cable_manager_cover.stl`.
   - Flex arms and snap cover copied from the user's `Cable management/Wire Manager` (printed, OK), 3 mm taller: base 20 high, cover top at 21.9.
   - Shield shape: 143 wide along the lid's +Y edge (y 119.5), slanting to a 24 wide stem at x 164.5 between the top cartridges, ending 0.3 from the ebox +Y wall.
   - Arms 2.2 × 6.2 with 4 mm cable gaps on every wall except the stem end; solid corner posts (14.5 high, longer at the acute corners); ribs under the cover's head.
   - Fixed by fusing through 9 × Ø3 holes; lid drilled with `sketches/v27/lid_drilling_template_A4.pdf` (holes clear of the +Y lid-screw bosses).
   - Top cartridges must be twisted OUTWARDS when locking (inwards, the servo swings into the shield). Locked, they are ≥ 4.3 mm from the base.
   - Print: base floor down, cover top down, no supports.
4g. **Motor junction box** (`scad/jbox.scad`, sketches v28–v30, 2026-11-29): `stl/jbox_base.stl` + `stl/jbox_cover.stl`, test `stl/Test/jbox_test.stl`. Not yet printed.
   - **Where:** taped with double-sided tape to the side of the VMC motor (not on the VMC drawings). Plain flat back.
   - **Size:** outer 85 × 50 × 30 (50 is the limit). ABS.
   - **Split:** clamshell, base and cover meet at z 15 = the axis of every hole. With the cover off, the conduit, both cables and the Wagos lift out. A 1.2 × 2 lip on the base locates the cover.
   - **Conduit** (−X end): the same clamp as the ebox (bore Ø20.4, rings ID 16.8 × 1.0), 3 rings, 15 held, axis y −3. The bore halves are offset 0.15 each, so the closed bore is 0.3 lower than it is wide (squeeze, as EB_SPLIT).
   - **Cables** (+X end): Ø7.0 at y −16 and Ø6.2 at y −5 (measured), bore = OD, through a 6 mm wall with 2 light ribs (0.8 wide, ID = OD − 0.5) and 0.5 chamfers. Lowest cable edge 11.5 above the back (user: ≥ 10, assert `JB_BACK_MIN`).
   - **Wagos:** 3 × WAGO 221-413 (18.8 × 8.4 × 18.6), lying flat with the levers up, in a U round a central wiring court (24.4 between B and C). A sits mid-length on the −Y wall, openings +Y; B at the conduit end, openings +X; C at the cable end, openings −X. Each cable's three cores run within ~8 mm of the same length. 3 mm frames with 2 friction bumps each (0.1 interference); one rib per Wago under the cover presses on the closed lever (0.2 gap).
   - **Screws:** 3 × the one screw: (8, ±18.5) either side of the conduit, (80.5, 14) at the cable end. Head pockets Ø6.4 from the cover top, countersink 3 above the split → 4.5 bite in the base; pilots Ø2.6 through the floor (covered by the tape).
   - **Print:** base floor down, cover top down, no supports. The test part is both ends of base and cover, to be screwed together to check the conduit and cable grip.
5. **Fit tests**, `scad/fit_test.scad`: `ring77`, `plate77`, `ring124`, `plate124`, `box_ring` (obsolete since the interface is merged). STLs in `stl/Test/`. Interface test band: `stl/Test/vmc_interface_testband.stl`, fits OK.

## 4. Damper (valve77)

- Plate Ø72.1 (0.5 radial clearance in a Ø73.1 bore), 2.4 mm, flat-bottom printable, Ø10 hub.
- Hinge: 1.75 mm filament pin on −X (Ø2.15 in the wall, Ø1.85 tight in the hub).
- Drive: printed Ø5 D-shaft on +X through a Ø5.4 boss, into a D socket in the hub.
  The arm on the shaft has a pocket for the SG90 single-arm horn.
- SG90 screwed to two posts with 45° print gussets. Servo body along Y, shaft along X.
- Arm range: −10° (closed) to +80° (open) from +Z towards +Y. The arm clears both posts.
- Overall 55.7 mm; protrudes 43.2 mm from the box; housing OD 86.9.
- Print: body socket-end down, no supports; plate flat; shaft horn-face down.

### Sensor chamber (updated 2026-11-11, measured board)

- **Board:** red AM2302/DHT22 module, 39 × 23. Two Ø1.8 holes at the pin end, 18 apart; the 3rd hole is on the sensor tab, 31.5 further along. The sensor is 8 high and starts 11.5 from the pin edge. The header is moved to the back side.
- **Position:** +Y (90° from the shaft, on the servo's long side), on the room side of the damper. The board's long side is tangential, pin edge towards the servo (+X).
- **Pad:** the board lies in a 1.0 deep recess (0.3 clearance) on a flat pad. A 2.5 deep relief sits under the header joints and SMD parts. The sensor goes in a pocket (0.5 clearance), face 0.3 above a 2 mm rim around the window into the duct.
- **Fixing:** 2 × Ø2.0 holes, 6 mm deep, at the pin-end holes (2.5 mm from the pin edge). 1.75 filament pins are glued in, passed through the board's 1.8 holes, and melted over. The sensor-tab end is hot-glued, then sealed by the user.
- **Parameters:** `DHT_*` in `vmc_params.scad`.

## 5. Print tolerances (`scad/vmc_params.scad`)

| Parameter | Value | Meaning |
|---|---|---|
| `FIT_D` | 0.35 | diametral clearance for a printed OD into an ID |
| `FIT_AX` | 0.20 | axial clearance around a trapped lip |
| `FIT_SLOT` | 0.30 | notch width over the wedge passing through it |
| `WEDGE_H_EXTRA` | 0.30 | extra height of our wedges over stock |
| `WEDGE_W` / `WEDGE_LAND` | 2.2 / 1.5 | width of our wedges / flat-back land length |
| `WEDGE_SHIFT` | 0.30 | our wedges moved towards the flange (stiffer lock) |
| `LIP_RAMP_H` / `LIP_RAMP_ANGLE` | 0.5 / 30° | lip cam peak on our holes |
| `LIP_DETENT` / `LIP_DETENT_EDGE` | 0.35 / 4° | resting pocket between the peaks |

Measured stock values are never changed. Only the `FIT_*` values are tuned from the fit tests.

## 6. Open points

- SG90: horn face → tab top 13.0, hole spacing 27.8, shaft → near body end 6.0 (user-confirmed).
- Horn: trimmed to 14 mm from the hub centre to the tip centre (agreed).
- Electronics box: conduit clamp to be measured and tested; slack storage to be judged on the prototype.
- Material: PLA prototype, ABS later.

## 7. Controller and firmware (2026-11-21)

- **Board:** ESP32-WROOM-32E N4 (4 MB) on the carrier PCB (`Controller/PCB project/VMC_Esp_Carrier`). Servos on 5 V; AM2302 on 3V3 (pull-ups on the sensor boards).
- **Pins** (servo / AM2302 data):

| Zone | Port | Servo | DHT |
|---|---|---|---|
| Workshop | +Y lobe, x 232 | 23 | 32 |
| Toilet | +Y lobe, x 168 | 22 | 33 |
| KidsBathroom | +Y lobe, x 104 | 21 | 25 |
| Corridor | top, x 230 | 19 | 26 |
| MainBathroom | top, x 105 | 18 | 27 |
| Laundry | −Y 77 | 17 | 14 |
| Kitchen | −Y 124 | 4 | 13 |

  Spares: 5, 15 (strapping, only with a pull-up). Not used: 34/35/36/39 (input only), 12, 2, flash pins.
- **Firmware:** ESPHome, two single-file builds with the same device name (`espvmc`), in `Controller/esphome/`:
  - `vmc-zoning-config.yaml`: servo calibration (min/max entities, one servo at a time). Calibration is only valid with the 0.5-2.5 ms pulse range.
  - `vmc-zoning.yaml`: operational (2026-11-25). The mode table, servo calibration and sensor offsets are hardcoded there and are the source of truth.
- **Operational behaviour:**
  - Modes, each with a winter and a summer row: Day, Night (00-06), Cooking (11:30-12:45, 18:20-19:30 daily), Workshop vent (60 min), Main shower / Kids shower / Both showers (40 min), All open. Corridor 0 in winter except All open.
  - Priority: All open > showers > Workshop vent > forced Day/Night/Cooking (60 min) > schedule. Main bathroom and kids bathroom never below 10; kitchen at least 20 while cooking.
  - Shower trigger: RH (median of 3) minus the 5 min minimum >= threshold (HA number per bathroom, default 10, to be tuned). Automatic detection switch is off by default.
  - Servos start 150 ms apart and detach after 700 ms. Boot: 65 s no moves, 30 s all open, then Auto. SNTP, Europe/Paris; Day until the clock is valid.
  - Motor always on, wired directly; relay (GPIO16, NC and NO) unused.
  - Sensors are on the room side: relative calibration is done without hoses, motor off. Redo yearly. Offsets follow the sensor.
