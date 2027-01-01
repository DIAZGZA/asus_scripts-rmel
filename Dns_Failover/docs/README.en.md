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

A second **DDNS** provider with **health‑based DNS failover** for **Asuswrt‑Merlin** routers. Part of the [`asus_scripts-rmel`](https://github.com/DIAZGZA/asus_scripts-rmel) hub: it adds its own tab to the router UI.

It does two things at once:

- **Provider redundancy** — publishes your public IP to a **second** DNS/DDNS provider, so if your primary provider's DNS (e.g. Dynu) has an outage, your domain/hostname still resolves.
- **Health failover** — monitors a target (your main site or service) and, if it **goes down**, switches the DNS record to a **backup IP** (e.g. the public IP of your other house, which reaches the services over the VPN). When the primary recovers, it switches back automatically.

It integrates with **[LocalCA](https://github.com/DIAZGZA/asus_scripts-rmel)**: it reads the domain and IP from it, can ask it to **deploy the wildcard certificate and reload Caddy** at the backup site on switchover, and writes a **status file** so LocalCA/the panel reflect which site is serving.

## Provider list

It relies on **inadyn** (shipped with Asuswrt‑Merlin) for a wide list, plus a **built‑in driver for Gandi LiveDNS**:

`Dynu` · `Cloudflare` · `DuckDNS` · `No‑IP` · `FreeDNS (afraid.org)` · `DynDNS / dyndns2` · `Google Domains` · `OVH` · `deSEC` · `DNSExit` · `DNS‑O‑Matic` · `dynv6` · `SPDYN` · `Strato` · `ZoneEdit` · `easyDNS` · `nsupdate.info` · `freemyip` · `ChangeIP` · **`Gandi LiveDNS`** · `Custom (dyndns2)`

## Requirements

- ASUS router with **Asuswrt‑Merlin** and **Entware** (`/opt`), running the `asus_scripts-rmel` hub.
- **inadyn** (included with Merlin) for every provider except Gandi.
- An account with the second DDNS/DNS provider you choose.
- *(Optional but recommended)* the **LocalCA** addon, for certificate integration.

## Installation

Over SSH on the router (like the rest of the hub):

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Dns_Failover/instalar.sh | sh
```

Then open the router UI → side menu → **“DNS FaiLover”** tab. The first time, reload with **Ctrl+F5**.

## Configuration (from the panel)

| Field | What it is |
|---|---|
| **Mode** | *Both* (redundancy + failover), *redundancy* only, or *failover* only. |
| **DDNS provider** | The second provider (list above). |
| **Host / FQDN** | The name to update at that provider. |
| **User / ID / Zone** and **Password / Token / API key** | Provider credentials (the panel hint says what goes where). Stored **only on the router** (`dnsfailover.conf`, `600`). |
| **Extra** | For Gandi, your base domain; for *Custom*, inadyn `dyndns2` parameters. |
| **Target to monitor** | What is checked to know the primary is alive: a URL, a host (ping) or `host:port`. |
| **Backup IP** | IP to publish when the primary is down (usually the other site's public IP). |
| **Primary IP** | Optional; empty = the router's automatic public (WAN) IP. |
| **Deploy cert with LocalCA** | On switchover, ask LocalCA to deploy the certificate and reload Caddy. |

The **Test now** button publishes immediately and reports the result. The **watchdog** (cron, every 5 min) monitors health and switches automatically.

## How two‑site failover works

Install it on **each router** (e.g. house A and house B). On each, set the *target to monitor* to the **other** site's service and the *backup IP* to your **own**. When one site detects the main one is down, it publishes its IP to the second DNS, so the domain resolves to the site still up (which reaches the down site's services over the VPN). When it recovers, DNS returns to the main site.

## Security

- Provider credentials are stored **only on the router**, in `dnsfailover.conf` with `600` permissions, and never leave it except towards the provider you choose.
- The panel never shows stored keys (it only indicates they exist).

## Uninstall

On the router: `dnsfailover.sh desinstalar` (or from amtm). It removes the tab and the cron job; the config in `/jffs/addons/dnsfailover` is kept in case you reinstall (delete it by hand if you wish).

## Disclaimer

Personal project, not affiliated with ASUS or any of the DNS providers mentioned. Use at your own risk.

---
<p align="right"><sub>DIAZGZA · asus_scripts-rmel</sub></p>
