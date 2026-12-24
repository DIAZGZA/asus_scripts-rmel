<p align="center">
  <img src="assets/logo-panel.svg" alt="LocalCA" width="520">
</p>

<p align="center">
  <a href="README.md">Español</a> ·
  <a href="README.en.md">English</a> ·
  <a href="README.fr.md">Français</a> ·
  <b>Italiano</b> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a>
</p>

# LocalCA · *for Entware Add-ons*

Un'autorità di certificazione **locale** per la tua rete + un client **Let's Encrypt** tramite **DNS-01**, per router **ASUSWRT-Merlin**. Emette tre tipi di certificati:

- 🔐 **Client (mTLS)** — identifica dispositivi/utenti con un `.p12` (iPhone, portatile…).
- 🖥️ **Server interno** — HTTPS per i servizi della tua LAN firmati dalla tua CA.
- 🌐 **Let's Encrypt pubblico** — certificati validi (incluso **wildcard** `*.tuodominio`) senza aprire porte, con la sfida **DNS-01**.

Con distribuzione automatica a un **proxy** (Caddy / Nginx Proxy Manager) e un **pannello web** integrato nell'interfaccia del router.

---

## ✨ Caratteristiche

- CA radice propria (OpenSSL 3.x del firmware, RSA 4096).
- Certificati server con **SAN** (wildcard e IP).
- Certificati client in formato **`.p12`** per mTLS.
- **Revoca** con CRL.
- **Let's Encrypt DNS-01** tramite [`acme.sh`](https://github.com/acmesh-official/acme.sh) — provider DNS **selezionabile** (predefinito **Dynu**; ~150 provider).
- **Rinnovo automatico** (cron) con **ridistribuzione** al proxy.
- **Backend proxy selezionabile**: `caddy`, `npm` o `none`.
- **Pannello web** (scheda *LocalCA*): stato, emettere, revocare, distribuire, scaricare la CA radice.

> [!IMPORTANT]
> **Usa la porta `:8443` per applicare le modifiche.** Il pannello fa parte dell'amministrazione del router. Aprilo **direttamente sulla `:8443`** del router (`https://IP-DEL-ROUTER:8443`) nella LAN o via VPN. Tramite un reverse proxy sulla `:443` potrai solo **leggere**: cliccando *Applica* il firmware chiude la sessione (protezione anti-CSRF di ASUS, non è un errore). Per sicurezza, non pubblicare l'amministrazione del router su internet.

## 📋 Requisiti

- Router ASUS con **ASUSWRT-Merlin** (firmware SDN / WiFi7 compatibile).
- **Entware** montato (per `acme.sh`).
- `curl` (incluso nel firmware).

## 🚀 Installazione

Via SSH sul router:

```sh
/usr/sbin/curl -fsL "https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/LocalCa-Letscripts/LocalCA" -o /jffs/scripts/LocalCA && chmod 0755 /jffs/scripts/LocalCA && /jffs/scripts/LocalCA install
```

Poi apri la scheda **LocalCA** nell'interfaccia web del router.

## 🔧 Uso (riga di comando)

| Comando | Cosa fa |
|---|---|
| `LocalCA cainit [nome]` | Crea la CA radice |
| `LocalCA server <cn> [sans]` | Emette un certificato server (SAN separati da virgola) |
| `LocalCA client <cn>` | Emette un certificato client + `.p12` |
| `LocalCA revoke <cn>` | Revoca un certificato e rigenera la CRL |
| `LocalCA list` | Elenca i certificati emessi |
| `LocalCA rootcrt` | Mostra la CA radice (.crt) |
| `LocalCA p12pass <cn>` | Mostra la password del `.p12` |
| `LocalCA acmeinstall` | Installa `acme.sh` |
| `LocalCA acmedns dns_dynu <ClientId> <Secret>` | Salva le credenziali DNS (Dynu) |
| `LocalCA acmeissue <dominio> [extra]` | Emette un certificato Let's Encrypt |
| `LocalCA acmerenew` | Rinnova i certificati Let's Encrypt |
| `LocalCA proxybackend caddy\|npm\|none` | Sceglie il backend proxy |
| `LocalCA deploy <dominio>` | Distribuisce un certificato al proxy |

### Esempio: wildcard Let's Encrypt con Dynu

```sh
LocalCA acmedns dns_dynu TUO_CLIENT_ID TUO_SECRET
LocalCA acmeissue example.com '*.example.com'
```

## 🔒 Sicurezza

- La **chiave privata della CA radice** e le **credenziali API DNS** sono salvate **solo sul router** (`/jffs/addons/LocalCA.d`, permessi `600`).
- Non vengono **mai** mostrate nel pannello, né registrate nei log, né inviate a terzi.
- Inserisci tu stesso le credenziali DNS via SSH (il pannello non le chiede).

## 📄 Licenza

[MIT](LICENSE) © 2026 DIAZGZA
