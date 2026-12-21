# 7 · Tune and test

Tune the magnetic threshold and verify the complete dock loop before regular use.

<sub>[1 Parts](01-parts.md) · [2 Print](02-measure-and-print.md) · [3 Solder](03-solder.md) · [4 Firmware](04-firmware.md) · [5 App](05-app.md) · [6 Assemble](06-assemble.md) · **7 Tune**</sub>

Use a data-capable USB-C cable and a serial monitor set to **115200 baud**. Keep the dish and phone still while taking readings. Disconnect USB before changing any wiring.

## Bench test with the serial monitor

Open the firmware serial monitor. It prints a status line about four times per second, for example:

```text
hallA=0 hallB=0 field=0.36mT docked=1 light=1 phone=connected
```

The values to watch are `field=…mT`, `docked=…`, `light=…`, and `phone=…`. `field` is the smoothed distance from the stored empty-dish baseline. The final firmware uses the TMAG5273; the A3144 fields remain diagnostic only.

These single-character commands are available:

| Command | Action | Use |
| --- | --- | --- |
| `c` | Learn and store a new empty-dish baseline | Lift the phone first; keep the dish empty and still |
| `i` | Scan I2C and find the TMAG5273 | After rewiring or correcting SDA/SCL |
| `p` | Report pins held LOW or HIGH | Trace a suspicious power or ground row |
| `b` | Check for bridges between GPIO pins | Run with external wiring disconnected |
| `w` | Find which GPIO receives SDA | Use when the sensor is wired but I2C is missing |
| `l` | Toggle the light output | Test the strip without the app |

> [!TIP]
> The status line uses `docked=1` for a detected phone and `docked=0` for lifted. The light fades over about one second; do not treat the first PWM tick as a pass/fail result.

## Tune the felt and thresholds

1. Put the tray in the dish and place the phone in the centre. Watch `field` for several seconds.
2. If the dish rocks on the sensor tower, remove the pad or use **thinner felt**.
3. If the reading is weak, add a felt layer so the chip is closer to the ceramic. The chip should press gently against the dish, never force it upward.
4. Move the phone about 2 cm off-centre in each direction and record the lowest stable reading.

A good build has a centred phone at approximately **0.35 mT or higher** and a phone 2 cm off-centre still **above 0.20 mT**. Empty-dish readings should stay below about 0.10 mT. The firmware uses hysteresis: above 0.20 mT means docked; below 0.13 mT means lifted, after the reading holds for roughly 300 ms.

If the empty reading has drifted, remove the phone and type `c`. The command averages a quiet empty dish and stores the new baseline in flash. Never run `c` with the phone on the dish, or the phone's field becomes the reference and detection will fail.

## Run the full loop

With the app installed and Bluetooth permission enabled:

1. Put the phone on the centred dish. The app should start the focus state and the orange glow should fade on.
2. Lift the phone. The app should continue to show the phone as lifted/locked; the glow does not unlock the phone by itself.
3. While holding the phone, type `I want to unlock my phone` one letter at a time. Pasting should be rejected, and the phone should remain locked because it is not on the dish.
4. Put the phone back on the dish and type the same phrase letter by letter. The app should unlock and request the glow off.
5. Trigger the app's emergency unlock and confirm that it works without the dish. This consumes one of the rolling 30-day emergency unlocks and ends the current streak.

Repeat place/lift transitions several times, including with the phone locked, and confirm that each event arrives once and within about half a second.

## Power-cycle test

With the phone on the dish and the app locked, unplug the dock's USB cable and plug it back into the charger. The dock should reuse its stored empty-dish baseline, advertise again, reconnect over Bluetooth, report the phone as docked, and restore the glow request. You should not need to type `c` after every restart.

If any check fails, use the symptom table in [Troubleshooting](troubleshooting.md), then repeat the relevant bench test before closing the lid.

## Next

→ [Troubleshooting](troubleshooting.md) · [README](../README.md)
