#!/bin/sh
# hp1020-mac 2.0 — native HP LaserJet 1020 driver for macOS on Apple Silicon
# Natywny sterownik HP LaserJet 1020 dla macOS na procesorach Apple M
#
# Usage / Użycie (Terminal, w folderze z tym plikiem):   sudo sh install.sh
# Safe to run again to update / Można uruchomić ponownie, by zaktualizować.
set -e

VERSION="2.0"
DIR="$(cd "$(dirname "$0")" && pwd)"
DEST="/Library/Printers/hp1020-mac"
PPD_DEST="/Library/Printers/PPDs/Contents/Resources/HP-LaserJet-1020-mac.ppd"
PLIST="/Library/LaunchDaemons/pl.hp1020mac.firmware.plist"
QUEUE="HP_LaserJet_1020"
BUILD="$(mktemp -d /tmp/hp1020-mac.XXXXXX)"
trap 'rm -rf "$BUILD"' EXIT

say() { printf '\n==> %s\n' "$1"; }
die() { printf '\nERROR / BŁĄD: %s\n' "$1" >&2; exit 1; }

echo "hp1020-mac $VERSION"
[ "$(id -u)" -eq 0 ] || die "run with / uruchom przez:  sudo sh install.sh"
[ "$(uname -m)" = "arm64" ] || echo "Note: not Apple Silicon — building anyway."
xcode-select -p >/dev/null 2>&1 || die "Command Line Tools missing. Run:  xcode-select --install   then run this script again."

say "1/6 Building filter / Kompilacja filtra"
CFLAGS="-O2 -Wall -Wno-deprecated-declarations -I$DIR"
SRC="$DIR/rastertozjs.c $DIR/jbig.c $DIR/jbig_ar.c"
built=""
for extra in "" "-DHP1020_NO_PPD"; do
  for libs in "-lcups" "-lcups -lcupsimage"; do
    if clang $CFLAGS $extra -o "$BUILD/rastertozjs" $SRC $libs 2>>"$BUILD/cc.log"; then
      built="$extra $libs"; break 2
    fi
  done
done
[ -n "$built" ] || { cat "$BUILD/cc.log"; die "build failed / kompilacja nie powiodła się"; }
case "$built" in *NO_PPD*) echo "   Note: built without PPD defaults (older API missing) — options still work from the print dialog.";; esac
file "$BUILD/rastertozjs"

say "2/6 Firmware (sihp1020.dl)"
clang -O2 -w -o "$BUILD/arm2hpdl" "$DIR/arm2hpdl.c"
"$BUILD/arm2hpdl" "$DIR/sihp1020.img" > "$BUILD/sihp1020.dl"
[ -s "$BUILD/sihp1020.dl" ] || die "firmware conversion failed"
echo "   $(wc -c < "$BUILD/sihp1020.dl" | tr -d ' ') bytes"

say "3/6 Installing to $DEST"
mkdir -p "$DEST"
install -o root -g wheel -m 755 "$BUILD/rastertozjs"      "$DEST/rastertozjs"
install -o root -g wheel -m 644 "$BUILD/sihp1020.dl"      "$DEST/sihp1020.dl"
install -o root -g wheel -m 755 "$DIR/hp1020-firmware.sh" "$DEST/hp1020-firmware.sh"
install -o root -g wheel -m 755 "$DIR/uninstall.sh"       "$DEST/uninstall.sh"
echo "$VERSION" > "$DEST/VERSION"
codesign --force --sign - "$DEST/rastertozjs" >/dev/null 2>&1 || true
mkdir -p "$(dirname "$PPD_DEST")"
install -o root -g wheel -m 644 "$DIR/HP-LaserJet-1020-mac.ppd" "$PPD_DEST"

say "4/6 Restarting CUPS / Restart systemu druku"
launchctl kickstart -k system/org.cups.cupsd 2>/dev/null || true
sleep 3

say "5/6 Printer queue / Kolejka drukarki"
if lpstat -p "$QUEUE" >/dev/null 2>&1; then
  # existing queue: swap in the new PPD, keep the user's settings where possible
  lpadmin -p "$QUEUE" -P "$PPD_DEST"
  echo "   updated existing queue $QUEUE"
else
  URI=$(lpinfo -v 2>/dev/null | awk '/usb:.*LaserJet%201020/ { print $2; exit }')
  if [ -n "$URI" ]; then
    lpadmin -p "$QUEUE" -E -v "$URI" -P "$PPD_DEST" \
            -D "HP LaserJet 1020" -L "USB" -o printer-is-shared=false
    lpadmin -d "$QUEUE" 2>/dev/null || true
    echo "   created $QUEUE → $URI (set as default)"
  else
    echo "   Printer not found on USB. Turn it on, connect it and add it in"
    echo "   System Settings → Printers & Scanners, choosing the driver"
    echo "   \"HP LaserJet 1020 hp1020-mac (Apple Silicon)\"."
    echo "   (Drukarka niewidoczna — włącz ją i dodaj w Ustawieniach systemowych.)"
  fi
fi
lpstat -p "$QUEUE" >/dev/null 2>&1 && { cupsenable "$QUEUE"; cupsaccept "$QUEUE"; }

say "6/6 Automatic firmware upload / Automatyczne wgrywanie firmware'u"
install -o root -g wheel -m 644 "$DIR/pl.hp1020mac.firmware.plist" "$PLIST"
launchctl bootout system "$PLIST" 2>/dev/null || true
rm -f /var/run/hp1020-mac.session
launchctl bootstrap system "$PLIST"
sleep 8
tail -n 3 /var/log/hp1020-mac.log 2>/dev/null || true

cat <<'EOF'

==> Done / Gotowe.
Test print:   lp -d HP_LaserJet_1020 /path/to/file.pdf
Options:      lpoptions -p HP_LaserJet_1020 -l
Logs:         /var/log/hp1020-mac.log   /var/log/cups/error_log
Uninstall:    sudo sh /Library/Printers/hp1020-mac/uninstall.sh
EOF
