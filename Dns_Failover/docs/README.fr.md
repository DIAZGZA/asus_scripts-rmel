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

Un second fournisseur **DDNS** avec **bascule DNS (failover) par santé** pour les routeurs **Asuswrt‑Merlin**. Fait partie du hub [`asus_scripts-rmel`](https://github.com/DIAZGZA/asus_scripts-rmel) : il ajoute son propre onglet à l'interface du routeur.

Il fait deux choses à la fois :

- **Redondance de fournisseur** — publie votre IP publique chez un **second** fournisseur DNS/DDNS, de sorte que si le DNS de votre fournisseur principal (p. ex. Dynu) tombe en panne, votre domaine continue de résoudre.
- **Bascule par santé** — surveille une cible (votre site ou service principal) et, si elle **tombe**, bascule l'enregistrement DNS vers une **IP de secours** (p. ex. l'IP publique de votre autre maison, qui atteint les services via le VPN). Quand le principal se rétablit, il revient automatiquement.

Il s'intègre à **[LocalCA](https://github.com/DIAZGZA/asus_scripts-rmel)** : il y lit le domaine et l'IP, peut lui demander de **déployer le certificat générique et recharger Caddy** sur le site de secours lors de la bascule, et écrit un **fichier d'état** pour que LocalCA/le panneau indiquent quel site sert.

## Liste des fournisseurs

Il s'appuie sur **inadyn** (fourni avec Asuswrt‑Merlin) pour une large liste, plus un **pilote propre pour Gandi LiveDNS** :

`Dynu` · `Cloudflare` · `DuckDNS` · `No‑IP` · `FreeDNS (afraid.org)` · `DynDNS / dyndns2` · `Google Domains` · `OVH` · `deSEC` · `DNSExit` · `DNS‑O‑Matic` · `dynv6` · `SPDYN` · `Strato` · `ZoneEdit` · `easyDNS` · `nsupdate.info` · `freemyip` · `ChangeIP` · **`Gandi LiveDNS`** · `Personnalisé (dyndns2)`

## Prérequis

- Routeur ASUS avec **Asuswrt‑Merlin** et **Entware** (`/opt`), avec le hub `asus_scripts-rmel`.
- **inadyn** (fourni avec Merlin) pour tous les fournisseurs sauf Gandi.
- Un compte chez le second fournisseur DDNS/DNS choisi.
- *(Optionnel mais recommandé)* l'addon **LocalCA**, pour l'intégration des certificats.

## Installation

En SSH sur le routeur (comme le reste du hub) :

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Dns_Failover/instalar.sh | sh
```

Ouvrez ensuite l'interface du routeur → menu latéral → onglet **« DNS FaiLover »**. La première fois, rechargez avec **Ctrl+F5**.

## Configuration (depuis le panneau)

| Champ | Ce que c'est |
|---|---|
| **Mode** | *Les deux* (redondance + bascule), *redondance* seule ou *bascule* seule. |
| **Fournisseur DDNS** | Le second fournisseur (liste ci‑dessus). |
| **Hôte / FQDN** | Le nom à mettre à jour chez ce fournisseur. |
| **Utilisateur / ID / Zone** et **Mot de passe / Jeton / Clé API** | Identifiants du fournisseur (l'indice du panneau dit quoi mettre). Stockés **uniquement sur le routeur** (`dnsfailover.conf`, `600`). |
| **Extra** | Pour Gandi, votre domaine de base ; pour *Personnalisé*, les paramètres `dyndns2` d'inadyn. |
| **Cible à surveiller** | Ce qui est vérifié pour savoir si le principal est vivant : une URL, un hôte (ping) ou `hôte:port`. |
| **IP de secours** | IP à publier quand le principal tombe (généralement l'IP publique de l'autre site). |
| **IP principale** | Optionnel ; vide = IP publique (WAN) automatique du routeur. |
| **Déployer le cert avec LocalCA** | Lors de la bascule, demander à LocalCA de déployer le certificat et recharger Caddy. |

Le bouton **Tester maintenant** publie immédiatement et indique le résultat. Le **watchdog** (cron, toutes les 5 min) surveille la santé et bascule tout seul.

## Comment fonctionne la bascule entre deux sites

Installez‑le sur **chaque routeur** (p. ex. maison A et maison B). Sur chacun, réglez la *cible à surveiller* sur le service de l'**autre** site et l'*IP de secours* sur la **vôtre**. Quand un site détecte que le principal est tombé, il publie son IP sur le second DNS, afin que le domaine résolve vers le site encore debout (qui atteint les services du site tombé via le VPN). Au rétablissement, le DNS revient au site principal.

## Sécurité

- Les identifiants des fournisseurs sont stockés **uniquement sur le routeur**, dans `dnsfailover.conf` en `600`, et n'en sortent jamais sauf vers le fournisseur choisi.
- Le panneau n'affiche jamais les clés enregistrées (il indique seulement qu'elles existent).

## Désinstallation

Sur le routeur : `dnsfailover.sh desinstalar` (ou depuis amtm). Cela retire l'onglet et le cron ; la configuration dans `/jffs/addons/dnsfailover` est conservée au cas où vous réinstallez (supprimez‑la à la main si vous voulez).

## Avertissement

Projet personnel, sans lien avec ASUS ni les fournisseurs DNS mentionnés. À utiliser à vos risques.

---
<p align="right"><sub>DIAZGZA · asus_scripts-rmel</sub></p>
