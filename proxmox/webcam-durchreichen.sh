#!/usr/bin/env bash
# Reicht die Logitech C920 (Mikrofon) vom Proxmox-Host an die Home-Assistant-VM durch.
# Ausführen in der Proxmox-Shell:  bash webcam-durchreichen.sh <VM-ID>
set -euo pipefail
VMID="${1:-}"
[ -n "$VMID" ] || { echo "Aufruf: bash $0 <VM-ID>   (VM-IDs siehe: qm list)"; qm list; exit 1; }
qm status "$VMID" >/dev/null 2>&1 || { echo "Fehler: VM $VMID gibt es nicht."; qm list; exit 1; }

LINE="$(lsusb | grep -i 'c920' | head -n1 || true)"
[ -n "$LINE" ] || { echo "Fehler: Keine C920 gefunden. Ist sie am Proxmox-Server eingesteckt? Gefundene Geräte:"; lsusb; exit 1; }
USBID="$(echo "$LINE" | grep -oE '[0-9a-f]{4}:[0-9a-f]{4}' | head -n1)"
echo "Gefunden: $LINE"

# ersten freien USB-Platz der VM wählen
for i in 0 1 2 3 4; do
  if ! qm config "$VMID" | grep -q "^usb$i:"; then SLOT="usb$i"; break; fi
  if qm config "$VMID" | grep -q "^usb$i:.*host=$USBID"; then echo "Ist schon als usb$i durchgereicht."; exit 0; fi
done
[ -n "${SLOT:-}" ] || { echo "Fehler: kein freier USB-Platz an VM $VMID."; exit 1; }

qm set "$VMID" "-$SLOT" "host=$USBID"
echo "Durchgereicht als $SLOT. Starte VM neu ..."
qm reboot "$VMID" || qm start "$VMID"
echo "Fertig. In Home Assistant: Add-on 'Assist Microphone' -> Konfiguration -> Audio -> C920 als Eingang wählen."
