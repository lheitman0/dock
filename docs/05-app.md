# 5 · iOS app

Build and install the Dock iOS app, connect it to the hardware, and test the focus flow.

<sub>[1 Parts](01-parts.md) · [2 Print](02-measure-and-print.md) · [3 Solder](03-solder.md) · [4 Firmware](04-firmware.md) · **5 App** · [6 Assemble](06-assemble.md) · [7 Tune](07-tune-and-test.md)</sub>

## Requirements

- A Mac running Xcode 16 or later
- XcodeGen (`brew install xcodegen`)
- An iPhone running iOS 17 or later with MagSafe
- A paid Apple Developer Program membership for Screen Time app blocking
- A Dock assembled and running the firmware, or the [fake dock](#test-without-hardware)

Core Bluetooth state restoration lets the app reconnect to the dock and respond to dock events while the app is suspended. The Family Controls and Managed Settings APIs control app blocking; Apple account restrictions are summarized below.

| Capability | Paid Apple Developer Program | Free Personal Team |
| --- | --- | --- |
| Install and run the app on an iPhone | Yes | Yes |
| Connect to the dock over Bluetooth | Yes | Yes |
| Focus history, streaks, recap, glow, and unlock screens | Yes | Yes |
| Family Controls authorization and actual app blocking | Yes; enable the capability for **Dock** and **DockShield** | No actual blocking |
| Installation lifetime | Normal provisioning | The app expires after 7 days and must be installed again |

## Configure signing

The repository keeps machine- and team-specific signing values out of the shared project. Create or edit the gitignored override at `app/Local.xcconfig` and set both documented values:

```xcconfig
DEVELOPMENT_TEAM = YOUR_TEAM_ID
BUNDLE_ID_PREFIX = your.reverse.dns.prefix
```

Use the Team ID shown for your Apple Developer account and a reverse-DNS bundle prefix you control. Do not commit personal signing values. `app/Config.xcconfig` supplies the shared defaults; `Local.xcconfig` overrides them on your Mac.

For a paid account, open the generated project in Xcode and add the **Family Controls** capability to both the **Dock** app target and the **DockShield** extension target. Sign both targets with the same team. A free team can run the non-blocking parts of the app, but cannot make Screen Time restrictions take effect.

## Generate and build

From the repository root:

```sh
cd app
xcodegen generate
open Dock.xcodeproj
```

Choose a connected iPhone in Xcode and run the **Dock** scheme. To build from the command line instead:

```sh
xcodebuild -project Dock.xcodeproj -scheme Dock -destination 'generic/platform=iOS' build
```

Install the app on the phone. On a free account, if iOS asks you to trust the developer, open **Settings → General → VPN & Device Management**, select the developer profile, and tap **Trust**. Enable Developer Mode under **Privacy & Security** if the phone requests it for development builds.

On first launch, grant Bluetooth access. With a paid team, approve the Family Controls request when the app asks for it. Keep Bluetooth enabled while using the dock.

## Personalise the app

Keep the app's behavior and signing configuration separate from your personal copy:

- Edit `app/Dock/Personalize.swift` to set `personalNote` and `personalNoteSignature`, the note shown during onboarding.
- Edit the unlock phrase constants in `app/Dock/DockApp.swift` if you want a different phrase. The phrase must still be entered letter by letter; pasted text is rejected by the ritual input.
- Edit the accent, background, and card colors in `app/Dock/Theme.swift`.

Regenerate the Xcode project after changing project configuration, but source-file edits are picked up by the normal Xcode build.

## How it behaves

1. The first dock event is onboarding. The app requests the permissions it needs and starts focus when the phone is placed on the dish.
2. During focus, every app is blocked except the apps selected in **Settings → Allowed during focus**. The home screen shows a breathing orb and elapsed timer.
3. To finish normally, put the phone back on the dish, open the unlock ritual, and type the unlock phrase one character at a time. The app checks that the phone is docked before ending focus.
4. If the dish is unavailable, the emergency ritual provides three unlocks in a rolling 30-day window. An emergency unlock ends the current streak.
5. The weekly recap shows focused time by day and milestones. Settings includes the allowed-app picker and a glow toggle; the warm light follows focus while the toggle is enabled.

### Screens

<table>
<tr>
<td align="center"><img src="images/app-welcome.png" width="220" alt="Dock onboarding"><br>Onboarding</td>
<td align="center"><img src="images/app-focusing.png" width="220" alt="Dock focusing"><br>Focusing</td>
<td align="center"><img src="images/app-unlock.png" width="220" alt="Dock unlock ritual"><br>Unlock ritual: letters fill in as you type</td>
</tr>
<tr>
<td align="center"><img src="images/app-emergency.png" width="220" alt="Dock emergency unlock"><br>Emergency unlock</td>
<td align="center"><img src="images/app-recap.png" width="220" alt="Dock weekly recap"><br>Weekly recap</td>
<td align="center"><img src="images/app-settings.png" width="220" alt="Dock settings"><br>Settings</td>
</tr>
</table>

## Test without hardware

`tools/fake-dock` is a small macOS Core Bluetooth peripheral that advertises the same service as the ESP32 and flips between docked and lifted at a configurable interval. It logs every notification as CSV, which is useful for checking reconnects and state restoration.

Build and bundle it so macOS grants Bluetooth permission to the app rather than to the terminal:

```sh
cd tools/fake-dock
./bundle.sh
open -W FakeDock.app --stdout "$PWD/out.log" --stderr "$PWD/out.log" \
  --args --interval 30 --log "$PWD/sent.csv"
```

The command advertises as **Focus Dock**, flips state every 30 seconds, writes console output to `out.log`, and appends notifications to `sent.csv`. Install and launch Dock on the iPhone, allow Bluetooth, and leave FakeDock running while exercising onboarding, focus, unlock, and reconnect behavior. Stop FakeDock with `Control-C` in the terminal that launched `open` (or close the app normally).

## UI tests

Generate the project first, then run the UI tests on an iPhone 17 simulator:

```sh
cd app
xcodebuild test -scheme Dock -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Next

→ [06 — Assemble](06-assemble.md)
