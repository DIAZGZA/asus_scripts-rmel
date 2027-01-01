<p align="center">
  <img src="../assets/logo.svg" width="470" alt="AiMesh Rmel for Asuswrt-Merlin"/>
</p>

<p align="center">
  <b>Advanced AiMesh node management for ASUS routers running Asuswrt-Merlin.</b><br>
  A dedicated tab in the router UI, part of the <a href="https://github.com/DIAZGZA/asus_scripts-rmel">asus_scripts-rmel</a> hub.
</p>

<p align="center">
  <a href="../README.md">Español</a> ·
  <b>English</b> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.it.md">Italiano</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a>
</p>

---

## What it is

**AiMesh Rmel** adds an **"AiMesh"** tab to the web UI of your main router (CAP), where you can view and manage **every AiMesh node** in the mesh, with far more detail than the stock UI.

The main router queries each node over SSH (`dbclient`, using the same network admin username and password) and gathers everything into a single panel. Nothing needs to be installed on the nodes.

## Features

| Area | What it shows / does |
|------|----------------------|
| 🗺️ **Inventory** | IP, MAC, model, firmware, uptime, temperature, CPU and RAM of each node; online / unreachable |
| 📡 **Mesh per band** | Mesh SSID on **2.4 / 5 / 6 GHz** |
| 🔗 **Backhaul** | Link type to the router (WiFi 5 GHz / 2.4 GHz or wired), **RSSI** and link **rate** ↓/↑ |
| 🧩 **Ethernet ports** | Status and speed of each port + RX/TX **counters**, **errors** and **collisions** (per port) |
| 📶 **WiFi clients** | Per band, with **link rate**, **RSSI**, **connection time**, **RX/TX packets and bytes** and **retries** per device |
| 🔌 **Wired clients** | Devices behind the node, with their **port** (presence; see note) |
| 💾 **USB & services** | Mounted USB storage, Entware and active node services |
| ⬆️ **Firmware update** | Flash a node directly with a `.pkgtb` image from the router's USB, with **model check** and monitored reboot |
| 🔄 **Reboot / Re-onboard** | Reboot the node or force the backhaul to reconnect |
| 🗄️ **Backup** | Package the node's `/jffs` (with permissions) + `nvram` and send it to **SMB** and/or **FTP** |
| 📄 **PDF report** | Export the whole panel to PDF from the browser |

> **Note on wired clients:** the switch in these routers does **not** expose per-device counters (per-MAC RX/TX/collisions), only **per-port** ones. So wired devices show presence and port, and traffic counters are given per port (the "Ethernet ports" section). That is the maximum possible on this hardware.

## Requirements

- An ASUS router with **Asuswrt-Merlin** acting as the **main router (CAP)** of an AiMesh network.
- **Custom scripts (JFFS)** enabled (*Administration → System*).
- **SSH** enabled on router and nodes (port 222) — AiMesh nodes share it with the CAP.
- The network **admin credentials** (see below).
- *(Optional)* A **USB** drive on the router for firmware images and, if you want, as the backup source.

## Installation

Over SSH on the **main router**:

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Aimesh_Rmel/instalar.sh | sh
```

Then open the router UI and go to the **"AiMesh"** tab. (If it doesn't show, reload with **Ctrl + F5**.)

## Credentials

The addon needs the network admin username and password to talk to the nodes:

- If you have **MerlinAU** installed, it picks them up automatically from its config.
- Otherwise, set them manually over SSH:

```sh
/jffs/addons/aimeshrmel/aimesh.sh creds <username> <admin_password>
```

They are stored only on the router, in `aimesh.conf` with `600` permissions. **They never leave the router.**

## Backups (SMB / FTP)

Edit `/jffs/addons/aimeshrmel/aimesh.conf` and add the destination you want:

```ini
# SMB (Samba / network share)
smb_unc=//192.168.1.10/backups
smb_user=user
smb_pass=password
smb_path=aimesh-backup

# FTP
ftp_host=192.168.1.10
ftp_user=user
ftp_pass=password
ftp_path=/aimesh-backup
```

Then each node's **"Backup"** button creates the copy and sends it to the configured destination.

## Node firmware

1. Copy the official `.pkgtb` image for the node's model to a USB drive on the router (by default the first mounted USB is searched; you can set `fwdir=` in `aimesh.conf`).
2. In the AiMesh tab, expand the node's **"Update firmware"**, pick the image and click **"Flash this node"**.
3. The addon checks the image matches the model, logs into the node and uploads it via `upgrade.cgi`. The node validates, writes it and reboots (~1-2 min) with re-onboarding.

> ⚠️ Flashing only affects the chosen **node**, never the main router. Still, do not power anything off during the process.

## Security & privacy

- Everything happens **inside your network**: the router talks to its nodes over SSH; nothing is sent to the Internet.
- Credentials are stored only on the router (`aimesh.conf`, `600` permissions).
- The agent that runs on each node (`nodeagent.sh`) is **read-only**: it changes nothing on the node.
- Actions that modify a node (reboot, re-onboard, flash, backup) ask for **confirmation** and are logged to `aimesh.log`.

## Uninstall

```sh
/jffs/addons/aimeshrmel/aimesh.sh desinstalar
```

## Disclaimer

Personal **unofficial** project. *AiMesh*, *ASUS* and *Asuswrt-Merlin* are trademarks of their respective owners; this addon is not affiliated with them. Use at your own risk.

---

<p align="center"><sub>DIAZGZA · part of <a href="https://github.com/DIAZGZA/asus_scripts-rmel">asus_scripts-rmel</a></sub></p>
