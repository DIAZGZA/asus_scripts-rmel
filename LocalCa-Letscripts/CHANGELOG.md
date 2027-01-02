# Changelog

Todas las versiones notables de **LocalCA** (for Entware Add-ons · by DIAZGZA).

El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/) y versionado [SemVer](https://semver.org/lang/es/).

## [v0.6.2] - 2027-01-02

### Añadido
- **Rutas «Solo LAN/VPN» en el proxy Caddy**: cada ruta tiene ahora un botón **Solo LAN / Abrir a internet** (e indicador 🏠 solo LAN / 🌐 internet). Al activarlo, Caddy responde **403 a cualquier IP que no sea privada** (`@ext not remote_ip private_ranges`), de modo que el servicio solo es accesible desde la **red local y por la VPN** (túnel `10.6.0.x`), pero **no desde internet**, aunque el `*.dominio` resuelva públicamente. Ideal para paneles internos (p. ej. un videoportero) que se publican con el comodín pero no deben quedar expuestos. Nuevo 8º campo `lanonly` en `caddy.routes` (retrocompatible), comando `LocalCA caddylan <host> <on|off> [dominio]`, y campo `lanonly` en los datos del panel.

## [v0.6.1] - 2027-01-02

### Añadido
- **Botón «↻ Actualizar» en DNS local (split-horizon)**: la tabla de *dispositivos en línea* era una foto fija (se generaba al arrancar o tras cada acción del panel), así que un equipo conectado después no aparecía (p. ej. un NSPanel recién encendido). Ahora la cabecera de la sección tiene un botón **Actualizar** que regenera los datos del panel en el router (relee la tabla ARP y los *leases* de dnsmasq) y refresca la lista al instante, sin cambiar nada más.

## [v0.5.0] - 2026-12-30

### Añadido
- **Ingress de add-ons de Home Assistant detrás de Caddy, compatible con todos los navegadores**: `Caddy_Gen` reescribe ahora la cookie `ingress_session` que emite HA a `SameSite=None; Secure; Partitioned` (CHIPS) en cada `reverse_proxy`. Antes, al servir un HAOS por Caddy, los paneles de add-ons con *ingress* daban **401: Unauthorized** en navegadores que bloquean cookies de terceros/entre sitios (p. ej. Opera; también afecta a Safari/Firefox con la protección antitracking), porque el navegador no reenviaba la cookie del iframe `/api/hassio_ingress/<token>/`. La reescritura solo toca la cookie `ingress_session` (no-op para cualquier otro host), así que es segura para proxys que no sean HA. Por IP directa ya funcionaba; ahora también por el dominio.

## [v0.4.4] - 2026-12-24

### Corregido
- **Las acciones del panel no llegaban al router en firmware 3006.x**: el nuevo `httpd` de ASUS descarta las variables nvram propias (`LocalCA_action`) en el *apply*, aunque sí ejecuta el `action_script`. Resultado: el botón **Aplicar** disparaba el servicio pero la orden llegaba vacía (ej. no se guardaba el *hostname* del DNS local). Ahora el panel **codifica la orden en hexadecimal dentro del nombre del servicio** (`start_LocalCAx<hex>`, misma técnica que usa scMerlin en 3006.x) y el script la decodifica. Compatible hacia atrás (se mantiene la vía por nvram para firmware antiguo). Límite técnico: ~56 bytes por acción (cubre DNS, certificados y casi todas las rutas; para contraseñas Basic Auth muy largas, usar SSH).

## [v0.4.3] - 2026-12-24

### Añadido
- **Manual avanzado en PDF con imágenes de proceso**: 6 maquetas del panel (datos genéricos) y pasos numerados que cubren crear, generar, editar, desplegar y redirigir. Se incluye el generador reproducible (`assets/make_manual.py` y `assets/make_manual_images.py`).

### Corregido
- **Mensaje de confirmación al añadir una ruta de Caddy**: mostraba un FQDN equivocado (el de la última ruta) porque `Caddy_Gen` pisaba la variable (en el shell del router no son locales); ahora el mensaje se construye antes de regenerar. La ruta guardada siempre fue correcta.

## [v0.4.2] - 2026-12-23

### Cambiado
- **Gestor de DNS local actualizado a Caddy**: el comodín split-horizon ya no habla de "NPM", sino del **proxy del router (Caddy)**. El campo «IP del proxy» ahora se **rellena automáticamente con la IP del router** (nuevo campo `lan_ip` en los datos del panel), para no confundirlo con otros equipos de la red (p. ej. un módulo SFP+). Placeholders de ejemplo revisados.

## [v0.4.1] - 2026-12-23

### Corregido
- **Caddy no arrancaba si el httpd del router usa el :80**: Caddy abría el **:80** para el redirect HTTP→HTTPS y chocaba con el servidor web del router (`bind: address already in use`), dejándolo parado. Se añade `auto_https disable_redirects` al bloque global del `Caddyfile`: Caddy sigue sirviendo HTTPS en **:443** y gestionando certificados, pero **ya no toca el :80** (lo deja para el router). Necesario para publicar en routers cuyo panel escucha en el 80 (p. ej. un segundo router con dominios propios).

## [v0.4.0] - 2026-12-23

### Añadido
- **Caddy multi-dominio**: cada ruta puede vivir en **su propio dominio** (no solo en el dominio base). Útil cuando el router publica varios dominios (p. ej. uno general y otro dedicado a Home Assistant). LocalCA genera **un bloque de sitio por dominio** en el `Caddyfile`, cada uno con **su propio certificado** (`<dominio>.crt/.key` si existe, o `tls internal`).
  - El formulario de rutas incorpora un campo **dominio** (con autocompletado de los dominios ya conocidos) junto al host y el backend.
  - El **host `@`** publica el **dominio raíz** (apex), p. ej. el propio `dominio.net`, además de los subdominios `host.dominio`.
  - Las rutas existentes de una sola línea (sin dominio) siguen funcionando igual: el dominio vacío equivale al **dominio base** (totalmente retrocompatible).
  - Comandos ampliados con `[dominio]` opcional: `caddyadd <host|@> <ip:puerto> [esquema] [dominio]`, `caddydel <host> [dominio]`, `caddyauth <host> <user> <pass> [dominio]`, `caddyauthoff <host> [dominio]`.
- **Copia de seguridad y restauración** (nueva sección del panel y comandos `backup` / `restore`): guarda/recupera en un `.tar.gz` toda la configuración — CA (clave privada), certificados, cuenta y certificados de Let's Encrypt, credenciales DNS, rutas y Basic Auth de Caddy, dominio y DNS local. La copia se guarda en `/jffs/addons/LocalCA.d/backups/` con permisos **600**; **contiene claves privadas**, por lo que debe sacarse por SCP y guardarse en lugar seguro (el panel nunca la expone por web).

### Corregido
- **El panel borraba el texto mientras se escribía**: el refresco automático (cada 8 s) reconstruía las tablas y vaciaba los campos antes de poder pulsar *Aplicar* (p. ej. al asignar un hostname en el DNS local). Ahora el refresco **se pausa automáticamente** mientras hay un campo del panel en edición (indicador «en edición (pausado)») y no vuelve a borrar lo tecleado.

## [v0.3.0] - 2026-12-23

### Añadido
- **Gestión completa del proxy inverso Caddy desde el panel** (nueva sección «Proxy inverso (Caddy)»), para que sea **el propio router** quien gestione los certificados y el reverse proxy, sin depender de Nginx Proxy Manager:
  - Tabla de **rutas host → backend** con alta/baja desde la interfaz: eliges el host (subdominio del dominio base), el backend `ip:puerto` y el esquema (**http**, **https** o **https sin verificar** para backends con certificado propio, como Home Assistant en 8123).
  - LocalCA **genera el `Caddyfile`** a partir de esa tabla (bloque global + TLS con el comodín de Let's Encrypt + un `reverse_proxy` por host + 404 de reserva), **lo valida** con `caddy validate` antes de aplicarlo y **recarga** Caddy.
  - Botón **Editar** por fila: precarga el formulario con el host, el backend y el esquema de esa ruta para modificarlos y volver a guardar (el alta es *upsert* y conserva la protección).
  - **Protección por host con usuario/contraseña (Basic Auth)**: botón **Proteger** por fila. La contraseña se convierte a **hash bcrypt** con `caddy hash-password` y en el router **solo se guarda el hash** (nunca el texto plano); el panel jamás muestra el hash.
  - Botón **Instalar Caddy** cuando no está presente: descarga el binario estático oficial (arm64/amd64/armv7), escribe el init de Entware (`S99caddy` con `HOME`/`XDG` persistentes), añade la regla de firewall del **:443** y lo deja arrancando en el boot. Reproducible en otro router.
  - Nuevos comandos: `caddyinstall`, `caddyadd <host> <ip:puerto> [http|https|https-noverify]`, `caddydel <host>`, `caddyauth <host> <user> <pass>`, `caddyauthoff <host>`, `caddygen`, `caddystatus`.
  - Nuevo bloque `caddy` en los datos del panel (estado instalado/corriendo, versión y rutas con su indicador de protección, sin exponer el hash).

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
