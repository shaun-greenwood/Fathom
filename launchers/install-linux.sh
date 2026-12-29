#!/usr/bin/env bash
# Fathom launcher for Linux: adds "Fathom" to your applications menu (and, if you like, the desktop),
# opening index.html in its own Chrome / Chromium / Edge / Brave window with the Fathom icon.
#
#   ./install-linux.sh              install (or update) the launcher
#   ./install-linux.sh --desktop    also put an icon on the desktop
#   ./install-linux.sh --uninstall  remove it
#
# Nothing here needs root. Set FATHOM_BROWSER=/path/to/browser to choose the browser yourself.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/.." && pwd)"
app="$root/index.html"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
apps="$data/applications"
icons="$data/icons/hicolor"
entry="$apps/fathom.desktop"
profile="$data/fathom/browser-profile"

say(){ printf '%s\n' "$*"; }
warn(){ printf '\n! %s\n' "$*" >&2; }

refresh(){
  command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database -q "$apps" 2>/dev/null || true
  command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -q -t "$icons" 2>/dev/null || true
}

if [ "${1:-}" = "--uninstall" ]; then
  rm -f "$entry" "$icons/512x512/apps/fathom.png" "$icons/scalable/apps/fathom.svg"
  desk="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
  rm -f "$desk/fathom.desktop"
  refresh
  say "Fathom launcher removed. Its browser profile (saved settings and calibrations) is kept in:"
  say "  $profile"
  say "Delete that folder too if you want them gone."
  exit 0
fi

[ -f "$app" ] || { warn "Can't find $app. Keep this script in the launchers folder next to index.html."; exit 1; }

# -- a browser that supports Web Serial (Chromium-based); Firefox can't talk to the instruments
browser="${FATHOM_BROWSER:-}"
if [ -z "$browser" ]; then
  for b in google-chrome google-chrome-stable chromium chromium-browser microsoft-edge microsoft-edge-stable brave-browser brave; do
    if command -v "$b" >/dev/null 2>&1; then browser="$(command -v "$b")"; break; fi
  done
fi
if [ -z "$browser" ]; then
  warn "No Chrome, Chromium, Edge or Brave found. Fathom needs one of them to connect to a NanoVNA or tinySA
  (Firefox doesn't support Web Serial). Install one, or run: FATHOM_BROWSER=/path/to/browser $0"
  exit 1
fi

# -- the page's address: a file:// URL, with anything unusual in the path percent-encoded
urlenc(){ local s="$1" o="" c i; for ((i=0;i<${#s};i++)); do c="${s:i:1}"; case "$c" in [a-zA-Z0-9/._~-]) o+="$c";; *) o+="$(printf '%%%02X' "'$c")";; esac; done; printf '%s' "$o"; }
url="file://$(urlenc "$app")"

# -- icons
mkdir -p "$apps" "$icons/512x512/apps" "$icons/scalable/apps" "$profile"
cp "$root/icons/icon-512.png" "$icons/512x512/apps/fathom.png"
cp "$root/icons/fathom.svg" "$icons/scalable/apps/fathom.svg"

q(){ printf '"%s"' "$(printf '%s' "$1" | sed 's/[\\"`$]/\\&/g')"; }   # quote an argument for Exec=
# -- the Exec= line. The desktop-entry spec reserves % for field codes, so a literal % is written %%.
exec_line="$(q "$browser") --app=$url --class=Fathom --user-data-dir=$(q "$profile") --no-first-run --no-default-browser-check"
exec="${exec_line//%/%%}"

# -- the menu entry. Its own browser profile makes Fathom a separate window with its own taskbar icon
#    (the --class / StartupWMClass pair), and keeps its settings and calibrations in one place.
cat > "$entry" <<EOF
[Desktop Entry]
Type=Application
Version=1.5
Name=Fathom
GenericName=RF analyser
Comment=NanoVNA and tinySA analyser in your browser
Exec=$exec
Icon=fathom
Terminal=false
Categories=Science;Electronics;Engineering;HamRadio;
Keywords=NanoVNA;tinySA;VNA;network analyser;spectrum analyser;antenna;RF;
StartupNotify=true
StartupWMClass=Fathom
EOF
chmod 644 "$entry"

if [ "${1:-}" = "--desktop" ]; then
  desk="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
  if [ -d "$desk" ]; then
    cp "$entry" "$desk/fathom.desktop"; chmod 755 "$desk/fathom.desktop"
    command -v gio >/dev/null 2>&1 && gio set "$desk/fathom.desktop" metadata::trusted true 2>/dev/null || true
    say "Desktop icon: $desk/fathom.desktop (if it shows as untrusted, right-click it and choose Allow Launching)."
  else
    warn "No desktop folder found, so only the menu entry was made."
  fi
fi
refresh

say "Fathom added to your applications menu."
say "  Browser: $browser"
say "  Page:    $app"

# -- things that commonly stop a connection
case "$browser" in
  */snap/*|/snap/*) warn "This browser is the Snap version. To reach the NanoVNA it may need:  sudo snap connect ${browser##*/}:raw-usb
  and it can only open files in your home folder (not hidden folders), so keep Fathom there." ;;
esac
if [ -e /usr/bin/flatpak ] && printf '%s' "$browser" | grep -q flatpak; then
  warn "This browser is a Flatpak, which usually can't reach serial ports. A Chrome or Chromium from your distribution's packages is more reliable."
fi
grp=""; for g in dialout uucp; do getent group "$g" >/dev/null 2>&1 && { grp="$g"; break; }; done
if [ -n "$grp" ] && ! id -nG "$USER" | tr ' ' '\n' | grep -qx "$grp"; then
  warn "Your user isn't in the '$grp' group, so the browser may not be allowed to open the NanoVNA's serial port.
  Fix it once with:  sudo usermod -aG $grp $USER   then log out and back in."
fi
