# 6 · Assemble

Place the finished board, light, sensor, strip, cord, and lid into the printed tray in six steps.

<sub>[1 Parts](01-parts.md) · [2 Print](02-measure-and-print.md) · [3 Solder](03-solder.md) · [4 Firmware](04-firmware.md) · [5 App](05-app.md) · **6 Assemble** · [7 Tune](07-tune-and-test.md)</sub>

Do the electronics test in [07 — tune and test](07-tune-and-test.md) before closing the tray. Work on a clean, non-conductive surface and keep the sensor chip protected from impact.

## 1. Install the LED strip

![Install the LED strip](images/assemble-1-strip.png)

Lay the strip around the inside of the tray wall with its lit side facing out through the slots. Rest it on the floor behind the small retaining fingers. Start and finish at the cord notch, with the wired end at the notch. The loop is about 39 cm; trim only at a marked cut point that fits. The board pocket captures the left end. No glue is needed.

## 2. Install the board

![Install the board](images/assemble-2-board.png)

Drop the Gikfun board into the left pocket so it rests on all four posts. Point the SuperMini USB-C connector toward the sensor tower. Check that no lead is pinched under the board and that the strip leads can reach the light module.

## 3. Install the light module

![Install the light module](images/assemble-3-light.png)

Set the dual-MOSFET module into the right pocket, with its screw terminals toward the tower for access. Its long edges sit on the printed rails; the bare underside pins hang in the clearance below. Clamp the tinned strip leads to OUT+ and OUT−, then connect VIN+, VIN−, TRIG/PWM, and signal GND.

> [!WARNING]
> Keep the module off metal foil, tools, and other conductive surfaces. The pins underneath are exposed.

## 4. Fit the sensor and felt

![Install the sensor](images/assemble-4-sensor.png)

Stick a felt pad to the tower's solid top ledge, not over the open shaft. Lay the TMAG5273 on the felt, chip side up, with the chip corner over the tower's middle. Let the header-pin end overhang the shaft; route the jumpers down the shaft and through its lower window.

Without felt, the chip sits about 1.5 mm below the ceramic. One pad should close that gap and press the chip gently against the dish. If the finished dish rocks, use thinner felt; if the field reading is weak, add a layer. Do not force the ceramic down.

## 5. Route the cord

![Route the USB cord](images/assemble-5-cord.png)

Plug the USB-C cable into the SuperMini. Run it down to the tray floor and out through the cord notch. Face the notch toward the back of the table so the cord exits cleanly under the dish rim. Use a phone charger for the finished dock rather than relying on a computer USB port.

## 6. Close the lid

![Install the lid](images/assemble-6-lid.png)

Bundle the wires with small zip ties and tuck every bundle **below the 22 mm wall height**. Keep the sensor wires clear of the lid opening and do not pull on the sensor header joints. Press the friction-fit lid down until it sits flat on the walls; the tower passes through its opening. Lift the lid using that opening rather than prying the wall.

![Assembled tray close-up](images/assemble-closeup.png)

Set the insert inside the dish's hollow foot, place the dish on the tray, and connect the USB cable to a phone charger. The LED glow exits through the lower slots and under the rim; the sensor chip sits directly under the ceramic.

For an interactive, rotatable 3D view, open [the assembly guide](guide/assemble.html).

## Next

→ [Tune and test the dock](07-tune-and-test.md)
