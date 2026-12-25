#!/bin/sh
# hp1020-mac — wgrywa firmware do HP LaserJet 1020 po każdym włączeniu/podłączeniu.
# Uruchamiany co kilka sekund przez launchd (pl.hp1020mac.firmware).
# 1020 nie ma firmware'u w pamięci stałej: po każdym włączeniu zasilania
# trzeba go wysłać, inaczej drukarka przyjmuje dane, ale nic nie drukuje.

FW="/Library/Printers/hp1020-mac/sihp1020.dl"
STATE="/var/run/hp1020-mac.session"
LOG="/var/log/hp1020-mac.log"

# Identyfikator bieżącej sesji USB drukarki (vendor 0x03f0 = 1008, product 0x2b17 = 11031).
# Nowa sesja = drukarka właśnie się pojawiła (włączenie lub podłączenie kabla).
SESSION=$(ioreg -r -c IOUSBHostDevice -l -w0 2>/dev/null | awk '
  /\+-o / { if (v == 1008 && p == 11031 && s != "") { print s; exit } v = p = 0; s = "" }
  /"idVendor" = /  { v = $NF }
  /"idProduct" = / { p = $NF }
  /"sessionID" = / { s = $NF }
  END { if (v == 1008 && p == 11031 && s != "") print s }' | head -1)

[ -z "$SESSION" ] && exit 0                       # drukarki nie ma — nic do roboty
[ -f "$STATE" ] && [ "$(cat "$STATE")" = "$SESSION" ] && exit 0   # ta sesja już obsłużona

# Kolejka CUPS podłączona do 1020 (pierwsza pasująca)
QUEUE=$(LANG=C LC_ALL=C lpstat -v 2>/dev/null | awk '/LaserJet%201020/ {
  for (i = 1; i < NF; i++) if ($(i+1) ~ /^[a-z]+:\/\//) { q = $i; sub(/:$/, "", q); print q; exit } }')
if [ -z "$QUEUE" ]; then
  echo "$(date '+%F %T') drukarka wykryta, ale brak kolejki CUPS — pomijam" >> "$LOG"
  exit 0
fi

sleep 2   # chwila na inicjalizację USB po włączeniu
if lp -d "$QUEUE" -o raw -t "HP1020 firmware" "$FW" >/dev/null 2>>"$LOG"; then
  echo "$SESSION" > "$STATE"
  echo "$(date '+%F %T') firmware wysłany do $QUEUE (sesja USB $SESSION)" >> "$LOG"
else
  echo "$(date '+%F %T') BŁĄD wysyłania firmware'u do $QUEUE" >> "$LOG"
fi
