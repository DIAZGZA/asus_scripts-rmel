# Changelog

Todas las versiones notables de **LocalCA** (for Entware Add-ons · by DIAZGZA).

El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/) y versionado [SemVer](https://semver.org/lang/es/).

## [v0.2.3] - 2026-12-23

### Corregido
- **El menú lateral del router no aparecía** en el panel (firmware 3006.x): a la página le faltaba el `<div id="footer">`, así que `show_footer()` del firmware hacía `null.innerHTML` y lanzaba una excepción que cortaba `initial()` ANTES de cargar los datos → sin menú, sin datos («configurar desde 0»), sin lista de certificados. Añadido el `<div id="footer"></div>`, un `SetCurrentPage()` (fija `current_page`/`next_page`) y un `try/catch` defensivo alrededor de `show_menu()` para que un fallo del chrome del firmware no vuelva a tumbar el panel.
- **La descarga de `rootCA.crt` daba «error en la red»**: el httpd del router no sirve ficheros `.crt` (solo `.js` y tipos de su lista blanca). Ahora el certificado de la CA se **incrusta** en los datos del panel (campo `rootca`) y se descarga **en el navegador vía Blob**, sin ninguna petición de red.

## [v0.2.2] - 2026-12-23

### Añadido
- **Comodín split-horizon** en el gestor de DNS local: comando **`dnswildcard <ip>`** (y `dnswildcard off`) y botón **«Activar comodín»** en el panel. Escribe `address=/<dominio>/<ip>` en `dnsmasq.conf.add`, de modo que **todos** los subdominios `*.<dominio>` resuelven dentro de casa a la IP del proxy (p. ej. Nginx Proxy Manager), con **un solo certificado comodín de Let's Encrypt** válido dentro y fuera.
  - Las entradas de host específicas (`address=/host.dominio/ip`) siguen teniendo prioridad por ser más específicas (dnsmasq usa la coincidencia más larga).
  - Nuevo campo `dnswild` en los datos del panel con el estado actual del comodín.

## [v0.2.1] - 2026-12-23

### Corregido
- **La pestaña LocalCA desaparecía del menú lateral tras actualizar.** `Mount_WebUI` ahora **purga** cualquier página previa del add-on (busca la marca `id="lc_wrap"` en `/www/user/userN.asp`) y su entrada de menú antes de montar, de modo que al actualizar queda **una sola** pestaña y no quedan páginas huérfanas (`user11`/`user12` duplicadas).
- **`update` ejecutaba el código viejo aún cargado en memoria.** Ahora, tras copiar el script nuevo, re-ejecuta `webdata` y `mountui` desde el binario ya actualizado, para que los datos del panel y el montaje los genere el código nuevo (los datos salían en formato de la versión anterior, sin `domain`).

## [v0.2.0] - 2026-12-23

### Añadido
- **Gestor de DNS local (split-horizon)** en el panel: tabla tipo "ventana DHCP" con los **dispositivos en línea** (hostname editable a la izquierda, IP a la derecha) y un botón **Aplicar** por fila que crea `address=/<host>.<dominio>/<ip>` en `dnsmasq.conf.add` y recarga dnsmasq. Botón **Quitar** para las entradas ya mapeadas.
  - Así el **comodín Let's Encrypt** vale también dentro de la LAN (confianza automática, sin instalar la CA raíz).
  - Comandos: `dnsadd <host> <ip>`, `dnsdel <host>`, `setdomain <dominio>`, `clients`.
  - El dominio base se toma por defecto del **DDNS del router** (`ddns_hostname_x`).
- Nuevos campos en los datos del panel: `domain`, `clients`, `dnsmap`.

### Seguridad
- El hostname y la IP se **sanean** antes de escribir en `dnsmasq.conf.add` (hostname `[a-z0-9-]`, IP numérica), y el alta/baja **preserva** el resto del fichero (entradas existentes y de otros add-ons).

### Documentación
- Manual PDF con imágenes (instalación, opciones, convivencia CA local/Let's Encrypt, DNS-01, panel) y apartado de ayuda.
- Ejemplos de dominio genéricos (`example.com`) en toda la documentación pública.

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
