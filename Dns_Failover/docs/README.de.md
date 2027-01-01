<p align="center"><img src="../assets/logo.png" alt="DNS FaiLover" width="460"/></p>

<p align="center">
<a href="../README.md">Español</a> ·
<a href="README.en.md">English</a> ·
<a href="README.fr.md">Français</a> ·
<a href="README.it.md">Italiano</a> ·
<a href="README.de.md">Deutsch</a> ·
<a href="README.pt.md">Português</a>
</p>

# DNS FaiLover

Ein zweiter **DDNS**-Anbieter mit **gesundheitsbasiertem DNS‑Failover** für **Asuswrt‑Merlin**-Router. Teil des Hubs [`asus_scripts-rmel`](https://github.com/DIAZGZA/asus_scripts-rmel): fügt der Router‑Oberfläche einen eigenen Tab hinzu.

Er tut zweierlei zugleich:

- **Anbieter‑Redundanz** — veröffentlicht deine öffentliche IP bei einem **zweiten** DNS/DDNS‑Anbieter, sodass deine Domain weiterhin auflöst, falls der DNS deines Hauptanbieters (z. B. Dynu) ausfällt.
- **Gesundheits‑Failover** — überwacht ein Ziel (deinen Haupt‑Standort oder ‑Dienst) und schaltet den DNS‑Eintrag bei **Ausfall** auf eine **Ersatz‑IP** um (z. B. die öffentliche IP deines anderen Hauses, das die Dienste über das VPN erreicht). Erholt sich das Primäre, wird automatisch zurückgeschaltet.

Er integriert sich mit **[LocalCA](https://github.com/DIAZGZA/asus_scripts-rmel)**: liest Domain und IP daraus, kann es bei der Umschaltung bitten, das **Wildcard‑Zertifikat bereitzustellen und Caddy neu zu laden**, und schreibt eine **Statusdatei**, damit LocalCA/das Panel anzeigen, welcher Standort bedient.

## Anbieterliste

Stützt sich für eine breite Liste auf **inadyn** (in Asuswrt‑Merlin enthalten), plus einen **eigenen Treiber für Gandi LiveDNS**:

`Dynu` · `Cloudflare` · `DuckDNS` · `No‑IP` · `FreeDNS (afraid.org)` · `DynDNS / dyndns2` · `Google Domains` · `OVH` · `deSEC` · `DNSExit` · `DNS‑O‑Matic` · `dynv6` · `SPDYN` · `Strato` · `ZoneEdit` · `easyDNS` · `nsupdate.info` · `freemyip` · `ChangeIP` · **`Gandi LiveDNS`** · `Benutzerdefiniert (dyndns2)`

## Voraussetzungen

- ASUS‑Router mit **Asuswrt‑Merlin** und **Entware** (`/opt`), mit dem Hub `asus_scripts-rmel`.
- **inadyn** (in Merlin enthalten) für alle Anbieter außer Gandi.
- Ein Konto beim gewählten zweiten DDNS/DNS‑Anbieter.
- *(Optional, aber empfohlen)* das **LocalCA**-Addon für die Zertifikatsintegration.

## Installation

Per SSH auf dem Router (wie der Rest des Hubs):

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Dns_Failover/instalar.sh | sh
```

Dann die Router‑Oberfläche öffnen → Seitenmenü → Tab **„DNS FaiLover“**. Beim ersten Mal mit **Strg+F5** neu laden.

## Konfiguration (im Panel)

| Feld | Was es ist |
|---|---|
| **Modus** | *Beides* (Redundanz + Failover), nur *Redundanz* oder nur *Failover*. |
| **DDNS‑Anbieter** | Der zweite Anbieter (Liste oben). |
| **Host / FQDN** | Der beim Anbieter zu aktualisierende Name. |
| **Benutzer / ID / Zone** und **Passwort / Token / API‑Key** | Anbieter‑Zugangsdaten (der Panel‑Hinweis sagt, was wohin gehört). **Nur auf dem Router** gespeichert (`dnsfailover.conf`, `600`). |
| **Extra** | Für Gandi deine Basis‑Domain; für *Benutzerdefiniert* die `dyndns2`‑Parameter von inadyn. |
| **Zu überwachendes Ziel** | Was geprüft wird, um zu wissen, ob das Primäre lebt: eine URL, ein Host (Ping) oder `Host:Port`. |
| **Ersatz‑IP** | Bei Ausfall zu veröffentlichende IP (meist die öffentliche IP des anderen Standorts). |
| **Primäre IP** | Optional; leer = automatische öffentliche (WAN‑)IP des Routers. |
| **Zertifikat mit LocalCA bereitstellen** | Bei Umschaltung LocalCA bitten, das Zertifikat bereitzustellen und Caddy neu zu laden. |

Die Schaltfläche **Jetzt testen** veröffentlicht sofort und meldet das Ergebnis. Der **Watchdog** (Cron, alle 5 Min.) überwacht die Gesundheit und schaltet selbstständig um.

## So funktioniert das Failover zwischen zwei Standorten

Installiere es auf **jedem Router** (z. B. Haus A und Haus B). Setze auf jedem das *zu überwachende Ziel* auf den Dienst des **anderen** Standorts und die *Ersatz‑IP* auf die **eigene**. Erkennt ein Standort, dass der Haupt‑Standort ausgefallen ist, veröffentlicht er seine IP beim zweiten DNS, sodass die Domain auf den noch laufenden Standort auflöst (der die Dienste des ausgefallenen über das VPN erreicht). Nach der Erholung kehrt das DNS zum Haupt‑Standort zurück.

## Sicherheit

- Anbieter‑Zugangsdaten werden **nur auf dem Router** gespeichert, in `dnsfailover.conf` mit `600`, und verlassen ihn nur Richtung des gewählten Anbieters.
- Das Panel zeigt gespeicherte Schlüssel nie an (nur, dass sie existieren).

## Deinstallation

Auf dem Router: `dnsfailover.sh desinstalar` (oder über amtm). Entfernt Tab und Cron; die Konfiguration in `/jffs/addons/dnsfailover` bleibt für eine Neuinstallation erhalten (bei Bedarf manuell löschen).

## Haftungsausschluss

Persönliches Projekt, ohne Verbindung zu ASUS oder den genannten DNS‑Anbietern. Nutzung auf eigene Gefahr.

---
<p align="right"><sub>DIAZGZA · asus_scripts-rmel</sub></p>
