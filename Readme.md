# VMC zoning

Smart, zoned flow control for a single-flux domestic ventilation unit (VMC): servo-driven dampers, per-room temperature and humidity monitoring, ESP32 + ESPHome + Home Assistant.

![Complete system, kitchen side](Results/mech_system_kitchen_side.png)

## Introduction

A VMC (*ventilation mécanique contrôlée*) is a domestic ventilation device that extracts air, typically from bathrooms and kitchen, and renews it with fresh outdoor air. It is very popular in France and many other countries. In simple setups the fresh air comes back into the house through dedicated inlets in the window frames.

## Objective

Reuse an existing single-flux VMC motor and replace its input manifold with one that has more ports and allows smart flow control. The new manifold also lays out the input ports in a more natural direction for my house plan, avoiding unnecessary hose turns.

<img src="Components/VMC.jpg" alt="Stock VMC Equation manifold" width="350">

*The stock manifold that the new design replaces: four small inputs and one large kitchen input, with no active flow control. (Product photo, source unknown; rights belong to their owner.)*

## Motivation

Pull more air on demand from specific rooms under specific conditions:

- **Showering:** pull more air from that bathroom, which otherwise gets too steamy.
- **Cooking hours:** increase the flow from the kitchen input.
- **Summer:** prioritize removing hot air from upstairs.
- **Workshop:** boost ventilation when a tool is running (for example the laser cutter, which produces smoke, or ABS 3D prints).

These VMC systems usually come with simple passive or manual flow control at each inlet, but I needed more flow for one of the bathrooms, which meant temporarily closing the other inputs. A zoned system also brings new controls and temperature and humidity monitoring on each input.

## Zones and modes

Seven zones, each with a damper (servo) and an AM2302 (DHT22) sensor:

| Zone | Servo GPIO | Sensor GPIO |
|---|---|---|
| Workshop | 23 | 32 |
| Toilet | 22 | 33 |
| Kids bathroom | 21 | 25 |
| Corridor | 19 | 26 |
| Main bathroom | 18 | 27 |
| Laundry | 17 | 14 |
| Kitchen | 4 | 13 |

Modes (each has a winter and a summer flow table): Day, Night, Cooking, Workshop vent, Main shower, Kids shower, Both showers, All open, plus Auto, which follows the daily schedule. A humidity rise in one of the bathrooms switches to the matching shower mode automatically. See [SPEC.md](SPEC.md) for the full behaviour, priorities and timings.

## Implementation

- **Airflow:** dampers driven by servos, one per input, moved one at a time to stay within the PSU current limit.
- **Monitoring:** temperature and humidity per input.
- **Mechanics:** designed with Claude and OpenSCAD, 3D printed in ABS (PETG would also work).
- **Controller:** an ESP32 module on a carrier board that connects the servos and sensors. It runs ESPHome and integrates with Home Assistant.
- **Fit:** the air hoses keep their original adapters, which click into the new design (no need to remove or change them). The VMC used here is modular and the new manifold replaces the old one without removing a single screw.

## Mechanical design

The renders below come from the OpenSCAD sources (`scad/assembly.scad`, `scad/cable_manager.scad`, `scad/valve77.scad`, `scad/valve124.scad`).

### Full system

The box is a frame (with the motor interface band fused in), two flat port panels and a lid carrying the electronics box and the cable manager. Seven damper cartridges click into it: three on the lobe panel, two on the lid and two on the kitchen panel (one Ø124 for the kitchen, one Ø77 for the laundry).

| Kitchen side | Lobe side |
|---|---|
| ![Kitchen side](Results/mech_system_kitchen_side.png) | ![Lobe side](Results/mech_system_lobe_side.png) |

| Exploded | Without the lid |
|---|---|
| ![Exploded view](Results/mech_system_exploded.png) | ![Without the lid](Results/mech_system_no_lid.png) |

### Cable management

The servo and sensor cables (and their extension leads) run on top of the lid inside a shield-shaped cable manager, shown in orange. Its wide head runs along the lobe-side edge of the lid and collects the cables from the three lobe dampers and the two top dampers. Its stem runs between the two top cartridges into an opening in the electronics box. Flexible arms hold the cables, and a snap-on cover hides them. The base is fused to the lid through small holes (`scad/cable_manager.scad`).

![Cable manager on the lid](Results/mech_system_top.png)

### Cross-section

Cross-section through the box, showing the motor interface at the bottom, the panels, the lid and the electronics box (PSU and ESP32 carrier):

![Cross-section of the system](Results/mech_system_section.png)

### Dampers

Each damper is a cartridge with a butterfly plate on a shaft driven by an MG90S servo (SG90 size), plus a pad for the AM2302 sensor. The Ø77 cartridge sits between the box and the stock spigot (shown in yellow), so the hose adapter is kept as is. The Ø124 kitchen damper has its own spigot (the hose is shown in grey).

| | Ø77 (6 zones) | Ø124 (kitchen) |
|---|---|---|
| Assembled | ![Ø77 damper](Results/mech_damper77_assembly.png) | ![Ø124 damper](Results/mech_damper124_assembly.png) |
| Exploded: body, plate and pin, shaft and lever, servo, sensor | ![Ø77 damper exploded](Results/mech_damper77_exploded.png) | ![Ø124 damper exploded](Results/mech_damper124_exploded.png) |
| Section through the shaft and the plate | ![Ø77 damper section](Results/mech_damper77_section.png) | ![Ø124 damper section](Results/mech_damper124_section.png) |

## Repository layout

| Folder / file | Content |
|---|---|
| `Components/` | Pictures of the bought components (stock VMC manifold, ESP32 module, sensor) |
| `Controller/esphome/` | ESPHome firmware: `vmc-zoning.yaml` (operational) and `vmc-zoning-config.yaml` (servo calibration) |
| `Controller/PCB project/` | KiCad project of the ESP32 carrier board, with fabrication files |
| `scad/` | OpenSCAD sources of the manifold, valves, box and clips |
| `VMC Interface/` | Measured geometry of the original VMC interface (STEP, STL) |
| `sketches/` | Design iterations and checks |
| `SPEC.md` | Full specification: geometry, pins, modes and behaviour |

## Building and flashing

1. Copy `Controller/esphome/secrets.yaml.example` to `secrets.yaml` and fill in your Wi-Fi and API key.
2. Calibrate the servos with `vmc-zoning-config.yaml` (one servo at a time, with the min/max entities in Home Assistant).
3. Copy the calibrated values into `vmc-zoning.yaml`, which is the source of truth for the mode table, servo calibration and sensor offsets.
4. Flash it: `esphome run vmc-zoning.yaml`.

Both builds use the device name `espvmc`.

## Safety

The electronics box sits next to the VMC motor and its mains wiring. Mains voltage can kill: disconnect the VMC from the mains before opening it, and have the wiring done or checked by someone qualified. The ESP32 and servos run on 5 V only.

## Results

The system has been operating for around 5 or 6 weeks and the results have been very satisfactory. I'm honestly surprised by how well it works, and it's fun to have more data to look at. The automatic mode switching (humidity spike detection, then shower mode) works every time within about 30 seconds of the shower starting, and the improvement in airflow is noticeable. Time will tell how this complicated system ages, but anything can be reprinted and improved. Worst case, I keep the original manifold.

Home Assistant history for one evening (17:00 to 20:00). The mode follows the schedule (Day, then Cooking, then Day), and a shower in the kids bathroom at about 19:48 switches it to Kids shower automatically:

![Mode, active mode and flap openings](Results/States.png)

Humidity of every zone over the same period:

![Humidity per zone](Results/Humidities.png)

Humidity jump (rise over the last 5 minutes) of the two bathrooms, with the detection thresholds. The shower shows up as a clear spike above the threshold:

![Bathroom humidity jumps and thresholds](Results/Jumps.png)

## Improvements for next versions

- My motor is single speed, but a dual-speed motor could be used, controlled via a relay.
- My ESP32 module board came with an AC/DC PSU that I originally intended to use for the servos as well, but they need far more current than the on-board PSU can provide. A simpler ESP32 module board could be used instead, with an external 5 V 5 A PSU.
- The electronics box can be optimized.

## Bill of materials

- VMC "Equation" (Leroy)
- Mini Servos MG90S (one per zone, 7)
- DHT22 / AM2302 modules (one per zone, 7)
- 5V PSU, 5A
- Controller module: ESP32-WROOM-32E N4 board with on-board AC/DC supply and relay
- Controller carrier board (milled at home, or order it from a PCB service)
- Servo cable extenders
- Screws
- 3D printer, ABS and time

| ESP32 controller module | AM2302 / DHT22 sensor module |
|---|---|
| <img src="Components/module.jpg" alt="ESP32-WROOM-32E module board" width="300"> | <img src="Components/AM2302.jpg" alt="AM2302 DHT22 sensor module, 39 × 23 mm" width="300"> |

*Product photos, source unknown; rights belong to their owners. They are shown for identification only.*

## License

- **Hardware, mechanics and documentation** (`Controller/PCB project/`, `scad/`, `VMC Interface/`, `sketches/` models, `Readme.md`, `SPEC.md`): [CERN-OHL-P-2.0](LICENSE-hardware), the permissive CERN Open Hardware Licence.
- **Firmware and scripts** (`Controller/esphome/`, Python scripts): [MIT](LICENSE-software).
- **Not covered:** the product photos in `Components/` are not mine and are not covered by either licence; all rights belong to their owners.
