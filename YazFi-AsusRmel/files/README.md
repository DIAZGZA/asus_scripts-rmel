<p align="center">
  <img src="assets/logo.svg" alt="YazFi" width="540">
</p>

<h1 align="center">YazFi — Redes WiFi de invitados mejoradas para AsusWRT-Merlin</h1>

<p align="center">
  <img src="https://img.shields.io/badge/versión-v4.4.4-1565C0">
  <img src="https://img.shields.io/badge/licencia-GPL--3.0-11B3C7">
  <img src="https://img.shields.io/badge/firmware-AsusWRT--Merlin-0A2A6B">
</p>

> **Fork mantenido / Maintained fork.** El repositorio original [jackyaz/YazFi](https://github.com/jackyaz/YazFi) está archivado y su CDN de instalación/actualización (`jackyaz.io`) está fuera de servicio, lo que rompe la instalación y la auto-actualización del original. Este fork lo restaura sirviendo **todos** los recursos (script, interfaz web y `shared-jy`) desde GitHub, y **añade compatibilidad con el firmware más nuevo (routers con SDN, p. ej. RT-BE88U)**. Todo el mérito de YazFi es de [jackyaz](https://github.com/jackyaz); sigue siendo libre bajo **GPL-3.0**. Mantenido por [DIAZGZA](https://github.com/DIAZGZA).
>
> _Upstream is archived and its `jackyaz.io` CDN is offline. This fork restores install/update by serving every asset from GitHub and adds support for the newest firmware (SDN routers). All credit to jackyaz; still GPL-3.0._

## ¿Qué es?

YazFi amplía las redes WiFi de invitados de AsusWRT-Merlin con, entre otras cosas:

- **Subred separada** por cada red de invitados (organiza tus dispositivos).
- **Redes WiFi dedicadas a VPN** (envía una red de invitados por un VPN client).
- **Restringir** a los invitados a contactar solo con el router (ICMP, DHCP, DNS, NTP, NetBIOS).
- **DNS local** para invitados y extensión de **DNS Filter** a las redes de invitados.
- **Aislamiento de clientes** y control de acceso LAN ↔ invitado (uni o bidireccional).

La configuración se hace desde un **panel web** integrado en la interfaz del router (sección *Guest Network*) o desde el **menú por terminal**.

## Novedades de este fork

- Instalación y actualización servidas íntegramente desde GitHub (sin depender de `jackyaz.io`).
- `shared-jy` (tema/JS de la interfaz) incluido dentro del propio fork.
- **Compatibilidad con firmware nuevo / SDN** (p. ej. RT-BE88U): se corrige el montaje de la pestaña del menú y varios problemas de la página web que impedían que el panel cargara (jQuery, `httpApi.js`, manejadores `unload`, `noConflict`).

## Requisitos

- [Asuswrt-Merlin](https://asuswrt.lostrealm.ca/) 384.5 o superior (para la interfaz web: 384.15/384.13_4 o superior).
- **Entware** instalado (amtm). Requiere `jq` y `column`.

## Instalación

Desde tu cliente SSH, pega este comando y pulsa Enter:

```sh
/usr/sbin/curl -fsL --retry 3 "https://raw.githubusercontent.com/DIAZGZA/YazFi-AsusRmel/master/install/YazFi.sh" -o /jffs/scripts/YazFi && chmod 0755 /jffs/scripts/YazFi && /jffs/scripts/YazFi install
```

Después, la configuración está disponible en la pestaña **YazFi** del menú del router (sección *Guest Network*).

## Uso

### Panel web
Configura YazFi desde la interfaz del router, en la sección *Guest Network* → pestaña **YazFi**.

### Terminal
Lanza el menú con:

```sh
YazFi
```

Si no tienes Entware en el `PATH`, usa la ruta completa: `/jffs/scripts/YazFi`.

## Ajustes (por red de invitados `wlXY`)

| Ajuste | Qué hace |
|--------|----------|
| `_ENABLED` | Activa YazFi para esta red de invitados (true/false). |
| `_IPADDR` | Dirección IP / subred de la red de invitados. |
| `_DHCPSTART` / `_DHCPEND` | Inicio y fin del rango DHCP (2–253 / 3–254). |
| `_DHCPLEASE` | Tiempo de concesión DHCP (120 s a 90 días; admite `s`, `m`, `h`, `d`, `w`; `0`/`I` = infinito). |
| `_DNS1` / `_DNS2` | Resolutores DNS primario y secundario. |
| `_FORCEDNS` | Forzar/redirigir las peticiones DNS de los invitados a `_DNS1` (true/false). |
| `_REDIRECTALLTOVPN` | Enviar el tráfico de la red de invitados por una VPN (true/false). |
| `_VPNCLIENTNUMBER` | Número del VPN Client por el que enviar el tráfico (1–5). |
| `_TWOWAYTOGUEST` | Acceso **bidireccional** LAN ↔ red de invitados (true/false). |
| `_ONEWAYTOGUEST` | Acceso **unidireccional**: la LAN inicia conexiones hacia los invitados, no al revés (true/false). |
| `_CLIENTISOLATION` | Impide que los clientes de la red de invitados se vean entre sí (true/false). |

## Reglas de firewall propias

YazFi ejecuta tus scripts después de montar la red de invitados. Crea un `.sh` ejecutable en:

```sh
/jffs/addons/YazFi.d/userscripts.d/mi_script.sh
chmod +x /jffs/addons/YazFi.d/userscripts.d/mi_script.sh
```

Ejemplo (permitir a un invitado de 2,4 GHz hablar con una IP concreta de la LAN, con acceso "una vía" activado):

```sh
#!/bin/sh
iptables -I YazFiFORWARD -i wl0.1 -o br0 -d 192.168.1.50 -j ACCEPT
```

## Créditos y licencia

YazFi es obra de [**jackyaz**](https://github.com/jackyaz). Este fork solo restaura su distribución y añade compatibilidad con firmware nuevo. Software libre bajo [**GPL-3.0**](https://opensource.org/licenses/GPL-3.0).

Soporte original de la comunidad: [Asuswrt-Merlin AddOns en SNBForums](https://www.snbforums.com/forums/asuswrt-merlin-addons.60/?prefix_id=13).
