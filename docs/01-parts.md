# 1 · Parts

This bill of materials covers the final phone-blocking Dock: a magnetic sensor, BLE controller, warm light, and printed insert under a non-metal dish.

<sub>**1 Parts** · [2 Print](02-measure-and-print.md) · [3 Solder](03-solder.md) · [4 Firmware](04-firmware.md) · [5 App](05-app.md) · [6 Assemble](06-assemble.md) · [7 Tune](07-tune-and-test.md)</sub>

Prices are estimates in US dollars and vary by seller, pack size, and shipping.

## Bill of materials

| Part | What it is for | Qty | Approx. price | Example link |
|---|---|---:|---:|---|
| ESP32-C3 SuperMini with USB-C | Runs the firmware, reads the sensor, advertises BLE, and fades the light | 1 | $10 (often sold as a two-pack) | [ESP32-C3 SuperMini](https://www.amazon.com/dp/B0FBG9N7M3) |
| TMAG5273 3-axis magnetic sensor module | Measures the iPhone's MagSafe field through the dish | 1 | $8 | [TMAG5273 module](https://www.amazon.com/dp/B0H49CDHW1) |
| Dual-MOSFET trigger module (ZX-517 style) | Switches and PWM-controls the 5 V LED strip from the ESP32 | 1 | $7 (usually a multi-pack) | [Dual-MOSFET trigger module](https://www.amazon.com/dp/B0DZP1NCVW) |
| 5 V orange COB LED strip | Provides the warm glow around the tray wall | 0.45 m | $13 for a 2 m strip | [5 V orange COB strip](https://www.amazon.com/dp/B0BXWT3KW5) |
| Gikfun double-sided prototype board, or similar 4 × 6 cm board | Holds the SuperMini and distributes the power and signal wires | 1 | ~$3 | [Generic double-sided prototype board search](https://www.amazon.com/s?k=double+sided+prototype+pcb+board+4x6cm) |
| 26 AWG silicone hookup wire | Low-voltage power, I2C, trigger, and LED connections | 1 kit | ~$16 | [26 AWG silicone wire](https://www.amazon.com/dp/B07G2LRX68) |
| Heat-shrink tubing | Insulates solder joints and exposed LED connections | 1 kit | ~$8 | [Heat-shrink kit](https://www.amazon.com/dp/B01MFA3OFA) |
| Felt pads | Support the dish rim and close the sensor-to-ceramic gap | 4+ | ~$5 | [Felt pads](https://www.amazon.com/dp/B000VYN7CS) |
| Museum putty (optional) | Keeps the dish from sliding on the table | 1 small pack | ~$9 | [Museum putty](https://www.amazon.com/dp/B0DV125J3N) |
| USB-C charger and USB-C cable | Powers the completed Dock | 1 | ~$15 | [USB-C charger](https://www.amazon.com/dp/B0DJFW7PNM) |
| PLA filament | Prints the tray, lid, and measuring/fit tools | ~250 g | ~$5 of a spool | [PLA filament search](https://www.amazon.com/s?k=PLA+3D+printer+filament) |
| Ceramic or glass pedestal dish | Holds the phone and hides the insert | 1 | ~$38 for a suitable vintage dish | [Example vintage pedestal tray](https://www.etsy.com/listing/4630325938/vintage-studio-pottery-ceramic-tray) |

The example model was designed around a vintage Privilege International 42160 oxblood pedestal tray. A similar dish works if it meets the dimensions below; you will measure it and update the model before printing.

## Choosing a dish

Choose ceramic or glass, **never metal**: metal can shield or distort the MagSafe field. Look for these features:

- A hollow foot with an inside opening of at least approximately **150 × 60 mm**.
- At least approximately **25–35 mm** of clear height inside the foot at the centre. The ceiling is often curved, so measure the centre and both ends.
- A top that is no more than approximately **8 mm** thick over the sensor location. Thinner ceramic gives more margin for sensing.
- A stable rim that can rest on felt pads without rocking.

The opening, ceiling curve, and rim width determine the tray dimensions. Do not assume a dish with the same outside dimensions has the same hollow.

## Tools and workshop supplies

| Tool or supply | Use | Target/specification |
|---|---|---|
| Soldering iron | Solder the board and wire joints | About 320 °C tip temperature |
| Rosin-core solder | Electrical joints | 63/37, 0.8 mm diameter |
| Flush cutters | Trim leads, headers, and wire | Any electronics flush cutter |
| Wire strippers | Remove insulation without nicking conductors | Sized for 26 AWG |
| 3D printer | Print the tray, lid, ruler, and fit test | 0.4 mm nozzle; PLA-compatible |
| Multimeter (recommended) | Check continuity, polarity, and supply voltage | DC voltage and continuity modes |

> [!WARNING]
> Tin every stranded wire before clamping it in a screw terminal. Loose strands can short `VIN+` to `VIN−`. The MOSFET module also has bare pins underneath; keep it off conductive surfaces.

## Estimated cost

Buying the listed pack sizes costs approximately **$125–$140**, including the dish and charger. Museum putty is optional, and the cost can be lower if you already have wire, heat shrink, filament, or a charger. This estimate excludes tools and the iPhone.

You also need an **iPhone with MagSafe (iPhone 12 or later)** to use the magnetic dock. Real app blocking requires a paid **Apple Developer Program** membership; a free Personal Team can exercise the app and BLE flow but cannot provide a durable Screen Time blocking build.

## Next

→ [Measure the dish and print the insert](02-measure-and-print.md)
