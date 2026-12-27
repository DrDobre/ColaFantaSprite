Du läufst auf claude-vm in meinem Heimnetz. Richte bitte Home Assistant mit Sprachsteuerung ein.
Vorlagen liegen im GitHub-Repo DrDobre/ColaFantaSprite, Branch claude/awesome-cray-infiih
(README.md, proxmox/, homeassistant/sprachsteuerung.yaml). Klone es zuerst.
Frag mich, bevor du etwas löschst, eine VM neu anlegst oder Geräte aus Apple Home entfernst.
WICHTIG: Öffne keine Ports nach außen. Keine Portfreigaben am Router, kein UPnP, keine Tunnel
(Cloudflare, ngrok o. ä.), keine Fernzugriffs-Dienste. Alles bleibt im lokalen Netz.

1. Bestandsaufnahme
   - Ist Home Assistant erreichbar (http://homeassistant.local:8123 oder per IP)?
   - Erreichst du meinen Proxmox per SSH? Falls kein Schlüssel eingerichtet ist, sag mir, was ich tun muss.
   - Falls es noch keine Home-Assistant-VM gibt: mit proxmox/create-haos-vm.sh anlegen
     (vorher `pvesm status` prüfen und STORAGE passend setzen).

2. Zugriff auf Home Assistant
   - Ich lege in Home Assistant ein langlebiges Zugriffstoken an (Profil -> Sicherheit) und
     speichere es auf claude-vm in ~/.config/homeassistant/token (chmod 600). Lies es von dort,
     gib es nie aus und schreib es in keine Datei im Repo.
   - Richte in Home Assistant die Integration "Model Context Protocol Server" ein und binde sie
     in Claude Code ein (claude mcp add ..., HTTP-Transport, Authorization: Bearer <Token>).
     Prüfe Endpunkt und Transport anhand der aktuellen Home-Assistant-Doku.
   - Sorg dafür, dass die Lampen für Assist freigegeben sind (Einstellungen -> Sprachassistenten -> Freigeben),
     sonst sieht MCP sie nicht.

3. Lampen
   - Meine Lampen sind derzeit in Apple Home: Kammer, Flur, Küche (Lampe), Badezimmer (Lampe),
     Wohnzimmer (Leuchte und Nachtlicht). Finde heraus, welche davon schon in Home Assistant sind
     und wie die übrigen eingebunden werden können (Matter, HomeKit-Gerät, Hersteller-Integration).
     Sag mir, was ich dafür in der Home-App tun muss.
   - Lege die Bereiche Kammer, Flur, Küche, Badezimmer, Wohnzimmer an und ordne die Lampen zu.

4. Mikrofon (Logitech C920 am Proxmox-Server)
   - Mit proxmox/webcam-durchreichen.sh an die Home-Assistant-VM durchreichen.
   - Add-ons installieren und starten: openWakeWord, Speech-to-Phrase, Piper, Assist Microphone
     (dort Audio-Eingang C920, Rauschunterdrückung und automatische Verstärkung an).
   - Sprachassistent auf Deutsch anlegen: Speech-to-Phrase, Piper, Aktivierungswort "Hey Jarvis",
     als bevorzugt markieren.

5. Sprachbefehle
   - homeassistant/sprachsteuerung.yaml als Automation anlegen (z. B. über die REST-API
     /api/config/automation/config/<id> und danach automation.reload).
   - Teste über die Conversation-API (/api/conversation/process, language de):
     "Wohnzimmer Leuchte an", "Wohnzimmer Leuchte aus", "Nachtlicht an", "Nachtlicht aus",
     "Küche heller", "Küche dunkler". Prüfe danach jeweils den Zustand der Lampe.

Zum Schluss: Liste jeden Schritt als erledigt, fehlgeschlagen (mit Grund) oder offen (was ich tun muss).
