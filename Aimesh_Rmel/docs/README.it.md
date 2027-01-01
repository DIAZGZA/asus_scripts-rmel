<p align="center">
  <img src="../assets/logo.png" width="470" alt="AiMesh Rmel per Asuswrt-Merlin"/>
</p>

<p align="center">
  <b>Gestione avanzata dei nodi AiMesh per router ASUS con Asuswrt-Merlin.</b><br>
  Una scheda dedicata nell'interfaccia del router, parte dell'hub <a href="https://github.com/DIAZGZA/asus_scripts-rmel">asus_scripts-rmel</a>.
</p>

<p align="center">
  <a href="../README.md">Español</a> ·
  <a href="README.en.md">English</a> ·
  <a href="README.fr.md">Français</a> ·
  <b>Italiano</b> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a>
</p>

---

## Cos'è

**AiMesh Rmel** aggiunge una scheda **«AiMesh»** all'interfaccia web del router principale (CAP), da cui vedi e gestisci **tutti i nodi AiMesh** della rete, con molti più dettagli dell'interfaccia di serie.

Il router principale interroga ogni nodo via SSH (`dbclient`, con lo stesso nome utente e password di amministratore della rete) e raccoglie tutto in un unico pannello. Non c'è nulla da installare sui nodi.

## Funzioni

| Area | Cosa mostra / fa |
|------|------------------|
| 🗺️ **Inventario** | IP, MAC, modello, firmware, tempo di accensione, temperatura, CPU e RAM di ogni nodo; online / irraggiungibile |
| 📡 **Mesh per banda** | SSID della rete mesh su **2,4 / 5 / 6 GHz** |
| 🔗 **Backhaul** | Tipo di collegamento col router (WiFi 5 GHz / 2,4 GHz o cavo), **RSSI** e **velocità** del collegamento ↓/↑ |
| 🧩 **Porte Ethernet** | Stato e velocità di ogni porta + **contatori** RX/TX, **errori** e **collisioni** (per porta) |
| 📶 **Client WiFi** | Per banda, con **velocità di collegamento**, **RSSI**, **tempo di connessione**, **pacchetti e byte RX/TX** e **ritrasmissioni** per dispositivo |
| 🔌 **Client via cavo** | Dispositivi dietro al nodo, con la loro **porta** (presenza; vedi nota) |
| 💾 **USB e servizi** | Archiviazione USB montata, Entware e servizi attivi del nodo |
| ⬆️ **Aggiorna firmware** | Flash diretto di un nodo con un'immagine `.pkgtb` dall'USB del router, con **verifica del modello** e riavvio monitorato |
| 🔄 **Riavvia / Re-onboard** | Riavvia il nodo o forza la riconnessione del backhaul |
| 🗄️ **Backup** | Impacchetta la `/jffs` (con i permessi) + `nvram` del nodo e la invia su **SMB** e/o **FTP** |
| 📄 **Report PDF** | Esporta l'intero pannello in PDF dal browser |

> **Nota sui client via cavo:** lo switch di questi router **non** espone contatori per dispositivo (RX/TX/collisioni per MAC), solo **per porta**. Perciò dei dispositivi cablati si mostra presenza e porta, e i contatori di traffico sono dati per porta (sezione «Porte Ethernet»). È il massimo possibile su questo hardware.

## Requisiti

- Un router ASUS con **Asuswrt-Merlin** come **router principale (CAP)** di una rete AiMesh.
- **Custom scripts (JFFS)** attivi (*Amministrazione → Sistema*).
- **SSH** attivo su router e nodi (porta 222) — i nodi AiMesh lo condividono con il CAP.
- Le **credenziali di amministratore** della rete (vedi sotto).
- *(Opzionale)* Una chiavetta **USB** sul router per le immagini firmware e, se vuoi, come origine dei backup.

## Installazione

Via SSH sul **router principale**:

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Aimesh_Rmel/instalar.sh | sh
```

Poi apri l'interfaccia del router e vai alla scheda **«AiMesh»**. (Se non compare, ricarica con **Ctrl + F5**.)

## Credenziali

L'addon ha bisogno di nome utente e password di amministratore della rete per parlare con i nodi:

- Se hai **MerlinAU** installato, le prende automaticamente dalla sua configurazione.
- Altrimenti, impostale a mano via SSH:

```sh
/jffs/addons/aimeshrmel/aimesh.sh creds <utente> <password_admin>
```

Si salvano solo sul router, in `aimesh.conf` con permessi `600`. **Non lasciano mai il router.**

## Backup (SMB / FTP)

Modifica `/jffs/addons/aimeshrmel/aimesh.conf` e aggiungi la destinazione desiderata:

```ini
# SMB (Samba / cartella di rete)
smb_unc=//192.168.1.10/backups
smb_user=utente
smb_pass=password
smb_path=aimesh-backup

# FTP
ftp_host=192.168.1.10
ftp_user=utente
ftp_pass=password
ftp_path=/aimesh-backup
```

Dopodiché il pulsante **«Backup»** di ogni nodo crea la copia e la invia alla destinazione configurata.

## Firmware dei nodi

1. Copia l'immagine ufficiale `.pkgtb` del modello del nodo su una USB del router (per impostazione predefinita si cerca nella prima USB montata; impostabile con `fwdir=` in `aimesh.conf`).
2. Nella scheda AiMesh, espandi **«Aggiorna firmware»** del nodo, scegli l'immagine e premi **«Flasha questo nodo»**.
3. L'addon verifica che l'immagine sia del modello giusto, accede al nodo e la carica via `upgrade.cgi`. Il nodo valida, scrive e si riavvia (~1-2 min) con re-onboarding.

> ⚠️ Il flash riguarda solo il **nodo** scelto, mai il router principale. Comunque non spegnere nulla durante il processo.

## Sicurezza e privacy

- Tutto avviene **dentro la tua rete**: il router parla con i suoi nodi via SSH; nulla viene inviato a Internet.
- Le credenziali si salvano solo sul router (`aimesh.conf`, permessi `600`).
- L'agente che gira su ogni nodo (`nodeagent.sh`) è di **sola lettura**: non cambia nulla del nodo.
- Le azioni che modificano un nodo (riavvio, re-onboard, flash, backup) chiedono **conferma** e vengono registrate in `aimesh.log`.

## Disinstallare

```sh
/jffs/addons/aimeshrmel/aimesh.sh desinstalar
```

## Avvertenza

Progetto personale **non ufficiale**. *AiMesh*, *ASUS* e *Asuswrt-Merlin* sono marchi dei rispettivi proprietari; questo addon non è affiliato. Usalo a tuo rischio.

---

<p align="center"><sub>DIAZGZA · parte di <a href="https://github.com/DIAZGZA/asus_scripts-rmel">asus_scripts-rmel</a></sub></p>
