<p align="center"><img src="assets/logo.svg" alt="Panel Servicios" width="420"></p>

# Panel Servicios

Addon para **Asuswrt-Merlin** (probado en ASUS RT-BE88U) que añade una pestaña **Servicios** a la web del router con todo lo que mantiene el router "vivo" en un vistazo:

- **Tareas programadas (cron)**: todas las entradas de `cru l` con su programación, comando y etiqueta.
- **Watchdogs**: cualquier `*watchdog*.sh` de `/jffs/scripts` (p. ej. el del túnel WireGuard o el de USB/Caddy) con su estado: si está en cron, si es ejecutable, cuándo fue su última señal (edad del log) y la última línea.
- **Addons instalados**: lo que hay en `/jffs/addons` con su versión.
- **Puertos en escucha (UI y servicios)**: puertos TCP/UDP a la escucha, el programa que los abre y en qué dirección escuchan (marca en amarillo los que escuchan en **todas** las interfaces).
- **Scripts de evento de Merlin**: `services-start`, `firewall-start`, `nat-start`, `service-event`… los que existen, si son ejecutables y cuántas líneas propias tienen.
- **Procesos clave**: dnsmasq, httpd, dropbear, caddy, openvpn, nginx, cloudflared, tailscaled… con su estado (**activo** / **parado** / **no instalado**). Al pasar el ratón por el nombre aparece qué es cada uno, y cada proceso se **despliega** para ver sus PID, el ejecutable, de dónde viene (firmware / Entware / addon), los puertos que escucha y cómo se instala.
- **Anomalías**: avisa si los scripts JFFS están desactivados, si un watchdog no tiene cron, si un script de evento no es ejecutable, etc. Cuando un **watchdog ha perdido su cron**, aparece el botón **"Reparar cron de watchdogs"**, que lo vuelve a programar en `cru` (cada 2 min) sin duplicar los que ya estén.

Incluye **versión visible** y botón **"Buscar actualización"** (compara la versión instalada con la del repositorio y ofrece **Actualizar ahora** si hay una nueva).

> Solo lectura: no cambia nada del router, únicamente informa.

## Instalar

Activa SSH solo para la LAN en *Administración > Sistema*, entra por SSH y pega:

```sh
curl -fsSL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/panel-servicios/instalar.sh -o /tmp/ps.sh && sh /tmp/ps.sh
```

Después abre la web del router: **Administración (o Addons) > Servicios**.

## Actualizar

Desde la propia pestaña, con el botón **Buscar actualización** → **Actualizar ahora**. O por consola:

```sh
/jffs/addons/panelservicios/panel-servicios.sh actualizar
```

## Desde amtm

El instalador lo añade a los scripts personales de amtm (opción `p`); desde ahí se consulta, actualiza y desinstala. También:

```sh
/jffs/addons/panelservicios/panel-servicios.sh        # menú
/jffs/addons/panelservicios/panel-servicios.sh datos  # vuelca el estado por consola
```

## Desinstalar

```sh
/jffs/addons/panelservicios/panel-servicios.sh desinstalar
```

## Cómo funciona

Un cron cada 2 minutos (`panel-servicios.sh cron`) genera `servicios.json` en `/www/user/panelservicios/`; la pestaña lo lee y lo pinta, y el botón **Refrescar** fuerza una lectura nueva al momento vía `service-event`. La pestaña se monta con `am_get_webui_page` (mismo mecanismo que Panel Estado / Fibra GPON) y convive con los demás addons del hub.

---

Parte de [**DIAZGZA/asus_scripts-rmel**](https://github.com/DIAZGZA/asus_scripts-rmel). Hecho para uso propio; pruébalo con una copia de seguridad del router.
