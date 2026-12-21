<p align="center">
  <img src="docs/images/hero.png" alt="Dock: set your phone on the dish and your apps lock">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-17%2B-000?logo=apple" alt="iOS 17+">
  <img src="https://img.shields.io/badge/ESP32--C3-Arduino-ccff00?labelColor=111" alt="ESP32-C3">
  <img src="https://img.shields.io/badge/enclosure-OpenSCAD-ccff00?labelColor=111" alt="OpenSCAD">
  <img src="https://img.shields.io/badge/code-MIT-ccff00?labelColor=111" alt="MIT">
  <img src="https://img.shields.io/badge/designs-CC%20BY--NC%204.0-ccff00?labelColor=111" alt="CC BY-NC 4.0">
</p>

**Dock** is a DIY phone blocker you build into a ceramic dish. Set your iPhone on the dish and your distracting apps lock while a warm glow fades on underneath. Lifting the phone doesn't unlock anything: to get your apps back, put the phone back on the dish, open the app and type *I want to unlock my phone*, letter by letter.

It's an open alternative to [Brick](https://getbrick.com), built from about $130 of parts, a 3D-printed insert and a SwiftUI app.

## How it feels

<table>
  <tr>
    <td align="center"><img src="docs/images/app-welcome.png" width="190" alt="Welcome"></td>
    <td align="center"><img src="docs/images/app-focusing.png" width="190" alt="Focusing"></td>
    <td align="center"><img src="docs/images/app-unlock.png" width="190" alt="Unlock ritual"></td>
    <td align="center"><img src="docs/images/app-recap.png" width="190" alt="Weekly recap"></td>
  </tr>
  <tr>
    <td align="center"><sub>First launch: set it on the dish</sub></td>
    <td align="center"><sub>Focusing, with the dish glowing</sub></td>
    <td align="center"><sub>Unlock: letters fill in as you type</sub></td>
    <td align="center"><sub>Weekly recap you can share</sub></td>
  </tr>
</table>

- **Zero setup.** The first time the phone touches the dish is the onboarding. Everything is blocked except the apps you allow.
- **Friction, not willpower.** Unlocking needs the phone back on the dish *and* the phrase, typed (paste is rejected).
- **A way out.** Three emergency unlocks every 30 days for when the dish is out of reach. Each one ends your streak.
- **Wakes instantly.** CoreBluetooth state restoration wakes the app within half a second of docking, even with the phone locked.

## How it works

```mermaid
flowchart LR
  phone["iPhone MagSafe magnets"] -- "magnetic field through the ceramic" --> tmag["TMAG5273<br/>3-axis Hall sensor"]
  tmag -- I2C --> esp["ESP32-C3<br/>SuperMini"]
  esp -- "BLE notify: docked" --> app["Dock iOS app"]
  app -- "Screen Time shield" --> apps["Your apps locked"]
  app -- "BLE write: glow on/off" --> esp
  esp -- PWM --> mosfet["MOSFET module"] --> strip["Orange COB LED strip"]
```

A 3D-printed tray stands inside the dish's hollow foot and holds a magnetic sensor 1.5 mm below the ceramic, right under the phone's MagSafe ring. The ESP32-C3 reports *docked* or *lifted* over Bluetooth LE, and the app applies or removes Apple's Screen Time shield. More in [How it works](docs/how-it-works.md).

<p align="center">
  <img src="docs/images/assemble-closeup.png" width="49%" alt="The insert inside the dish, cut away">
  <img src="docs/images/board-top.png" width="49%" alt="Soldering layout">
</p>

## Build your own

| Step | Guide | You'll need |
|---|---|---|
| 1 | [Parts](docs/01-parts.md): bill of materials and choosing a dish | About $130 of parts |
| 2 | [Measure and print](docs/02-measure-and-print.md): fit the parametric insert to your dish | A 3D printer, PLA |
| 3 | [Solder the board](docs/03-solder.md): seven wires on a prototype board | Soldering iron |
| 4 | [Firmware](docs/04-firmware.md): flash the ESP32-C3 | USB-C cable, Arduino IDE or `arduino-cli` |
| 5 | [iOS app](docs/05-app.md): build and install Dock | Mac with Xcode, an iPhone 12 or later |
| 6 | [Assemble](docs/06-assemble.md): everything into the tray | Felt pads, zip ties |
| 7 | [Tune and test](docs/07-tune-and-test.md): felt, thresholds, the full loop | Your phone |

Stuck? See [Troubleshooting](docs/troubleshooting.md). Prefer interactive? The [3D assembly guide](https://lheitman0.github.io/dock/guide/assemble.html) and [soldering guide](https://lheitman0.github.io/dock/guide/board.html) let you rotate and explode the model step by step.

> [!IMPORTANT]
> Real app blocking uses Apple's Screen Time APIs, which need a paid [Apple Developer Program](https://developer.apple.com/programs/) membership. With a free account everything else works (docking, glow, unlock ritual, history), but apps aren't actually blocked and the install expires every 7 days.

## Repository layout

```
app/                 SwiftUI app (XcodeGen): Dock, DockShield (blocked-app screen), DockUITests
firmware/dock/       ESP32-C3 sketch: sensing, BLE, light fade, serial diagnostics
hardware/            Parametric OpenSCAD insert, measuring kit, ready-to-print STLs
docs/                Step-by-step guides, images, and the interactive guides (docs/guide/)
tools/fake-dock/     Mac app that pretends to be a dock, for testing the app without hardware
```

## Make it yours

- **Different dish:** measure the hollow with the printed ruler and set six numbers in [`hardware/dock.scad`](hardware/dock.scad); a clash check confirms it fits before you print.
- **Your note:** the welcome screen shows a short note; change it in [`app/Dock/Personalize.swift`](app/Dock/Personalize.swift).
- **Sensitivity:** docking thresholds live at the top of [`firmware/dock/dock.ino`](firmware/dock/dock.ino).

## License

Code (app, firmware, tools) is [MIT](LICENSE-MIT). Designs and guides (3D models, STLs, images, docs) are [CC BY-NC 4.0](LICENSE-CC-BY-NC-4.0). See [LICENSE.md](LICENSE.md).
