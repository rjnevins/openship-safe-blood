#!/usr/bin/env bash
# Build the native Blood desktop app and install it as a macOS .app bundle.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.blood/bin:$PATH"
export BLOOD_TOOLCHAIN="${BLOOD_TOOLCHAIN:-0.0.24}"
app="${1:-/Applications/OpenShip Safe.app}"

blood build openship.ui.main -o ./openship-ui-app
swift scripts/make_icon.swift OpenShipSafe.icns

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp ./openship-ui-app "$app/Contents/MacOS/OpenShipSafe"
cp ./OpenShipSafe.icns "$app/Contents/Resources/OpenShipSafe.icns"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleDisplayName</key><string>OpenShip Safe</string>
  <key>CFBundleExecutable</key><string>OpenShipSafe</string>
  <key>CFBundleIconFile</key><string>OpenShipSafe.icns</string>
  <key>CFBundleIdentifier</key><string>com.precisionailabs.openship-safe</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>OpenShip Safe</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.developer-tools</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
PLIST
codesign --force --deep --sign - "$app"
echo "installed $app"
