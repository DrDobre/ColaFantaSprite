#!/usr/bin/env bash
# Legt auf einem Proxmox-VE-Host (ab 7.2) eine Home-Assistant-OS-VM an und startet sie.
# Ausführen als root in der Proxmox-Shell:
#   bash create-haos-vm.sh
# Einstellungen per Umgebungsvariable überschreibbar, z. B.:
#   VMID=200 STORAGE=local-zfs DISK_SIZE=64G bash create-haos-vm.sh
set -euo pipefail

VMID="${VMID:-$(pvesh get /cluster/nextid)}"
VM_NAME="${VM_NAME:-homeassistant}"
STORAGE="${STORAGE:-local-lvm}"   # Speicher für Disk und EFI-Disk
BRIDGE="${BRIDGE:-vmbr0}"
CORES="${CORES:-2}"
MEMORY="${MEMORY:-4096}"          # MB
DISK_SIZE="${DISK_SIZE:-32G}"
HAOS_VERSION="${HAOS_VERSION:-}"  # leer = neueste stabile Version

command -v qm >/dev/null || { echo "Fehler: 'qm' nicht gefunden. Bitte auf dem Proxmox-Host ausführen."; exit 1; }
[ "$(id -u)" -eq 0 ] || { echo "Fehler: bitte als root ausführen."; exit 1; }
pvesm status --storage "$STORAGE" >/dev/null 2>&1 || { echo "Fehler: Speicher '$STORAGE' existiert nicht. Verfügbar:"; pvesm status; exit 1; }
qm status "$VMID" >/dev/null 2>&1 && { echo "Fehler: VM-ID $VMID ist schon vergeben."; exit 1; }

if [ -z "$HAOS_VERSION" ]; then
  echo "Ermittle neueste Home-Assistant-OS-Version ..."
  HAOS_VERSION="$(curl -fsSL https://api.github.com/repos/home-assistant/operating-system/releases/latest \
    | grep -m1 '"tag_name"' | sed -E 's/.*"tag_name": *"([^"]+)".*/\1/')"
fi
[ -n "$HAOS_VERSION" ] || { echo "Fehler: Version konnte nicht ermittelt werden. Setze HAOS_VERSION=..."; exit 1; }
echo "Version: $HAOS_VERSION"

WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT
IMAGE="$WORKDIR/haos_ova-${HAOS_VERSION}.qcow2"
URL="https://github.com/home-assistant/operating-system/releases/download/${HAOS_VERSION}/haos_ova-${HAOS_VERSION}.qcow2.xz"

echo "Lade $URL ..."
curl -fL --progress-bar -o "$IMAGE.xz" "$URL"
echo "Entpacke ..."
xz -d "$IMAGE.xz"

echo "Erstelle VM $VMID ($VM_NAME) ..."
qm create "$VMID" \
  --name "$VM_NAME" \
  --description "Home Assistant OS ${HAOS_VERSION}" \
  --ostype l26 \
  --machine q35 \
  --bios ovmf \
  --cores "$CORES" \
  --cpu host \
  --memory "$MEMORY" \
  --net0 "virtio,bridge=${BRIDGE}" \
  --scsihw virtio-scsi-pci \
  --agent enabled=1 \
  --tablet 0 \
  --onboot 1

qm set "$VMID" --efidisk0 "${STORAGE}:0,efitype=4m,pre-enrolled-keys=0"
qm set "$VMID" --scsi0 "${STORAGE}:0,import-from=${IMAGE},discard=on,ssd=1"
qm set "$VMID" --boot order=scsi0
qm resize "$VMID" scsi0 "$DISK_SIZE"

echo "Starte VM ..."
qm start "$VMID"

cat <<EOF

Fertig. VM $VMID ($VM_NAME) läuft.
Der erste Start dauert einige Minuten. Danach im Browser öffnen:
  http://homeassistant.local:8123
oder http://<IP-der-VM>:8123  (IP siehe Proxmox -> VM $VMID -> Übersicht,
sobald der QEMU-Agent läuft, oder in deinem Router).
EOF
