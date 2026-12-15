#!/bin/zsh
# Builds dist/KeyFlow.app (release, arm64, ad-hoc signed by default, LSUIElement menubar app).
set -euo pipefail
cd "$(dirname "$0")/.."

swift build -c release --arch arm64

APP="dist/KeyFlow.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
BIN_PATH="$(swift build -c release --arch arm64 --show-bin-path)"
cp "$BIN_PATH/KeyFlow" "$APP/Contents/MacOS/KeyFlow"

if [[ ! -f Resources/AppIcon.icns ]]; then
  mkdir -p Resources
  swift scripts/make-icon.swift Resources/AppIcon.icns || true
fi
[[ -f Resources/AppIcon.icns ]] && cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>KeyFlow</string>
  <key>CFBundleDisplayName</key><string>KeyFlow</string>
  <key>CFBundleIdentifier</key><string>com.keyflow.app</string>
  <key>CFBundleExecutable</key><string>KeyFlow</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
  <key>NSMicrophoneUsageDescription</key><string>KeyFlow needs microphone access to capture your voice and transcribe it 100% locally on your Mac.</string>
  <key>NSAppTransportSecurity</key>
  <dict>
    <key>NSAllowsLocalNetworking</key><true/>
  </dict>
  <key>NSHumanReadableCopyright</key><string>Copyright © 2026 KeyFlow Contributors. MIT License.</string>
</dict>
</plist>
PLIST

SIGN_ID="${KEYFLOW_SIGN_ID:--}"
codesign --force --deep --sign "$SIGN_ID" "$APP"
echo "OK $APP (signed: $SIGN_ID)"
