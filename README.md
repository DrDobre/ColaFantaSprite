# Home Assistant auf Proxmox mit Sprachsteuerung

## 1. Home-Assistant-VM anlegen
Proxmox-Weboberfläche -> Knoten -> Shell, `proxmox/create-haos-vm.sh` dorthin kopieren und ausführen:
```bash
bash create-haos-vm.sh          # oder z. B. STORAGE=local-zfs bash create-haos-vm.sh
```
Nach einigen Minuten: http://homeassistant.local:8123 öffnen und Konto anlegen.

## 2. Lampen einbinden
Einstellungen -> Geräte & Dienste. Je nach Lampe z. B. Hue, Matter, HomeKit-Gerät.
Bereiche anlegen und Lampen zuordnen: **Kammer, Flur, Küche, Badezimmer, Wohnzimmer**.
(Matter-Lampen aus Apple Home: in der Home-App -> Lampe -> Einstellungen -> „Kopplungsmodus aktivieren“, Code in Home Assistant eingeben. Reine HomeKit-Lampen vorher aus Apple Home entfernen.)

## 3. Webcam C920 als Mikrofon durchreichen
C920 am Proxmox-Server einstecken, dann in der Proxmox-Shell:
```bash
bash webcam-durchreichen.sh <VM-ID>     # VM-ID siehe: qm list
```

## 4. Add-ons installieren
Einstellungen -> Add-ons -> Add-on-Store, jeweils installieren und starten:
- **openWakeWord** (Aktivierungswort)
- **Speech-to-Phrase** (Spracherkennung, Deutsch)
- **Piper** (Sprachausgabe, Deutsch)
- **Assist Microphone** -> Konfiguration -> Audio: Eingang **C920**, Ausgang ein Lautsprecher (falls vorhanden)

Danach unter Einstellungen -> Geräte & Dienste die gefundenen „Wyoming“-Dienste bestätigen.

## 5. Sprachassistent
Einstellungen -> Sprachassistenten -> Assistent hinzufügen:
Sprache Deutsch, Spracherkennung Speech-to-Phrase, Sprachausgabe Piper, Aktivierungswort openWakeWord (z. B. „Hey Jarvis“).
Als bevorzugten Assistenten markieren.

## 6. Kurze Befehle
`homeassistant/sprachsteuerung.yaml` als neue Automation einfügen (Anleitung steht oben in der Datei).
Danach z. B.: „Hey Jarvis, Wohnzimmer Leuchte an“, „Hey Jarvis, Nachtlicht aus“, „Hey Jarvis, Küche heller“, „Hey Jarvis, Küche dunkler“, „Hey Jarvis, alles aus“.
