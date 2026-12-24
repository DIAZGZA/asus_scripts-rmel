<p align="center">
  <img src="assets/logo-panel.svg" alt="LocalCA" width="520">
</p>

<p align="center">
  <a href="README.md">Español</a> ·
  <a href="README.en.md">English</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.it.md">Italiano</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <b>Português</b>
</p>

# LocalCA · *for Entware Add-ons*

Uma autoridade de certificação **local** para a tua rede + um cliente **Let's Encrypt** por **DNS-01**, para routers **ASUSWRT-Merlin**. Emite três tipos de certificados:

- 🔐 **Cliente (mTLS)** — identifica dispositivos/utilizadores com um `.p12` (iPhone, portátil…).
- 🖥️ **Servidor interno** — HTTPS para os serviços da tua LAN assinados pela tua CA.
- 🌐 **Let's Encrypt público** — certificados válidos (incluindo **curinga** `*.teudominio`) sem abrir portas, usando o desafio **DNS-01**.

Com implantação automática num **proxy** (Caddy / Nginx Proxy Manager) e um **painel web** integrado na interface do router.

---

## ✨ Funcionalidades

- CA raiz própria (OpenSSL 3.x do firmware, RSA 4096).
- Certificados de servidor com **SAN** (curinga e IP).
- Certificados de cliente no formato **`.p12`** para mTLS.
- **Revogação** com CRL.
- **Let's Encrypt DNS-01** via [`acme.sh`](https://github.com/acmesh-official/acme.sh) — fornecedor DNS **selecionável** (padrão **Dynu**; ~150 fornecedores).
- **Renovação automática** (cron) com **reimplantação** no proxy.
- **Backend de proxy selecionável**: `caddy`, `npm` ou `none`.
- **Painel web** (aba *LocalCA*): estado, emitir, revogar, implantar, descarregar a CA raiz.

> [!IMPORTANT]
> **Use a porta `:8443` para aplicar alterações.** O painel faz parte da administração do router. Abra-o **diretamente na `:8443`** do router (`https://IP-DO-ROUTER:8443`) na LAN ou por VPN. Através de um proxy reverso na `:443` só poderá **ler**: ao clicar em *Aplicar* o firmware encerra a sessão (proteção anti-CSRF da ASUS, não é um erro). Por segurança, não publique a administração do router na internet.

## 📋 Requisitos

- Router ASUS com **ASUSWRT-Merlin** (firmware SDN / WiFi7 compatível).
- **Entware** montado (para `acme.sh`).
- `curl` (incluído no firmware).

## 🚀 Instalação

Por SSH no router:

```sh
/usr/sbin/curl -fsL "https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/LocalCa-Letscripts/LocalCA" -o /jffs/scripts/LocalCA && chmod 0755 /jffs/scripts/LocalCA && /jffs/scripts/LocalCA install
```

Depois abre a aba **LocalCA** na interface web do router.

## 🔧 Uso (linha de comandos)

| Comando | O que faz |
|---|---|
| `LocalCA cainit [nome]` | Cria a CA raiz |
| `LocalCA server <cn> [sans]` | Emite um certificado de servidor (SAN separados por vírgula) |
| `LocalCA client <cn>` | Emite um certificado de cliente + `.p12` |
| `LocalCA revoke <cn>` | Revoga um certificado e regenera a CRL |
| `LocalCA list` | Lista os certificados emitidos |
| `LocalCA rootcrt` | Mostra a CA raiz (.crt) |
| `LocalCA p12pass <cn>` | Mostra a palavra-passe do `.p12` |
| `LocalCA acmeinstall` | Instala o `acme.sh` |
| `LocalCA acmedns dns_dynu <ClientId> <Secret>` | Guarda as credenciais DNS (Dynu) |
| `LocalCA acmeissue <domínio> [extra]` | Emite um certificado Let's Encrypt |
| `LocalCA acmerenew` | Renova os certificados Let's Encrypt |
| `LocalCA proxybackend caddy\|npm\|none` | Escolhe o backend de proxy |
| `LocalCA deploy <domínio>` | Implanta um certificado no proxy |

### Exemplo: curinga Let's Encrypt com Dynu

```sh
LocalCA acmedns dns_dynu TEU_CLIENT_ID TEU_SECRET
LocalCA acmeissue example.com '*.example.com'
```

## 🔒 Segurança

- A **chave privada da CA raiz** e as **credenciais da API DNS** são guardadas **apenas no router** (`/jffs/addons/LocalCA.d`, permissões `600`).
- **Nunca** são mostradas no painel, nem registadas em logs, nem enviadas a terceiros.
- Introduz as credenciais DNS tu mesmo por SSH (o painel não as pede).

## 📄 Licença

[MIT](LICENSE) © 2026 DIAZGZA
