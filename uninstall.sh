#!/bin/sh
# hp1020-mac — całkowite usunięcie sterownika.  Użycie: sudo sh uninstall.sh
[ "$(id -u)" -eq 0 ] || { echo "uruchom przez: sudo sh uninstall.sh"; exit 1; }
launchctl bootout system /Library/LaunchDaemons/pl.hp1020mac.firmware.plist 2>/dev/null
rm -f /Library/LaunchDaemons/pl.hp1020mac.firmware.plist /var/run/hp1020-mac.session
lpadmin -x HP_LaserJet_1020 2>/dev/null
rm -f /Library/Printers/PPDs/Contents/Resources/HP-LaserJet-1020-mac.ppd
rm -rf /Library/Printers/hp1020-mac
launchctl kickstart -k system/org.cups.cupsd 2>/dev/null
echo "Sterownik hp1020-mac usunięty. (Log /var/log/hp1020-mac.log zostawiony.)"
