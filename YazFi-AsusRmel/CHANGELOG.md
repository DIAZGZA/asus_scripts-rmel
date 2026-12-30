# Changelog

Novedades de este fork (**DIAZGZA/YazFi-AsusRmel**) respecto al YazFi original de
[jackyaz](https://github.com/jackyaz/YazFi). Fork bajo **GPL-3.0**; todo el mérito de YazFi es de jackyaz.

## [v4.4.6-rmel.1] — 2026-12-30

> Panel: muestra la VPN-puente configurada en cada SSID (tipo + interfaz + subred).

### Panel
- Bajo **"VPN Client No."** de cada red de invitados que tenga `REMOTEIFACE`/`REMOTESUBNET` configurados (función «split», #1), el panel muestra ahora el **tipo de VPN** (WireGuard / OpenVPN / PPTP / IPsec), la **interfaz** (p. ej. `wg21`) y la **subred remota** a la que llega (p. ej. `192.168.0.0/24`).
- Implementado como bloque añadido al final de `YazFi_www.asp` (lee `yazfi_settings`, ya cargado por `get_conf_file`); **no modifica** el resto del panel, así que si algo fallara solo no se mostraría el extra.

## [v4.4.5-rmel.1] — 2026-12-22

> Sube `SCRIPT_VERSION` a **v4.4.5-rmel.1** (el fork sirve su propio endpoint de versión, así que el panel ya avisa de "actualización disponible" de verdad, no solo por md5).

### Nuevo
- **Horario on/off por SSID** (#2). Variables nuevas por red de invitados:
  - `wlXY_SCHEDULE` (`true`/`false`), `wlXY_SCHEDULESTART` y `wlXY_SCHEDULEEND` (formato `HH:MM`, ventana en que el SSID está **disponible**), `wlXY_SCHEDULEDAYS` (días en que se aplica: dígitos `0`=domingo…`6`=sábado, p. ej. `12345` lun‑vie; vacío/`*` = todos).
  - Fuera de horario, YazFi **corta la conectividad** del SSID (sin reiniciar la WiFi; el SSID sigue visible pero sin internet/LAN). Se re‑evalúa por cron cada 5 min (`schedcheck`) y en cada *apply*, así el estado es siempre consistente.
- **Límite de velocidad por SSID** (#3). Variables nuevas por red de invitados:
  - `wlXY_DOWNLIMIT` y `wlXY_UPLIMIT` en **Mbit/s** (vacío = sin límite). Se aplica con `tc`/HTB **solo en la interfaz del invitado** (bajada por HTB en egress, subida por *policer* en ingress), aislado del QoS del WAN/IPTV.

## [v4.4.4-rmel.2] — 2026-12-22

### Nuevo
- **Acceso a subred remota / VPN por SSID** (función «split»). Nuevas variables por red de invitados:
  - `wlXY_REMOTESUBNET` — subred(es) remota(s) a las que puede llegar el SSID (vacío = desactivado; admite varias separadas por comas; `0.0.0.0/0` = todo el tráfico por esa vía).
  - `wlXY_REMOTEIFACE` — por dónde enruta: interfaz propia/túnel (p. ej. `wg21`), cliente VPN nativo (`wgc1`–`wgc5`, `tun11`–`tun15`), servidor VPN (`wgs1`, `tun21`), `vpndirector` (lo gestiona VPN Director) o vacío (autodetección por la tabla de rutas).
  - Añade solo el permiso **FORWARD** necesario (el enrutado y el NAT los pone el túnel o VPN Director), de modo que un SSID aislado puede alcanzar una subred remota manteniendo la salida a Internet local. Pensado para redes de invitados que deben llegar a otra sede por un túnel WireGuard.

### Panel
- **Logo** integrado en la cabecera del panel (difuminado, se funde con el fondo del panel; sin recuadro ni bordes blancos).
- **Interfaz en español**: descripción, etiquetas de la tabla, cabeceras de sección/columna, botones (Comprobar/Aplicar), radios «Sí/No» y **tooltips de ayuda**.

## [v4.4.4-rmel.1] — 2026-12-22

### Revivido / Distribución
- Restauradas la **instalación** y la **auto-actualización** sirviendo **todos** los recursos desde el *raw* de este fork (el CDN original `jackyaz.io` está fuera de servicio).
- Recreada la estructura de rutas virtuales que servía `jackyaz.io`: `install/`, `update/`, `version/`, `md5/`, `404/`, `files/`, `install-success/`.
- `shared-jy` (tema/JS de la interfaz) **incluido dentro del propio fork** (autocontenido).

### Compatibilidad con firmware nuevo (SDN, p. ej. RT-BE88U)
- `Mount_WebUI`: ancla del menú cambiada a `Guest_network.asp` para que la pestaña se inserte también en firmware con **SDN** (donde la entrada usa un ternario `SDN.asp`/`Guest_network.asp`).
- Página web `YazFi_www.asp`:
  - Eliminados `/tmhist.js` y `/tmmenu.js` (404 en el firmware actual).
  - Añadido `/js/httpApi.js` (necesario para `show_menu()` y las APIs del router).
  - jQuery del firmware (`/js/jquery.js`) en vez del antiguo de `shared-jy`.
  - Eliminado el manejador `onunload` (bloqueado por *Permissions-Policy* en Chrome/firmware nuevo).
  - **Eliminado `jQuery.noConflict()`**, que liberaba la variable global `$` y dejaba el panel sin menú (`Uncaught TypeError … 'inArray'/'each'/'ajax'`). Ahora `var $j = jQuery;`.

### Documentación / Marca
- **README reescrito en español** (con nota bilingüe), manteniendo crédito a jackyaz y la licencia GPL-3.0.
- **Nuevo logo e icono** (`assets/`): sombrero de mago *Merlin* que emite ondas WiFi de invitados; lema «for Entware Add-ons»; firma **DIAZGZA**.

Basado en **YazFi v4.4.4** de [jackyaz](https://github.com/jackyaz/YazFi).
