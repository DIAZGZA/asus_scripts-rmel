<p align="center">
  <img src="../assets/logo.svg" width="470" alt="AiMesh Rmel für Asuswrt-Merlin"/>
</p>

<p align="center">
  <b>Erweiterte Verwaltung von AiMesh-Knoten für ASUS-Router mit Asuswrt-Merlin.</b><br>
  Ein eigener Reiter in der Router-Oberfläche, Teil des Hubs <a href="https://github.com/DIAZGZA/asus_scripts-rmel">asus_scripts-rmel</a>.
</p>

<p align="center">
  <a href="../README.md">Español</a> ·
  <a href="README.en.md">English</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.it.md">Italiano</a> ·
  <b>Deutsch</b> ·
  <a href="README.pt.md">Português</a>
</p>

---

## Was es ist

**AiMesh Rmel** fügt der Weboberfläche deines Haupt-Routers (CAP) einen Reiter **„AiMesh"** hinzu, über den du **alle AiMesh-Knoten** des Mesh ansiehst und verwaltest – mit weit mehr Details als die Standardoberfläche.

Der Haupt-Router fragt jeden Knoten per SSH ab (`dbclient`, mit demselben Admin-Benutzer und -Passwort des Netzwerks) und fasst alles in einem einzigen Panel zusammen. Auf den Knoten muss nichts installiert werden.

## Funktionen

| Bereich | Was es zeigt / tut |
|---------|--------------------|
| 🗺️ **Inventar** | IP, MAC, Modell, Firmware, Laufzeit, Temperatur, CPU und RAM jedes Knotens; online / nicht erreichbar |
| 📡 **Mesh pro Band** | Mesh-SSID auf **2,4 / 5 / 6 GHz** |
| 🔗 **Backhaul** | Verbindungsart zum Router (WLAN 5 GHz / 2,4 GHz oder Kabel), **RSSI** und **Rate** der Verbindung ↓/↑ |
| 🧩 **Ethernet-Ports** | Status und Tempo jedes Ports + RX/TX-**Zähler**, **Fehler** und **Kollisionen** (pro Port) |
| 📶 **WLAN-Clients** | Pro Band, mit **Verbindungsrate**, **RSSI**, **Verbindungsdauer**, **RX/TX-Paketen und -Bytes** und **Wiederholungen** pro Gerät |
| 🔌 **Kabel-Clients** | Geräte hinter dem Knoten, mit ihrem **Port** (Anwesenheit; siehe Hinweis) |
| 💾 **USB & Dienste** | Eingehängter USB-Speicher, Entware und aktive Dienste des Knotens |
| ⬆️ **Firmware-Update** | Direktes Flashen eines Knotens mit einem `.pkgtb`-Image vom USB des Routers, mit **Modellprüfung** und überwachtem Neustart |
| 🔄 **Neustart / Re-onboard** | Startet den Knoten neu oder erzwingt die Wiederverbindung des Backhaul |
| 🗄️ **Sicherung** | Packt `/jffs` (mit Rechten) + `nvram` des Knotens und sendet es per **SMB** und/oder **FTP** |
| 📄 **PDF-Bericht** | Exportiert das ganze Panel als PDF aus dem Browser |

> **Hinweis zu Kabel-Clients:** Der Switch dieser Router stellt **keine** Zähler pro Gerät bereit (RX/TX/Kollisionen pro MAC), nur **pro Port**. Daher zeigen Kabelgeräte Anwesenheit und Port, und die Verkehrszähler werden pro Port angegeben (Abschnitt „Ethernet-Ports"). Das ist das Maximum auf dieser Hardware.

## Voraussetzungen

- Ein ASUS-Router mit **Asuswrt-Merlin** als **Haupt-Router (CAP)** eines AiMesh-Netzwerks.
- **Custom Scripts (JFFS)** aktiviert (*Administration → System*).
- **SSH** auf Router und Knoten aktiviert (Port 222) — AiMesh-Knoten teilen es mit dem CAP.
- Die **Admin-Zugangsdaten** des Netzwerks (siehe unten).
- *(Optional)* Ein **USB**-Stick am Router für Firmware-Images und, falls gewünscht, als Sicherungsquelle.

## Installation

Per SSH auf dem **Haupt-Router**:

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Aimesh_Rmel/instalar.sh | sh
```

Öffne dann die Router-Oberfläche und gehe zum Reiter **„AiMesh"**. (Erscheint er nicht, lade mit **Strg + F5** neu.)

## Zugangsdaten

Das Addon braucht Admin-Benutzer und -Passwort des Netzwerks, um mit den Knoten zu sprechen:

- Ist **MerlinAU** installiert, übernimmt es sie automatisch aus dessen Konfiguration.
- Sonst setze sie manuell per SSH:

```sh
/jffs/addons/aimeshrmel/aimesh.sh creds <benutzer> <admin_passwort>
```

Sie werden nur auf dem Router gespeichert, in `aimesh.conf` mit `600`-Rechten. **Sie verlassen den Router nie.**

## Sicherungen (SMB / FTP)

Bearbeite `/jffs/addons/aimeshrmel/aimesh.conf` und füge das gewünschte Ziel hinzu:

```ini
# SMB (Samba / Netzwerkfreigabe)
smb_unc=//192.168.1.10/backups
smb_user=benutzer
smb_pass=passwort
smb_path=aimesh-backup

# FTP
ftp_host=192.168.1.10
ftp_user=benutzer
ftp_pass=passwort
ftp_path=/aimesh-backup
```

Danach erstellt die Schaltfläche **„Backup"** jedes Knotens die Kopie und sendet sie an das konfigurierte Ziel.

## Knoten-Firmware

1. Kopiere das offizielle `.pkgtb`-Image des Knotenmodells auf einen USB-Stick am Router (standardmäßig wird der erste eingehängte USB durchsucht; einstellbar über `fwdir=` in `aimesh.conf`).
2. Im AiMesh-Reiter klappe **„Firmware aktualisieren"** des Knotens auf, wähle das Image und klicke **„Diesen Knoten flashen"**.
3. Das Addon prüft, ob das Image zum Modell passt, meldet sich am Knoten an und lädt es über `upgrade.cgi` hoch. Der Knoten validiert, schreibt und startet neu (~1-2 Min) mit Re-onboarding.

> ⚠️ Das Flashen betrifft nur den gewählten **Knoten**, nie den Haupt-Router. Schalte dennoch während des Vorgangs nichts aus.

## Sicherheit & Datenschutz

- Alles geschieht **in deinem Netzwerk**: Der Router spricht per SSH mit seinen Knoten; nichts wird ins Internet gesendet.
- Zugangsdaten werden nur auf dem Router gespeichert (`aimesh.conf`, `600`-Rechte).
- Der Agent auf jedem Knoten (`nodeagent.sh`) ist **nur lesend**: Er ändert nichts am Knoten.
- Aktionen, die einen Knoten verändern (Neustart, Re-onboard, Flashen, Sicherung), verlangen eine **Bestätigung** und werden in `aimesh.log` protokolliert.

## Deinstallieren

```sh
/jffs/addons/aimeshrmel/aimesh.sh desinstalar
```

## Haftungsausschluss

Persönliches, **inoffizielles** Projekt. *AiMesh*, *ASUS* und *Asuswrt-Merlin* sind Marken ihrer jeweiligen Eigentümer; dieses Addon ist nicht mit ihnen verbunden. Nutzung auf eigene Gefahr.

---

<p align="center"><sub>DIAZGZA · Teil von <a href="https://github.com/DIAZGZA/asus_scripts-rmel">asus_scripts-rmel</a></sub></p>
