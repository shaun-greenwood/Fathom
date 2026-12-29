#!/usr/bin/env bash
# Fathom launcher for macOS: makes ~/Applications/Fathom.app, which opens index.html in its own
# Chrome / Edge / Brave window with the Fathom icon. Drag it to the Dock if you like.
#
#   ./install-macos.sh              install (or update)
#   ./install-macos.sh --uninstall  remove it
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/.." && pwd)"
app="$root/index.html"
dest="$HOME/Applications/Fathom.app"
profile="$HOME/Library/Application Support/Fathom/browser-profile"

if [ "${1:-}" = "--uninstall" ]; then
  rm -rf "$dest"; echo "Removed $dest (settings kept in: $profile)"; exit 0
fi
[ -f "$app" ] || { echo "Can't find $app. Keep this script in the launchers folder next to index.html." >&2; exit 1; }

browser=""
for b in "Google Chrome" "Microsoft Edge" "Brave Browser" "Chromium"; do
  if [ -d "/Applications/$b.app" ] || [ -d "$HOME/Applications/$b.app" ]; then browser="$b"; break; fi
done
[ -n "$browser" ] || { echo "Install Chrome, Edge or Brave first: Fathom needs one of them to connect to the instruments (Safari doesn't support Web Serial)." >&2; exit 1; }

url="file://$(python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$app" 2>/dev/null || printf '%s' "$app" | sed 's/ /%20/g')"

mkdir -p "$dest/Contents/MacOS" "$dest/Contents/Resources" "$profile"
cat > "$dest/Contents/MacOS/Fathom" <<EOF
#!/bin/sh
exec open -na "$browser" --args --app="$url" --user-data-dir="$profile" --no-first-run --no-default-browser-check
EOF
chmod 755 "$dest/Contents/MacOS/Fathom"
cat > "$dest/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Fathom</string>
<key>CFBundleDisplayName</key><string>Fathom</string>
<key>CFBundleIdentifier</key><string>local.fathom.launcher</string>
<key>CFBundleExecutable</key><string>Fathom</string>
<key>CFBundleIconFile</key><string>fathom</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>11.0</string>
</dict></plist>
EOF

# the icon: build an .icns from the 512 px PNG with the tools macOS includes
set +e
tmp="$(mktemp -d)"; set_="$tmp/fathom.iconset"; mkdir -p "$set_"
for s in 16 32 128 256 512; do
  sips -z $s $s "$root/icons/icon-512.png" --out "$set_/icon_${s}x${s}.png" >/dev/null 2>&1
  d=$((s*2)); [ $d -le 512 ] && sips -z $d $d "$root/icons/icon-512.png" --out "$set_/icon_${s}x${s}@2x.png" >/dev/null 2>&1
done
cp "$root/icons/icon-512.png" "$set_/icon_512x512@2x.png"
iconutil -c icns "$set_" -o "$dest/Contents/Resources/fathom.icns" >/dev/null 2>&1 || echo "(Couldn't build the icon; the app still works.)"
rm -rf "$tmp"; touch "$dest"
set -e

echo "Made $dest, using $browser. Open it from Applications or Launchpad, or drag it to the Dock."
