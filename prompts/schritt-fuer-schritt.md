# Prompts für Claude auf claude-vm – nacheinander schicken

## Prompt 1 – Start und Home Assistant
Hallo! Du läufst auf claude-vm in meinem Heimnetz. Ich kenne mich mit Home Assistant kaum aus.
Erkläre alles in einfachem Deutsch und sag mir genau, wo ich klicken muss, wenn ich etwas selbst tun soll.

Regeln:
- Öffne keine Ports nach außen: keine Portfreigaben am Router, kein UPnP, keine Tunnel (Cloudflare, ngrok o. ä.),
  keine Fernzugriffs-Dienste. Alles bleibt im lokalen Netz.
- Frag mich, bevor du etwas löschst, eine VM anlegst oder Geräte aus Apple Home entfernst.
- Zugangsschlüssel nie im Chat ausgeben und in keine Datei im Repo schreiben.

Vorlagen: GitHub-Repo DrDobre/ColaFantaSprite, Branch claude/awesome-cray-infiih. Klone es (README.md erklärt alles,
prompts/claude-vm-homeassistant.md ist der Gesamtplan).

Aufgabe jetzt:
1. Prüfe, ob Home Assistant im Netz läuft (http://homeassistant.local:8123, sonst im Netz suchen).
2. Prüfe, ob du meinen Proxmox per SSH erreichst. Wenn nicht, hilf mir Schritt für Schritt, einen SSH-Schlüssel einzurichten.
3. Falls es noch keinen Home Assistant gibt: Lege ihn mit proxmox/create-haos-vm.sh auf dem Proxmox an
   (vorher fragen, Speicher mit `pvesm status` prüfen) und führe mich durch die Ersteinrichtung im Browser.
4. Führe mich durch das Anlegen eines langlebigen Zugriffstokens (Profil -> Sicherheit) und lass mich es in
   ~/.config/homeassistant/token speichern (chmod 600). Prüfe damit, dass du die Home-Assistant-API erreichst.
5. Binde Home Assistant per MCP in Claude Code ein (Integration "Model Context Protocol Server", lokale Adresse,
   Token aus der Datei; Endpunkt und Transport laut aktueller Home-Assistant-Doku).
Melde am Ende: was erledigt ist, was fehlt, was ich tun muss.

## Prompt 2 – Lampen
Weiter mit den Lampen. Sie sind derzeit in Apple Home:
Kammer, Flur, Küche (Lampe), Badezimmer (Lampe), Wohnzimmer (Leuchte und Nachtlicht).
1. Finde heraus, welche schon in Home Assistant sind und wie die übrigen eingebunden werden
   (Matter, HomeKit-Gerät oder Hersteller-Integration). Sag mir genau, was ich in der Home-App am iPhone tun muss.
2. Lege die Bereiche Kammer, Flur, Küche, Badezimmer, Wohnzimmer an und ordne die Lampen zu.
3. Gib die Lampen für Assist frei.
4. Teste: jede Lampe einmal an und aus. Ich sage dir, ob es geklappt hat.

## Prompt 3 – Mikrofon und Sprachassistent
Jetzt die Sprachsteuerung. Die Webcam Logitech C920 steckt am Proxmox-Server und dient als Mikrofon.
1. Reiche sie mit proxmox/webcam-durchreichen.sh an die Home-Assistant-VM durch (vorher fragen, die VM startet neu).
2. Installiere und starte die Add-ons openWakeWord, Speech-to-Phrase, Piper und Assist Microphone
   (Audio-Eingang C920, Rauschunterdrückung und automatische Verstärkung an).
3. Lege einen deutschen Sprachassistenten an: Speech-to-Phrase, Piper, Aktivierungswort "Hey Jarvis", als bevorzugt.

## Prompt 4 – Sprachbefehle
Zum Schluss die Sprachbefehle.
1. Lege homeassistant/sprachsteuerung.yaml als Automation an und lade die Automationen neu.
2. Teste über die Conversation-API (Sprache de): "Wohnzimmer Leuchte an", "Wohnzimmer Leuchte aus",
   "Nachtlicht an", "Nachtlicht aus", "Küche heller", "Küche dunkler", "Alles aus".
   Prüfe danach jeweils den Zustand der Lampe und repariere, was nicht klappt.
3. Sag mir, wie ich es selbst mit der Stimme teste ("Hey Jarvis, Nachtlicht an").
Zum Schluss: Liste alles als erledigt, fehlgeschlagen (mit Grund) oder offen.
