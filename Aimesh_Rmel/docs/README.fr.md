<p align="center">
  <img src="../assets/logo.svg" width="470" alt="AiMesh Rmel pour Asuswrt-Merlin"/>
</p>

<p align="center">
  <b>Gestion avancée des nœuds AiMesh pour routeurs ASUS sous Asuswrt-Merlin.</b><br>
  Un onglet dédié dans l'interface du routeur, partie du hub <a href="https://github.com/DIAZGZA/asus_scripts-rmel">asus_scripts-rmel</a>.
</p>

<p align="center">
  <a href="../README.md">Español</a> ·
  <a href="README.en.md">English</a> ·
  <b>Français</b> ·
  <a href="README.it.md">Italiano</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a>
</p>

---

## Présentation

**AiMesh Rmel** ajoute un onglet **« AiMesh »** à l'interface web de votre routeur principal (CAP), d'où vous visualisez et gérez **tous les nœuds AiMesh** du maillage, avec bien plus de détails que l'interface d'origine.

Le routeur principal interroge chaque nœud par SSH (`dbclient`, avec les mêmes identifiant et mot de passe administrateur du réseau) et rassemble le tout dans un seul panneau. Rien à installer sur les nœuds.

## Fonctions

| Domaine | Ce qu'il montre / fait |
|---------|------------------------|
| 🗺️ **Inventaire** | IP, MAC, modèle, firmware, durée de marche, température, CPU et RAM de chaque nœud ; en ligne / injoignable |
| 📡 **Maillage par bande** | SSID du maillage en **2,4 / 5 / 6 GHz** |
| 🔗 **Backhaul** | Type de liaison avec le routeur (WiFi 5 GHz / 2,4 GHz ou filaire), **RSSI** et **débit** de la liaison ↓/↑ |
| 🧩 **Ports Ethernet** | État et vitesse de chaque port + **compteurs** RX/TX, **erreurs** et **collisions** (par port) |
| 📶 **Clients WiFi** | Par bande, avec **débit de liaison**, **RSSI**, **durée de connexion**, **paquets et octets RX/TX** et **retransmissions** par appareil |
| 🔌 **Clients filaires** | Appareils derrière le nœud, avec leur **port** (présence ; voir note) |
| 💾 **USB et services** | Stockage USB monté, Entware et services actifs du nœud |
| ⬆️ **Mise à jour firmware** | Flash direct d'un nœud avec une image `.pkgtb` de l'USB du routeur, avec **vérification du modèle** et redémarrage surveillé |
| 🔄 **Redémarrer / Re-onboard** | Redémarre le nœud ou force la reconnexion du backhaul |
| 🗄️ **Sauvegarde** | Empaquette le `/jffs` (avec permissions) + `nvram` du nœud et l'envoie en **SMB** et/ou **FTP** |
| 📄 **Rapport PDF** | Exporte tout le panneau en PDF depuis le navigateur |

> **Note sur les clients filaires :** le commutateur de ces routeurs **n'expose pas** de compteurs par appareil (RX/TX/collisions par MAC), seulement **par port**. Les appareils filaires affichent donc leur présence et leur port, et les compteurs de trafic sont donnés par port (section « Ports Ethernet »). C'est le maximum possible sur ce matériel.

## Prérequis

- Un routeur ASUS sous **Asuswrt-Merlin** en **routeur principal (CAP)** d'un réseau AiMesh.
- **Scripts personnalisés (JFFS)** activés (*Administration → Système*).
- **SSH** activé sur le routeur et les nœuds (port 222) — les nœuds AiMesh le partagent avec le CAP.
- Les **identifiants administrateur** du réseau (voir plus bas).
- *(Facultatif)* Une clé **USB** sur le routeur pour les images firmware et, si vous voulez, comme source des sauvegardes.

## Installation

En SSH sur le **routeur principal** :

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Aimesh_Rmel/instalar.sh | sh
```

Ouvrez ensuite l'interface du routeur et allez dans l'onglet **« AiMesh »**. (S'il n'apparaît pas, rechargez avec **Ctrl + F5**.)

## Identifiants

L'addon a besoin de l'identifiant et du mot de passe administrateur du réseau pour dialoguer avec les nœuds :

- Si **MerlinAU** est installé, il les récupère automatiquement depuis sa configuration.
- Sinon, définissez-les à la main en SSH :

```sh
/jffs/addons/aimeshrmel/aimesh.sh creds <identifiant> <mot_de_passe_admin>
```

Ils sont stockés uniquement sur le routeur, dans `aimesh.conf` en permissions `600`. **Ils ne quittent jamais le routeur.**

## Sauvegardes (SMB / FTP)

Modifiez `/jffs/addons/aimeshrmel/aimesh.conf` et ajoutez la destination voulue :

```ini
# SMB (Samba / partage réseau)
smb_unc=//192.168.1.10/backups
smb_user=utilisateur
smb_pass=motdepasse
smb_path=aimesh-backup

# FTP
ftp_host=192.168.1.10
ftp_user=utilisateur
ftp_pass=motdepasse
ftp_path=/aimesh-backup
```

Ensuite, le bouton **« Backup »** de chaque nœud crée la copie et l'envoie vers la destination configurée.

## Firmware des nœuds

1. Copiez l'image officielle `.pkgtb` du modèle du nœud sur une clé USB du routeur (par défaut, le premier USB monté est recherché ; réglable via `fwdir=` dans `aimesh.conf`).
2. Dans l'onglet AiMesh, dépliez **« Mettre à jour le firmware »** du nœud, choisissez l'image et cliquez sur **« Flasher ce nœud »**.
3. L'addon vérifie que l'image correspond au modèle, se connecte au nœud et l'envoie via `upgrade.cgi`. Le nœud valide, écrit et redémarre (~1-2 min) avec re-onboarding.

> ⚠️ Le flash n'affecte que le **nœud** choisi, jamais le routeur principal. N'éteignez rien pendant l'opération.

## Sécurité et vie privée

- Tout se passe **dans votre réseau** : le routeur parle à ses nœuds en SSH ; rien n'est envoyé sur Internet.
- Les identifiants sont stockés uniquement sur le routeur (`aimesh.conf`, permissions `600`).
- L'agent exécuté sur chaque nœud (`nodeagent.sh`) est en **lecture seule** : il ne modifie rien sur le nœud.
- Les actions qui modifient un nœud (redémarrer, re-onboard, flasher, sauvegarde) demandent **confirmation** et sont journalisées dans `aimesh.log`.

## Désinstaller

```sh
/jffs/addons/aimeshrmel/aimesh.sh desinstalar
```

## Avertissement

Projet personnel **non officiel**. *AiMesh*, *ASUS* et *Asuswrt-Merlin* sont des marques de leurs propriétaires respectifs ; cet addon n'y est pas affilié. Utilisation à vos risques.

---

<p align="center"><sub>DIAZGZA · partie de <a href="https://github.com/DIAZGZA/asus_scripts-rmel">asus_scripts-rmel</a></sub></p>
