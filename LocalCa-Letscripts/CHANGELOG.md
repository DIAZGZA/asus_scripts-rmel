# Changelog

Todas las versiones notables de **LocalCA** (for Entware Add-ons · by DIAZGZA).

El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/) y versionado [SemVer](https://semver.org/lang/es/).

## [v0.1.0] - 2026-12-23

Primera versión.

### Añadido
- **Núcleo CA (OpenSSL 3.x del firmware):**
  - `cainit` — crea la CA raíz (RSA 4096, 10 años).
  - `server <cn> [sans]` — emite certificado de servidor con SAN (comodín e IP admitidos).
  - `client <cn> [pass]` — emite certificado de cliente (mTLS) y lo empaqueta en `.p12`.
  - `revoke <cn>` + `crl` — revoca certificados y regenera la CRL.
  - `list` / `rootcrt` / `p12pass <cn>`.
- **Let's Encrypt por DNS-01 (acme.sh):**
  - `acmeinstall`, `acmedns dns_dynu <ClientId> <Secret>`, `acmeissue <dominio> [extra]`, `acmerenew`, `acmelist`.
  - Proveedor DNS por defecto **Dynu**; soporta certificados **comodín**.
  - Renovación automática por cron; redepliegue automático al proxy en cada renovación.
- **Backend de proxy seleccionable:** `caddy`, `npm` o `none` (`proxybackend` / `deploy <dominio>`).
- **Panel web** en la interfaz del router (pestaña *LocalCA*): estado de CA/ACME/proxy, lista de certificados, emitir/revocar/desplegar, descarga de la CA raíz y botón *Buscar actualizaciones*.
- Instalación/actualización/desinstalación integradas; arranque persistente (`services-start`, `service-event`).

### Seguridad
- La **clave privada de la CA** y las **credenciales de API del DNS** se guardan solo en el router con permisos `600`; nunca se muestran en el panel ni se envían a terceros.
