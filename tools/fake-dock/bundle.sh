#!/bin/bash
# macOS only grants Bluetooth to an app with a usage string, so wrap the binary in a tiny .app
# (launched with `open`, it gets its own Bluetooth permission instead of the terminal's).
#   ./bundle.sh && open -W FakeDock.app --stdout "$PWD/out.log" --stderr "$PWD/out.log" --args --interval 30 --log "$PWD/sent.csv"
set -euo pipefail
cd "$(dirname "$0")"
swift build -c release
app=FakeDock.app/Contents
mkdir -p "$app/MacOS"
cp .build/release/fake-dock "$app/MacOS/fake-dock"
cat > "$app/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleIdentifier</key><string>com.example.fakedock</string>
	<key>CFBundleName</key><string>FakeDock</string>
	<key>CFBundleExecutable</key><string>fake-dock</string>
	<key>CFBundlePackageType</key><string>APPL</string>
	<key>LSUIElement</key><true/>
	<key>NSBluetoothAlwaysUsageDescription</key><string>Pretends to be the focus dock so the phone app can be tested.</string>
</dict>
</plist>
PLIST
codesign --force --sign - FakeDock.app
