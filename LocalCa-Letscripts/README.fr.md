<p align="center">
  <img src="assets/logo-panel.svg" alt="LocalCA" width="520">
</p>

<p align="center">
  <a href="README.md">Español</a> ·
  <a href="README.en.md">English</a> ·
  <b>Français</b> ·
  <a href="README.it.md">Italiano</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a>
</p>

# LocalCA · *for Entware Add-ons*

Une autorité de certification **locale** pour votre réseau + un client **Let's Encrypt** via **DNS-01**, pour les routeurs **ASUSWRT-Merlin**. Elle émet trois types de certificats :

- 🔐 **Client (mTLS)** — identifie des appareils/utilisateurs avec un `.p12` (iPhone, portable…).
- 🖥️ **Serveur interne** — HTTPS pour vos services LAN signés par votre propre CA.
- 🌐 **Let's Encrypt public** — certificats valides (y compris **joker** `*.votredomaine`) sans ouvrir de ports, grâce au défi **DNS-01**.

Avec déploiement automatique vers un **proxy** (Caddy / Nginx Proxy Manager) et un **panneau web** intégré à l'interface du routeur.

---

## ✨ Fonctionnalités

- Votre propre CA racine (OpenSSL 3.x du firmware, RSA 4096).
- Certificats serveur avec **SAN** (joker et IP).
- Certificats client au format **`.p12`** pour le mTLS.
- **Révocation** avec CRL.
- **Let's Encrypt DNS-01** via [`acme.sh`](https://github.com/acmesh-official/acme.sh) — fournisseur DNS **au choix** (par défaut **Dynu** ; ~150 fournisseurs).
- **Renouvellement automatique** (cron) avec **redéploiement** vers le proxy.
- **Backend de proxy au choix** : `caddy`, `npm` ou `none`.
- **Panneau web** (onglet *LocalCA*) : état, émettre, révoquer, déployer, télécharger la CA racine.

> [!IMPORTANT]
> **Utilisez le port `:8443` pour appliquer les changements.** Le panneau fait partie de l'administration du routeur. Ouvrez-le **directement sur le `:8443`** du routeur (`https://IP-DU-ROUTEUR:8443`) sur le LAN ou via VPN. À travers un proxy inverse sur le `:443`, vous ne pourrez que **lire** : en cliquant sur *Appliquer*, le firmware ferme la session (protection anti-CSRF d'ASUS, pas un bug). Par sécurité, ne publiez pas l'administration du routeur sur internet.

## 📋 Prérequis

- Routeur ASUS avec **ASUSWRT-Merlin** (firmware SDN / WiFi7 compatible).
- **Entware** monté (pour `acme.sh`).
- `curl` (inclus dans le firmware).

## 🚀 Installation

En SSH sur le routeur :

```sh
/usr/sbin/curl -fsL "https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/LocalCa-Letscripts/LocalCA" -o /jffs/scripts/LocalCA && chmod 0755 /jffs/scripts/LocalCA && /jffs/scripts/LocalCA install
```

Ouvrez ensuite l'onglet **LocalCA** dans l'interface web du routeur.

## 🔧 Utilisation (ligne de commande)

| Commande | Rôle |
|---|---|
| `LocalCA cainit [nom]` | Crée la CA racine |
| `LocalCA server <cn> [sans]` | Émet un certificat serveur (SAN séparés par virgule) |
| `LocalCA client <cn>` | Émet un certificat client + `.p12` |
| `LocalCA revoke <cn>` | Révoque un certificat et régénère la CRL |
| `LocalCA list` | Liste les certificats émis |
| `LocalCA rootcrt` | Affiche la CA racine (.crt) |
| `LocalCA p12pass <cn>` | Affiche le mot de passe du `.p12` |
| `LocalCA acmeinstall` | Installe `acme.sh` |
| `LocalCA acmedns dns_dynu <ClientId> <Secret>` | Enregistre les identifiants DNS (Dynu) |
| `LocalCA acmeissue <domaine> [extra]` | Émet un certificat Let's Encrypt |
| `LocalCA acmerenew` | Renouvelle les certificats Let's Encrypt |
| `LocalCA proxybackend caddy\|npm\|none` | Choisit le backend de proxy |
| `LocalCA deploy <domaine>` | Déploie un certificat vers le proxy |

### Exemple : joker Let's Encrypt avec Dynu

```sh
LocalCA acmedns dns_dynu VOTRE_CLIENT_ID VOTRE_SECRET
LocalCA acmeissue example.com '*.example.com'
```

## 🔒 Sécurité

- La **clé privée de la CA racine** et les **identifiants d'API DNS** sont stockés **uniquement sur le routeur** (`/jffs/addons/LocalCA.d`, permissions `600`).
- Ils ne sont **jamais** affichés dans le panneau, ni journalisés, ni envoyés à des tiers.
- Saisissez vous-même les identifiants DNS en SSH (le panneau ne les demande pas).

## 📄 Licence

[MIT](LICENSE) © 2026 DIAZGZA
