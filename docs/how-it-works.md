# How it works

The Dock turns the phone's MagSafe field into a reliable BLE dock state, then uses the iOS app to control blocking and the warm LED glow.

## System overview

```mermaid
flowchart LR
    M[Phone MagSafe magnets] --> T[TMAG5273<br/>3-axis Hall sensor]
    T --> E[ESP32-C3 SuperMini]
    E <-->|BLE state characteristic| A[iOS Dock app]
    A -->|FamilyControls + ManagedSettings| S[Screen Time shield]
    A -->|write 1 or 0| L[Light characteristic]
    L --> E
    E -->|GPIO 0 PWM| X[Dual-MOSFET trigger module]
    X --> R[5 V orange COB LED strip]
```

The sensor is under the ceramic or glass dish. When the phone is centred, its MagSafe magnets produce a field that the TMAG5273 measures over I2C. The ESP32 classifies that measurement as docked or lifted and publishes the state over Bluetooth Low Energy. The Dock app applies or removes its Screen Time shield and writes the light command; the MOSFET module handles the strip's current so the ESP32 only supplies a 3.3 V PWM trigger.

## Sensing and dock state

The final build uses only the TMAG5273. Earlier A3144 Hall switches did not sense reliably through the real dish, so they are not part of the wiring or firmware.

The sensor is mounted with its chip approximately 1.5 mm below the ceramic, with felt pads closing the remaining gap. The field values below are representative measurements through the reference dish; use the thresholds as a starting point if your dish differs.

| Condition or setting | Value |
|---|---:|
| Empty dish | Under 0.10 mT |
| Phone centred | Approximately 0.35–1.0 mT |
| Phone 2 cm off-centre | Approximately 0.22–0.28 mT |
| Enter docked state | Above 0.20 mT |
| Enter lifted state | Below 0.13 mT |
| Smoothing | EMA, coefficient 0.25 |
| Required stable change | 300 ms |

At startup the firmware records an empty-dish baseline in ESP32 Preferences. When the dish is empty, that baseline slowly tracks environmental drift. Each field reading is smoothed before hysteresis is applied: a reading must cross the docked or lifted threshold and remain there for 300 ms before the state changes. The wide gap between 0.20 mT and 0.13 mT prevents small movements or noise from flickering the state.

The firmware increments a sequence number on each state change. The app can use that number to distinguish a new dock event from a repeated notification of the same state.

## BLE protocol

The ESP32 advertises the service again about once per second while no phone is connected. Once connected, the app subscribes to state updates and writes the light command as needed.

| Item | UUID | Properties | Format |
|---|---|---|---|
| Dock service | `472256CC-947B-4F1E-B1AD-0844A0DED557` | Service | — |
| State characteristic | `FE5D00EA-1D47-47FC-8E40-A8646D8C107D` | Read, notify | 5 bytes: `[docked u8][sequence u32 little-endian]`; `docked` is `0` or `1` |
| Light characteristic | `6FD17A0F-D6E0-4576-BD3A-0CE52FDFED85` | Write | 1 byte: `0` = off, `1` = on |

The light output is PWM on GPIO 0 at 2 kHz. The firmware caps the duty cycle at 340/1023 (about one-third brightness) and fades to the target over one second, producing a soft orange glow rather than an abrupt flash.

## App behavior and unlock rules

When a dock event arrives, the Dock app uses Apple's Screen Time APIs (`FamilyControls` and `ManagedSettings`) to shield every app except the apps you explicitly allow. The app's ShieldConfiguration extension supplies the lock screen shown for a blocked app.

- The normal unlock phrase is **“I want to unlock my phone”**.
- You may type it only while the phone is back on the dish and the app reports it as docked.
- Enter the phrase one character at a time; pasted text is rejected.
- An emergency unlock works without the dish, but is limited to **three uses in a rolling 30-day window**.
- An emergency unlock ends the current streak.

Screen Time blocking requires a paid Apple Developer Program membership. With a free Personal Team, you can exercise the app's UI and Bluetooth behavior, but a development build expires after seven days and does not provide the durable blocking entitlement needed for a finished Dock.

## Background wake

The app enables CoreBluetooth background mode and state restoration. When the phone is locked, iOS can wake or restore the app's Bluetooth central manager for dock state events instead of requiring the app to be open on screen. The state-restoration path was verified for 13 of 13 dock events in under 0.5 seconds with the phone locked; exact timing can still vary with iOS power management.

## Power and wiring

The SuperMini's 5 V pin supplies the light module's `VIN+`; the module's `VIN−` and signal ground connect to board ground. The sensor uses **3.3 V only** (never 5 V), with I2C on SDA GPIO 7 and SCL GPIO 6. The light trigger and PWM signal is GPIO 0. Keep the module's signal ground twisted with its power return, and tin stranded wires before using screw terminals.

A Mac USB port supplies roughly 500 mA. A full-brightness LED strip plus the board can exceed that and trip the port, so use a USB-C wall charger for the finished Dock. The firmware's brightness cap reduces the load, but it is not a substitute for a suitable charger.

[README](../README.md)
