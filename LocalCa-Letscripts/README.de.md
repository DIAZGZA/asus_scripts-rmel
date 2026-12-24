<p align="center">
  <img src="assets/logo-panel.svg" alt="LocalCA" width="520">
</p>

<p align="center">
  <a href="README.md">Español</a> ·
  <a href="README.en.md">English</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.it.md">Italiano</a> ·
  <b>Deutsch</b> ·
  <a href="README.pt.md">Português</a>
</p>

# LocalCA · *for Entware Add-ons*

Eine **lokale** Zertifizierungsstelle für dein Netzwerk + ein **Let's-Encrypt**-Client über **DNS-01**, für **ASUSWRT-Merlin**-Router. Sie stellt drei Arten von Zertifikaten aus:

- 🔐 **Client (mTLS)** — identifiziert Geräte/Benutzer mit einer `.p12` (iPhone, Laptop…).
- 🖥️ **Interner Server** — HTTPS für deine LAN-Dienste, signiert von deiner eigenen CA.
- 🌐 **Öffentliches Let's Encrypt** — gültige Zertifikate (inkl. **Wildcard** `*.deinedomain`) ohne Portfreigabe, über die **DNS-01**-Challenge.

Mit automatischer Bereitstellung an einen **Proxy** (Caddy / Nginx Proxy Manager) und einem in die Router-Oberfläche integrierten **Web-Panel**.

---

## ✨ Funktionen

- Eigene Root-CA (Firmware-OpenSSL 3.x, RSA 4096).
- Serverzertifikate mit **SAN** (Wildcard und IP).
- Clientzertifikate als **`.p12`** für mTLS.
- **Sperrung** mit CRL.
- **Let's Encrypt DNS-01** über [`acme.sh`](https://github.com/acmesh-official/acme.sh) — **wählbarer** DNS-Anbieter (Standard **Dynu**; ~150 Anbieter).
- **Automatische Erneuerung** (cron) mit erneuter **Bereitstellung** an den Proxy.
- **Wählbares Proxy-Backend**: `caddy`, `npm` oder `none`.
- **Web-Panel** (Reiter *LocalCA*): Status, ausstellen, sperren, bereitstellen, Root-CA herunterladen.

> [!IMPORTANT]
> **Zum Anwenden von Änderungen Port `:8443` verwenden.** Das Panel ist Teil der Router-Administration. Öffne es **direkt über `:8443`** des Routers (`https://ROUTER-IP:8443`) im LAN oder per VPN. Über einen Reverse-Proxy auf `:443` kannst du nur **lesen**: Beim Klick auf *Übernehmen* beendet die Firmware die Sitzung (ASUS-Anti-CSRF-Schutz, kein Fehler). Aus Sicherheitsgründen die Router-Administration nicht im Internet veröffentlichen.

## 📋 Voraussetzungen

- ASUS-Router mit **ASUSWRT-Merlin** (SDN-/WiFi7-Firmware unterstützt).
- **Entware** eingebunden (für `acme.sh`).
- `curl` (in der Firmware enthalten).

## 🚀 Installation

Per SSH auf dem Router:

```sh
/usr/sbin/curl -fsL "https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/LocalCa-Letscripts/LocalCA" -o /jffs/scripts/LocalCA && chmod 0755 /jffs/scripts/LocalCA && /jffs/scripts/LocalCA install
```

Öffne anschließend den Reiter **LocalCA** in der Weboberfläche des Routers.

## 🔧 Nutzung (Kommandozeile)

| Befehl | Funktion |
|---|---|
| `LocalCA cainit [Name]` | Erstellt die Root-CA |
| `LocalCA server <cn> [sans]` | Stellt ein Serverzertifikat aus (SAN durch Komma getrennt) |
| `LocalCA client <cn>` | Stellt ein Clientzertifikat + `.p12` aus |
| `LocalCA revoke <cn>` | Sperrt ein Zertifikat und erneuert die CRL |
| `LocalCA list` | Listet die ausgestellten Zertifikate auf |
| `LocalCA rootcrt` | Zeigt die Root-CA (.crt) |
| `LocalCA p12pass <cn>` | Zeigt das `.p12`-Passwort |
| `LocalCA acmeinstall` | Installiert `acme.sh` |
| `LocalCA acmedns dns_dynu <ClientId> <Secret>` | Speichert die DNS-Zugangsdaten (Dynu) |
| `LocalCA acmeissue <Domain> [extra]` | Stellt ein Let's-Encrypt-Zertifikat aus |
| `LocalCA acmerenew` | Erneuert die Let's-Encrypt-Zertifikate |
| `LocalCA proxybackend caddy\|npm\|none` | Wählt das Proxy-Backend |
| `LocalCA deploy <Domain>` | Stellt ein Zertifikat an den Proxy bereit |

### Beispiel: Let's-Encrypt-Wildcard mit Dynu

```sh
LocalCA acmedns dns_dynu DEINE_CLIENT_ID DEIN_SECRET
LocalCA acmeissue example.com '*.example.com'
```

## 🔒 Sicherheit

- Der **private Schlüssel der Root-CA** und die **DNS-API-Zugangsdaten** werden **nur auf dem Router** gespeichert (`/jffs/addons/LocalCA.d`, Rechte `600`).
- Sie werden **niemals** im Panel angezeigt, protokolliert oder an Dritte gesendet.
- Gib die DNS-Zugangsdaten selbst per SSH ein (das Panel fragt nicht danach).

## 📄 Lizenz

[MIT](LICENSE) © 2026 DIAZGZA
