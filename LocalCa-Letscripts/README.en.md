<p align="center">
  <img src="assets/logo-panel.svg" alt="LocalCA" width="520">
</p>

<p align="center">
  <a href="README.md">Español</a> ·
  <b>English</b> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.it.md">Italiano</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a>
</p>

# LocalCA · *for Entware Add-ons*

A **local** certificate authority for your network + a **Let's Encrypt** client over **DNS-01**, for **ASUSWRT-Merlin** routers. It issues three kinds of certificates:

- 🔐 **Client (mTLS)** — identify devices/users with a `.p12` (iPhone, laptop…).
- 🖥️ **Internal server** — HTTPS for your LAN services signed by your own CA.
- 🌐 **Public Let's Encrypt** — valid certificates (including **wildcard** `*.yourdomain`) without opening ports, using the **DNS-01** challenge.

With automatic deployment to a **proxy** (Caddy / Nginx Proxy Manager) and a **web panel** built into the router UI.

---

## ✨ Features

- Your own root CA (firmware OpenSSL 3.x, RSA 4096).
- Server certificates with **SAN** (wildcard and IP).
- Client certificates packaged as **`.p12`** for mTLS.
- **Revocation** with CRL.
- **Let's Encrypt DNS-01** via [`acme.sh`](https://github.com/acmesh-official/acme.sh) — **selectable** DNS provider (default **Dynu**; ~150 providers supported).
- **Automatic renewal** (cron) with **redeploy** to the proxy.
- **Selectable proxy backend**: `caddy`, `npm` or `none`.
- **Web panel** (*LocalCA* tab): status, issue, revoke, deploy, download the root CA.

> [!IMPORTANT]
> **Use port `:8443` to apply changes.** The panel is part of the router's admin UI. Open it **directly on the router's `:8443`** (`https://ROUTER-IP:8443`) on the LAN or over VPN. Through a reverse proxy on `:443` you can only **read**: clicking *Apply* makes the firmware drop your session (ASUS anti-CSRF protection, not a bug). For security, do not expose the router admin UI to the internet.

## 📋 Requirements

- ASUS router with **ASUSWRT-Merlin** (SDN / WiFi7 firmware supported).
- **Entware** mounted (for `acme.sh`).
- `curl` (bundled in the firmware).

## 🚀 Installation

Over SSH on the router:

```sh
/usr/sbin/curl -fsL "https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/LocalCa-Letscripts/LocalCA" -o /jffs/scripts/LocalCA && chmod 0755 /jffs/scripts/LocalCA && /jffs/scripts/LocalCA install
```

Then open the **LocalCA** tab in the router's web UI.

## 🔧 Usage (CLI)

| Command | What it does |
|---|---|
| `LocalCA cainit [name]` | Create the root CA |
| `LocalCA server <cn> [sans]` | Issue a server certificate (comma-separated SAN) |
| `LocalCA client <cn>` | Issue a client certificate + `.p12` |
| `LocalCA revoke <cn>` | Revoke a certificate and rebuild the CRL |
| `LocalCA list` | List issued certificates |
| `LocalCA rootcrt` | Print the root CA (.crt) |
| `LocalCA p12pass <cn>` | Print the `.p12` password |
| `LocalCA acmeinstall` | Install `acme.sh` |
| `LocalCA acmedns dns_dynu <ClientId> <Secret>` | Save DNS credentials (Dynu) |
| `LocalCA acmeissue <domain> [extra]` | Issue a Let's Encrypt certificate |
| `LocalCA acmerenew` | Renew Let's Encrypt certificates |
| `LocalCA proxybackend caddy\|npm\|none` | Choose the proxy backend |
| `LocalCA deploy <domain>` | Deploy a certificate to the proxy |

### Example: Let's Encrypt wildcard with Dynu

```sh
LocalCA acmedns dns_dynu YOUR_CLIENT_ID YOUR_SECRET
LocalCA acmeissue example.com '*.example.com'
```

## 🔒 Security

- The **root CA private key** and the **DNS API credentials** are stored **only on the router** (`/jffs/addons/LocalCA.d`, `600` permissions).
- They are **never** shown in the panel, logged, or sent to third parties.
- Enter the DNS credentials yourself over SSH (the panel never asks for them).

## 📄 License

[MIT](LICENSE) © 2026 DIAZGZA
