#!/bin/sh
# Rebuilds everything players get, into builds/. Run on a Mac:  tools/build_release.sh
# Needs Godot 4.8 with its export templates, and NSIS (brew install makensis).
set -eu
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
APP="PARADOX The 100th Door"
VERSION=1.0
command -v makensis >/dev/null || { echo "NSIS is missing: brew install makensis"; exit 1; }

rm -rf builds
mkdir -p builds/work/mac builds/work/windows builds/work/dmg
touch builds/.gdignore

"$GODOT" --headless --path . --import
"$GODOT" --headless --path . --export-release "macOS" "builds/work/mac/$APP.app"
"$GODOT" --headless --path . --export-release "Windows Desktop" builds/work/windows/Paradox.exe
[ -d "builds/work/mac/$APP.app" ] && [ -f builds/work/windows/Paradox.exe ] || { echo "Export failed"; exit 1; }
codesign --verify --deep --strict "builds/work/mac/$APP.app"

# Mac: a disk image holding the game and a shortcut to Applications
ditto "builds/work/mac/$APP.app" "builds/work/dmg/$APP.app"
ln -s /Applications builds/work/dmg/Applications
hdiutil create -quiet -volname "$APP" -srcfolder builds/work/dmg -fs HFS+ -format UDZO "builds/PARADOX-The-100th-Door-$VERSION-Mac.dmg"

# Windows: Setup.exe
(cd tools/installer && makensis -V2 -DSRC="$PWD/../../builds/work/windows" -DOUT="$PWD/../../builds/PARADOX-The-100th-Door-$VERSION-Windows-Setup.exe" windows.nsi)

cp "docs/HOW_TO_OPEN.txt" "builds/How to open.txt"
cp docs/store/cover_630x500.png assets/icons/icon.png builds/
rm -rf builds/work/dmg
echo
ls -lh builds
