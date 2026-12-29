#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../WindowsClient"
app="$PWD/target/Sill Viewer.app"
bin="$app/Contents/MacOS/SillViewer"
case "${1:-}" in
  ""|--build|--verify|--debug|--logs|--telemetry) ;;
  *) echo "Usage: $0 [--build|--verify|--debug|--logs|--telemetry]" >&2; exit 2 ;;
esac

cargo build --locked --release --target-dir "$PWD/target" -p sill-app
if [[ -x "$bin" ]]; then
  pkill -x -f "$bin" || true
fi
mkdir -p "$(dirname "$bin")" "$app/Contents/Resources"
cp target/release/Sill "$bin"
cp crates/sill-app/assets/AppIcon-256.png "$app/Contents/Resources/AppIcon.png"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key><string>com.yravg.sill.viewer</string>
  <key>CFBundleName</key><string>Sill Viewer</string>
  <key>CFBundleExecutable</key><string>SillViewer</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleIconFile</key><string>AppIcon.png</string>
  <key>CFBundleVersion</key><string>$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml)</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSLocalNetworkUsageDescription</key><string>Sill Viewer finds and connects to Macs running Sill on your network.</string>
  <key>NSBonjourServices</key><array><string>_sill._tcp</string></array>
</dict>
</plist>
PLIST
# Finder can attach metadata to a previously opened bundle in Documents.
xattr -cr "$app"
codesign --force --sign - "$app"
codesign --verify "$app"
if [[ "${1:-}" == --build ]]; then exit 0; fi
if [[ "${1:-}" == --debug ]]; then exec lldb "$bin"; fi
open -n "$app"
case "${1:-}" in
  --verify) sleep 2; pgrep -x SillViewer ;;
  --logs|--telemetry) log stream --predicate 'process == "SillViewer"' ;;
esac
