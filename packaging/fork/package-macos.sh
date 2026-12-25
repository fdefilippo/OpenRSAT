#!/bin/bash
# Create a universal application (Intel and Apple Silicon) and its .dmg.
set -euo pipefail
. "$(dirname "$0")/env.sh"
cd "$ROOT"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
contents=$work/dmg/$APP.app/Contents
mkdir -p "$contents/MacOS/lib" "$contents/Resources/locale" "$DIST"

lipo -create -output "$contents/MacOS/$APP" bin/macosx-intel/OpenRSAT bin/macosx-arm64/OpenRSAT
chmod 755 "$contents/MacOS/$APP"
for po in languages/OpenRSAT.*.po; do
  cp "$po" "$contents/Resources/locale/$APP.${po#languages/OpenRSAT.}"
done
cp LICENSE bin/openssl-macos/OpenSSL-LICENSE.txt "$contents/Resources/"
cp bin/openssl-macos/*.dylib "$contents/MacOS/lib/"

icons=$work/app.iconset
mkdir "$icons"
for size in 16 32 128 256 512; do
  sips -z $size $size assets/icons/OpenRSAT_512.png --out "$icons/icon_${size}x$size.png" >/dev/null
done
iconutil -c icns -o "$contents/Resources/app.icns" "$icons"

cat > "$contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>$APP</string>
  <key>CFBundleIdentifier</key><string>io.github.$SUFFIX.openrsat</string>
  <key>CFBundleName</key><string>$APP</string>
  <key>CFBundleDisplayName</key><string>$APP</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$BASE_VERSION</string>
  <key>CFBundleVersion</key><string>$BUILD_NUMBER</string>
  <key>CFBundleIconFile</key><string>app.icns</string>
  <key>LSMinimumSystemVersion</key><string>11.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
P
plutil -lint "$contents/Info.plist"

# Ad hoc signature: Apple Silicon does not run unsigned code
codesign --force --sign - "$contents"/MacOS/lib/*.dylib
codesign --force --deep --sign - "$work/dmg/$APP.app"
codesign --verify --deep --strict "$work/dmg/$APP.app"

ln -s /Applications "$work/dmg/Applications"
hdiutil create -quiet -ov -format UDZO -volname "$APP" -srcfolder "$work/dmg" \
  "$DIST/$APP-$VERSION-macos-universal.dmg"
