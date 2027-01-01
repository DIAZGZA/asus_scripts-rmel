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

Un secondo provider **DDNS** con **failover DNS basato sulla salute** per router **Asuswrt‑Merlin**. Fa parte dell'hub [`asus_scripts-rmel`](https://github.com/DIAZGZA/asus_scripts-rmel): aggiunge una scheda propria all'interfaccia del router.

Fa due cose contemporaneamente:

- **Ridondanza di provider** — pubblica il tuo IP pubblico su un **secondo** provider DNS/DDNS, così se il DNS del tuo provider principale (es. Dynu) ha un disservizio, il tuo dominio continua a risolvere.
- **Failover sulla salute** — monitora un obiettivo (la tua sede o servizio principale) e, se **cade**, commuta il record DNS a un **IP di riserva** (es. l'IP pubblico dell'altra casa, che raggiunge i servizi tramite la VPN). Quando il primario si riprende, torna da solo.

Si integra con **[LocalCA](https://github.com/DIAZGZA/asus_scripts-rmel)**: ne legge dominio e IP, può chiedergli di **distribuire il certificato wildcard e ricaricare Caddy** nella sede di riserva al momento della commutazione, e scrive un **file di stato** affinché LocalCA/il pannello mostrino quale sede sta servendo.

## Elenco dei provider

Si appoggia a **inadyn** (incluso in Asuswrt‑Merlin) per un elenco ampio, più un **driver proprio per Gandi LiveDNS**:

`Dynu` · `Cloudflare` · `DuckDNS` · `No‑IP` · `FreeDNS (afraid.org)` · `DynDNS / dyndns2` · `Google Domains` · `OVH` · `deSEC` · `DNSExit` · `DNS‑O‑Matic` · `dynv6` · `SPDYN` · `Strato` · `ZoneEdit` · `easyDNS` · `nsupdate.info` · `freemyip` · `ChangeIP` · **`Gandi LiveDNS`** · `Personalizzato (dyndns2)`

## Requisiti

- Router ASUS con **Asuswrt‑Merlin** ed **Entware** (`/opt`), con l'hub `asus_scripts-rmel`.
- **inadyn** (incluso in Merlin) per tutti i provider tranne Gandi.
- Un account presso il secondo provider DDNS/DNS scelto.
- *(Opzionale ma consigliato)* l'addon **LocalCA**, per l'integrazione dei certificati.

## Installazione

Via SSH sul router (come il resto dell'hub):

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Dns_Failover/instalar.sh | sh
```

Poi apri l'interfaccia del router → menu laterale → scheda **«DNS FaiLover»**. La prima volta, ricarica con **Ctrl+F5**.

## Configurazione (dal pannello)

| Campo | Cos'è |
|---|---|
| **Modo** | *Entrambi* (ridondanza + failover), solo *ridondanza* o solo *failover*. |
| **Provider DDNS** | Il secondo provider (elenco sopra). |
| **Host / FQDN** | Il nome da aggiornare presso quel provider. |
| **Utente / ID / Zona** e **Password / Token / API key** | Credenziali del provider (il suggerimento del pannello dice cosa mettere). Salvate **solo sul router** (`dnsfailover.conf`, `600`). |
| **Extra** | Per Gandi, il tuo dominio base; per *Personalizzato*, i parametri `dyndns2` di inadyn. |
| **Obiettivo da monitorare** | Cosa si controlla per sapere se il primario è vivo: una URL, un host (ping) o `host:porta`. |
| **IP di riserva** | IP da pubblicare quando il primario cade (di solito l'IP pubblico dell'altra sede). |
| **IP primario** | Opzionale; vuoto = IP pubblico (WAN) automatico del router. |
| **Distribuisci cert con LocalCA** | Alla commutazione, chiedere a LocalCA di distribuire il certificato e ricaricare Caddy. |

Il pulsante **Prova ora** pubblica subito e riporta l'esito. Il **watchdog** (cron, ogni 5 min) monitora la salute e commuta da solo.

## Come funziona il failover tra due sedi

Installalo su **ogni router** (es. casa A e casa B). Su ciascuno imposta l'*obiettivo da monitorare* sul servizio dell'**altra** sede e l'*IP di riserva* sul **proprio**. Quando una sede rileva che la principale è caduta, pubblica il suo IP sul secondo DNS, così il dominio risolve verso la sede ancora attiva (che raggiunge i servizi di quella caduta tramite la VPN). Al ripristino, il DNS torna alla sede principale.

## Sicurezza

- Le credenziali dei provider sono salvate **solo sul router**, in `dnsfailover.conf` con permessi `600`, e non escono mai tranne verso il provider scelto.
- Il pannello non mostra mai le chiavi salvate (indica solo che esistono).

## Disinstallazione

Sul router: `dnsfailover.sh desinstalar` (o da amtm). Rimuove la scheda e il cron; la configurazione in `/jffs/addons/dnsfailover` viene conservata in caso di reinstallazione (eliminala a mano se vuoi).

## Avvertenza

Progetto personale, senza alcun legame con ASUS né con i provider DNS citati. Usalo a tuo rischio.

---
<p align="right"><sub>DIAZGZA · asus_scripts-rmel</sub></p>
