#!/bin/zsh
# Builds a universal WipeLock.app into build/ and zips it into dist/ for a GitHub release.
set -euo pipefail
cd "${0:A:h}/.."

VERSION=1.0.0
APP=build/WipeLock.app
ZIP=dist/WipeLock-$VERSION.zip

rm -rf $APP $ZIP
mkdir -p $APP/Contents/{MacOS,Resources} dist

# One binary per architecture, joined with lipo, so it runs on Apple silicon and Intel.
# macOS 11 Big Sur is the oldest release WipeLock supports.
for ARCH in arm64 x86_64; do
  swiftc -O -target $ARCH-apple-macos11.0 Sources/*.swift -o build/WipeLock-$ARCH
done
lipo -create build/WipeLock-arm64 build/WipeLock-x86_64 -output $APP/Contents/MacOS/WipeLock

# The icon draws the app's own duck and bubbles, so it's rebuilt with them every time
swiftc -parse-as-library scripts/make-icon.swift Sources/{Duck,Effects,Theme,Settings}.swift -o build/make-icon
rm -rf build/AppIcon.iconset
build/make-icon build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o build/AppIcon.icns
cp build/AppIcon.icns $APP/Contents/Resources/AppIcon.icns

# The duck, and the lock screen's display font with its licence (SIL Open Font License)
cp Resources/Fredoka.ttf Resources/OFL.txt Resources/duck.png $APP/Contents/Resources/

# Not LSUIElement: WipeLock has to become the frontmost app to cover the screen and show its alerts.
cat > $APP/Contents/Info.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>WipeLock</string>
  <key>CFBundleDisplayName</key><string>WipeLock</string>
  <key>CFBundleIdentifier</key><string>dev.nakulpatel.wipelock</string>
  <key>CFBundleExecutable</key><string>WipeLock</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>11.0</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.utilities</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSHumanReadableCopyright</key><string>© 2026 Nakul Patel. MIT License.</string>
</dict>
</plist>
PLIST

# Ad-hoc signature: free, and enough for Apple silicon to run it. It isn't notarized,
# so the first open needs Open Anyway in Privacy & Security.
codesign --force --deep --sign - $APP
# --norsrc leaves out this Mac's extended attributes, which would unzip as stray ._ files
ditto -c -k --norsrc --keepParent $APP $ZIP

echo "Built $APP and $ZIP"
echo "macOS ties Accessibility access to the signature, which changes with every build."
echo "If an earlier build was allowed, reset it and allow this one when it asks:"
echo "  tccutil reset Accessibility dev.nakulpatel.wipelock"
