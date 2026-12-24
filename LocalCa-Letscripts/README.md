<p align="center">
  <img src="assets/logo-panel.svg" alt="LocalCA" width="520">
</p>

<p align="center">
  <b>Español</b> ·
  <a href="README.en.md">English</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.it.md">Italiano</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.pt.md">Português</a>
</p>

# LocalCA · *for Entware Add-ons*

Autoridad de certificación **local** para tu red + cliente **Let's Encrypt** por **DNS-01**, para routers **ASUSWRT-Merlin**. Emite tres tipos de certificados:

- 🔐 **Cliente (mTLS)** — identifica dispositivos/usuarios con un `.p12` (iPhone, portátil…).
- 🖥️ **Servidor interno** — HTTPS para servicios de tu LAN firmados por tu CA.
- 🌐 **Let's Encrypt público** — certificados válidos (incluido **comodín** `*.tudominio`) sin abrir puertos, usando el reto **DNS-01**.

Con despliegue automático a un **proxy** (Caddy / Nginx Proxy Manager) y **panel web** integrado en la interfaz del router.

---

## ✨ Características

- CA raíz propia (OpenSSL 3.x del firmware, RSA 4096).
- Certificados de servidor con **SAN** (comodín e IP).
- Certificados de cliente empaquetados en **`.p12`** para mTLS.
- **Revocación** con CRL.
- **Let's Encrypt DNS-01** vía [`acme.sh`](https://github.com/acmesh-official/acme.sh) — proveedor DNS **seleccionable** (por defecto **Dynu**; ~150 proveedores soportados).
- **Renovación automática** (cron) con **redepliegue** al proxy.
- **Backend de proxy seleccionable**: `caddy`, `npm` o `none`.
- **Panel web** en español (pestaña *LocalCA*): estado, emitir, revocar, desplegar, descargar la CA raíz.

> [!IMPORTANT]
> **Para aplicar cambios usa el `:8443`.** El panel forma parte del administrador del router. Entra **directo por el `:8443`** del router (`https://IP-DEL-ROUTER:8443`) en la red local o por VPN. A través de un proxy inverso en el `:443` solo podrás **leer**: al pulsar *Aplicar* el firmware cierra la sesión (protección anti-CSRF de ASUS, no es un fallo). Por seguridad, no publiques el administrador del router en internet.

## 📋 Requisitos

- Router ASUS con **ASUSWRT-Merlin** (firmware SDN / WiFi7 compatible).
- **Entware** montado (para `acme.sh`).
- `curl` (incluido en el firmware).

## 🚀 Instalación

Por SSH en el router:

```sh
/usr/sbin/curl -fsL "https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/LocalCa-Letscripts/LocalCA" -o /jffs/scripts/LocalCA && chmod 0755 /jffs/scripts/LocalCA && /jffs/scripts/LocalCA install
```

Luego abre la pestaña **LocalCA** en la interfaz web del router.

## 🔧 Uso (línea de comandos)

| Comando | Qué hace |
|---|---|
| `LocalCA cainit [nombre]` | Crea la CA raíz |
| `LocalCA server <cn> [sans]` | Emite certificado de servidor (SAN por coma) |
| `LocalCA client <cn>` | Emite certificado de cliente + `.p12` |
| `LocalCA revoke <cn>` | Revoca un certificado y regenera la CRL |
| `LocalCA list` | Lista los certificados emitidos |
| `LocalCA rootcrt` | Muestra la CA raíz (.crt) |
| `LocalCA p12pass <cn>` | Muestra la contraseña del `.p12` |
| `LocalCA acmeinstall` | Instala `acme.sh` |
| `LocalCA acmedns dns_dynu <ClientId> <Secret>` | Guarda las credenciales DNS (Dynu) |
| `LocalCA acmeissue <dominio> [extra]` | Emite un certificado Let's Encrypt |
| `LocalCA acmerenew` | Renueva los certificados Let's Encrypt |
| `LocalCA proxybackend caddy\|npm\|none` | Elige el backend de proxy |
| `LocalCA deploy <dominio>` | Despliega un certificado al proxy |

### Ejemplo: comodín Let's Encrypt con Dynu

```sh
LocalCA acmedns dns_dynu TU_CLIENT_ID TU_SECRET
LocalCA acmeissue example.com '*.example.com'
```

## 🔒 Seguridad

- La **clave privada de la CA raíz** y las **credenciales de API del DNS** se guardan **solo en el router** (`/jffs/addons/LocalCA.d`, permisos `600`).
- **Nunca** se muestran en el panel, ni se registran en logs, ni se envían a terceros.
- Introduce las credenciales DNS tú mismo por SSH (el panel no las pide).

## 📄 Licencia

[MIT](LICENSE) © 2026 DIAZGZA
