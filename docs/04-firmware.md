# 4 · Firmware

Flash the ESP32-C3 firmware, verify the sensor, and tune the dock from its serial console.

<sub>[1 Parts](01-parts.md) · [2 Print](02-measure-and-print.md) · [3 Solder](03-solder.md) · **4 Firmware** · [5 App](05-app.md) · [6 Assemble](06-assemble.md) · [7 Tune](07-tune-and-test.md)</sub>

## What you need

- ESP32-C3 SuperMini
- Arduino IDE 2.x **or** `arduino-cli`
- A USB-C data cable
- The TMAG5273 library and the finished dock wiring

The firmware uses the TMAG5273 as the magnetometer. The final build does not use the earlier Hall-switch sensor.

## Install the toolchain

### Arduino IDE

1. Install the current Arduino IDE 2.x release.
2. Open **Tools → Board → Boards Manager**, search for **esp32**, and install **esp32 by Espressif Systems 4.0.0**.
3. Open **Sketch → Include Library → Manage Libraries**, search for **SparkFun TMAG5273**, and install **SparkFun TMAG5273 Arduino Library 2.0.0**.

### `arduino-cli`

Install `arduino-cli`, then install the exact board core and library:

```sh
arduino-cli core update-index
arduino-cli core install esp32:esp32@4.0.0
arduino-cli lib install "SparkFun TMAG5273 Arduino Library@2.0.0"
```

## Select the board

In Arduino IDE, choose:

| Setting | Value |
| --- | --- |
| Board | **ESP32C3 Dev Module** |
| USB CDC On Boot | **Enabled** |
| FQBN | `esp32:esp32:esp32c3:CDCOnBoot=cdc` |

The same FQBN is used by the command-line examples below.

## Compile and upload

From the repository root, compile the sketch:

```sh
arduino-cli compile --fqbn esp32:esp32:esp32c3:CDCOnBoot=cdc firmware/dock
```

Find the board's serial port (for example, with `arduino-cli board list`), then upload:

```sh
arduino-cli upload --fqbn esp32:esp32:esp32c3:CDCOnBoot=cdc -p <port> firmware/dock
```

In Arduino IDE, open `firmware/dock/dock.ino`, choose the same board settings, select the detected port, and use **Upload**. If upload cannot connect, hold **BOOT** while plugging in the board, release it, and retry.

## Serial monitor

Open a monitor at 115200 baud. With `arduino-cli`:

```sh
arduino-cli monitor -p <port> -c baudrate=115200
```

The firmware prints a status line about four times per second, similar to:

```text
field=0.02mT docked=0 light=0 phone=-
```

The field value is the smoothed distance from the stored empty-dish baseline. Place the phone on the dish and lift it to confirm that `docked` changes after the settle interval. `phone=connected` appears after the app connects over Bluetooth.

### Serial commands

Send one character followed by Return:

| Command | Action |
| --- | --- |
| `c` | Relearn and save the empty-dish baseline. Lift the phone first. |
| `i` | Scan I2C and look for the TMAG5273 again after rewiring it. |
| `p` | Report pins held low or high. Use a spare wire to identify ground and power rows. |
| `b` | Check for solder bridges between GPIO pins. Run with nothing wired to the board. |
| `w` | Search for the sensor's SDA wire on each possible GPIO. |
| `l` | Toggle the light for a strip and trigger-module check. |

If the sensor is not found, power off and inspect the sensor's 3.3 V, ground, SDA, and SCL connections before continuing.

## Tunable constants

The defaults below are the tested starting point for the ceramic dish. Change them only when measurements show that your build needs it.

| Constant | Default | Meaning |
| --- | ---: | --- |
| `DOCK_MT` | `0.20` | Smoothed field change in mT above which a phone is considered docked. |
| `UNDOCK_MT` | `0.13` | Smoothed field change in mT below which a docked phone is considered lifted. This hysteresis prevents chatter. |
| `SETTLE_MS` | `300` | How long a changed state must remain stable before publishing it. |
| `LIGHT_MAX` | `340` | Maximum 10-bit PWM duty (out of 1023) for the glow. |
| `FADE_MS` | `1000` | Full light fade time in milliseconds. |
| `LIGHT_PIN` | GPIO 0 | PWM output to the light trigger module. |
| `SDA_PIN` | GPIO 7 | I2C data to the TMAG5273. |
| `SCL_PIN` | GPIO 6 | I2C clock to the TMAG5273. |

The sensor reading is smoothed with an EMA of `0.25`. While the dish is empty, the saved baseline slowly follows environmental drift and is written to flash only after a meaningful change.

## Boot and Bluetooth behavior

At boot the firmware initializes the sensor, loads the empty-dish baseline from flash, and starts the Bluetooth service. On a first boot with no saved baseline, leave the dish empty so the firmware can learn it. A restart reuses the saved baseline even when the phone is still on the dish.

The dock advertises once per second whenever no phone is connected. The state characteristic is read/notify and contains `[docked u8][sequence u32 little-endian]`. The light characteristic accepts one byte (`1` for on, `0` for off). The app uses the same service and characteristic UUIDs as the firmware.

## Next

→ [05 — App](05-app.md)
