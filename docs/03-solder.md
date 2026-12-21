# 3 · Solder the board

Build the electronics on a Gikfun prototype board, with an optional breadboard prototype first.

<sub>[1 Parts](01-parts.md) · [2 Print](02-measure-and-print.md) · **3 Solder** · [4 Firmware](04-firmware.md) · [5 App](05-app.md) · [6 Assemble](06-assemble.md) · [7 Tune](07-tune-and-test.md)</sub>

This guide covers the final ESP32-C3 SuperMini build. The TMAG5273 sensor and the dual-MOSFET light module are wired off-board; only their leads connect to the prototype board.

> [!WARNING]
> Disconnect USB before moving a wire. The sensor is a **3.3 V device**: never connect its VCC to the SuperMini 5V pin.

## Optional: prove the wiring on a breadboard

Before soldering, use a breadboard to verify the pin map and the complete light/sensor loop. The final build uses only the TMAG5273; the older A3144 Hall switches are not part of the dock.

![Breadboard wiring diagram](images/wiring.png)

Connect the TMAG5273 VCC, GND, SDA, and SCL to 3.3, G, GPIO 7, and GPIO 6. Connect the light module's TRIG/PWM and signal GND to GPIO 0 and G. Connect its VIN+ and VIN− to 5V and G, and connect the strip to OUT+ and OUT−. Test the sensor through the dish before committing to solder; the reading must separate a phone from an empty dish.

## Final board layout

Use a Gikfun double-sided prototype board with the SuperMini's chip side up. The board's 17 strips are five-hole groups; holes in one group are electrically common.

1. Place the SuperMini in strips **3–10**.
2. Point its USB-C connector toward the middle/tower side of the tray.
3. On the front edge (the cord-notch side), place the front pin row in the **fourth hole in**. Place the back row in the middle hole.
4. Solder two opposite corner pins first, check that the module is flat, then solder the other 14 pins.
5. Inspect every joint for a shiny cone and a clear gap to its neighbour. Clip long pin ends flush.

![Gikfun board top view](images/board-top.png)

Each wire goes down through a free hole in the same five-hole strip as its SuperMini pin, then gets soldered on the underside. Do not solder a wire directly to the top of a pin; the copper strip makes the connection. Use the outer free holes where possible. The G strip carries two wires.

![Board cross-section](images/board-section.png)

## Seven-wire table

Cut leads long enough to reach the sensor tower and light module (about 15 cm is a useful starting point). Label both ends before soldering.

| SuperMini pin | Destination | Connection |
| --- | --- | --- |
| 3.3 | TMAG5273 | VCC |
| G | TMAG5273 | GND |
| GPIO 7 | TMAG5273 | SDA |
| GPIO 6 | TMAG5273 | SCL |
| 5V | Light module | VIN+ |
| G | Light module | VIN−; twist this power ground with the module's signal GND lead |
| GPIO 0 | Light module | TRIG/PWM |

The light module's OUT+ and OUT− screw terminals receive the LED strip's positive and negative leads. Keep the strip polarity as marked; the module's signal GND and VIN− must both return to G.

## Solder the sensor leads

1. Solder the four sensor wires to the board-side strips, then route them toward the tower.
2. On the TMAG5273, solder the wires to the matching header pins on the **underside** of the sensor board.
3. Slide heat-shrink over each joint and shrink it without touching nearby pins.
4. Reflow the sensor header pins **on top of the sensor board** after the underside wiring is secure. Heat can loosen a weak SDA pad joint; confirm the pin is bonded on both sides.
5. Keep the sensor lead order visible until the I2C test passes.

> [!TIP]
> Tin every stranded wire before putting it in a screw terminal. Loose strands can bridge VIN+ to VIN− and cut USB power.

## Connect the strip leads

Strip only enough insulation to enter the terminals. Tin the two stranded strip leads, then clamp the positive lead in OUT+ and the negative lead in OUT−. Tighten the terminals firmly and check that no copper whiskers escape. Keep the light module off conductive surfaces: its underside pins are bare.

Before first power-up, verify with a continuity check that:

- The sensor VCC reaches 3.3, not 5V.
- The sensor GND, VIN−, and signal GND are common.
- SDA is GPIO 7 and SCL is GPIO 6.
- TRIG/PWM is GPIO 0.
- OUT+ and OUT− are not shorted.
- No adjacent SuperMini pins or prototype-board strips are bridged.

For a guided, interactive view of the hole positions and cross-section, open [the board guide](guide/board.html). The firmware's serial command `b` can also check for bridges with the board disconnected from all external wiring.

## Next

→ [Flash and configure the firmware](04-firmware.md)
