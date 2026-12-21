# Troubleshooting

Use this symptom table to isolate wiring, magnetic alignment, power, Bluetooth, and app-account problems.

Disconnect USB before touching a wire. After every repair, repeat the smallest relevant test in [07 — tune and test](07-tune-and-test.md).

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `no TMAG5273 found` or no I2C device | SDA/SCL swapped, VCC on the wrong rail, loose header, or a broken SDA joint | Confirm VCC is 3.3 V (never 5 V), GND is common, SDA is GPIO 7, and SCL is GPIO 6. Run serial `i` after correcting the wiring. If the sensor header was heated from below, reflow its pins on top; inspect the SDA pad. |
| Sensor works intermittently; `i` finds it only when the wire is moved | SDA pad or header pin is cracked/loose | Unplug USB, reflow the sensor header pin on top of the board, then inspect and strain-relieve the underside wire with heat-shrink. |
| The board vanishes from USB, the USB port cuts out, or the Mac reports an over-current condition | Stray strands shorted the light module's VIN+ to VIN−, or another power bridge is present | Unplug immediately. Remove every loose strand, tin the wire before clamping it, and check VIN+/VIN− with a continuity meter before reconnecting. A computer port may recover after it is unplugged; use a phone charger for the finished dock. |
| Light module indicator LED is on but the strip is dark | The SuperMini 5V pin solder joint is open; the board itself can still run from USB | Reflow the SuperMini's 5V pin joint and verify 5V reaches VIN+. Check VIN− and signal GND return to G. |
| Strip is dark with correct polarity and the module LED on | OUT+ / OUT− terminal is loose, strip lead is not tinned, or TRIG/PWM is not on GPIO 0 | Reseat and tin both strip leads, clamp positive to OUT+ and negative to OUT−, verify TRIG/PWM → GPIO 0 and module signal GND → G, then send serial `l`. |
| Light is on full brightness and does not fade or turn off | TRIG/PWM is on the wrong pin, shorted, or the module input wire is loose | Confirm the input is GPIO 0 and signal GND is connected. Inspect for a bridge, then toggle with `l`. |
| Phone is not detected when it is slightly off-centre | Sensor is too far below the ceramic or the threshold is too high for the current fit | Tune the felt: if the reading is weak, add a layer to bring the chip closer; if the dish rocks, use thinner felt. Centre the sensor chip over the tower. The target is centred ≥ about 0.35 mT and 2 cm off-centre > 0.20 mT. |
| Phone sits on the dish but `docked=0` | Baseline was learned with the phone present, or the field is below the docked threshold | Lift the phone, leave the dish empty, and run `c`. Check that `field` rises above 0.20 mT with the phone on the dish. |
| Status flickers between docked and lifted | Reading is close to a threshold, sensor is moving, or wires are loose | Make the tower mechanically firm, retune the felt, and check the sensor joints. Empty the dish and re-learn with `c`; do not change thresholds until the mechanical fit and baseline are correct. |
| Phone shows unknown/offline after Bluetooth was toggled | The dock stopped advertising after an unclean Bluetooth disconnect | Leave the dock powered for a few seconds; firmware re-advertises every second while no phone is connected. Reopen the app and confirm the serial monitor prints `advertising again`. |
| App says “couldn't communicate with a helper application” when enabling blocking | Screen Time extensions require a paid Apple Developer Program membership; a free Personal Team cannot provision the needed capability | Sign the app and its ShieldConfiguration extension with a paid Apple Developer account, using your own team and bundle prefix in the project configuration. Hardware, Bluetooth, and the rest of the app can still be tested without it, but actual blocking will not work. |
| App stops opening or provisioning after 7 days | The app was signed with a free Personal Team profile | Use a paid Apple Developer Program membership for a durable install. A free profile expires after seven days and must be installed again. |
| USB upload fails or the board prints nothing | Charge-only cable, boot mode not entered, or a solder bridge on the header | Try a data-capable USB-C cable. Hold BOOT while plugging in, then release it; if needed tap RST while holding BOOT. Inspect adjacent header pins and run `b` with all external wiring disconnected. |
| Board resets when the light turns on | USB source cannot supply the strip's startup/current draw | Power the completed dock from a phone charger, not a computer port. Keep the brightness cap at the firmware setting and verify the 5V joint and VIN wiring. |

> [!WARNING]
> GPIO 2, 8, and 9 are ESP32-C3 strapping pins. Do not move the sensor or light wiring onto them while troubleshooting boot problems.

[README](../README.md)
