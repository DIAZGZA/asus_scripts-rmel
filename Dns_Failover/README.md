<p align="center"><img src="assets/logo.png" alt="DNS FaiLover" width="460"/></p>

<p align="center">
<a href="README.md">Español</a> ·
<a href="docs/README.en.md">English</a> ·
<a href="docs/README.fr.md">Français</a> ·
<a href="docs/README.it.md">Italiano</a> ·
<a href="docs/README.de.md">Deutsch</a> ·
<a href="docs/README.pt.md">Português</a>
</p>

# DNS FaiLover

Segundo proveedor **DDNS** con **failover de DNS por salud** para routers **Asuswrt‑Merlin**. Parte del hub [`asus_scripts-rmel`](https://github.com/DIAZGZA/asus_scripts-rmel): añade una pestaña propia en la interfaz del router.

Sirve para dos cosas a la vez:

- **Redundancia de proveedor** — publica tu IP pública en un **segundo** proveedor DNS/DDNS, de modo que si el DNS de tu proveedor principal (p. ej. Dynu) tiene una caída, tu dominio/hostname sigue resolviendo.
- **Failover por salud** — vigila un objetivo (tu sede o servicio principal) y, si **cae**, conmuta el registro DNS a una **IP de respaldo** (p. ej. la IP pública de tu otra casa, que llega a los servicios por la VPN). Cuando el primario se recupera, vuelve solo.

Se integra con **[LocalCA](https://github.com/DIAZGZA/asus_scripts-rmel)**: lee de él el dominio y la IP, puede pedirle que **despliegue el certificado comodín y recargue Caddy** en la sede de respaldo al conmutar, y publica un **fichero de estado** para que LocalCA/el panel reflejen qué sede está sirviendo.

## Lista de proveedores

Se apoya en **inadyn** (incluido en Asuswrt‑Merlin) para una lista amplia, más un **driver propio para Gandi LiveDNS**:

`Dynu` · `Cloudflare` · `DuckDNS` · `No‑IP` · `FreeDNS (afraid.org)` · `DynDNS / dyndns2` · `Google Domains` · `OVH` · `deSEC` · `DNSExit` · `DNS‑O‑Matic` · `dynv6` · `SPDYN` · `Strato` · `ZoneEdit` · `easyDNS` · `nsupdate.info` · `freemyip` · `ChangeIP` · **`Gandi LiveDNS`** · `Personalizado (dyndns2)`

## Requisitos

- Router ASUS con **Asuswrt‑Merlin** y **Entware** (`/opt`), con el hub `asus_scripts-rmel`.
- **inadyn** (viene con Merlin) para todos los proveedores salvo Gandi.
- Una cuenta en el segundo proveedor DDNS/DNS que elijas.
- *(Opcional pero recomendado)* el addon **LocalCA** instalado, para la integración de certificados.

## Instalación

Por SSH en el router (como en el resto del hub):

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Dns_Failover/instalar.sh | sh
```

Luego abre la interfaz del router → menú lateral → pestaña **«DNS FaiLover»** (junto a los demás addons del hub). La primera vez, recarga con **Ctrl+F5**.

## Configuración (desde el panel)

| Campo | Qué es |
|---|---|
| **Modo** | *Ambos* (redundancia + failover), solo *redundancia* o solo *failover*. |
| **Proveedor DDNS** | El segundo proveedor (lista de arriba). |
| **Host / FQDN** | El nombre a actualizar en ese proveedor. |
| **Usuario / ID / Zona** y **Clave / Token / API key** | Credenciales del proveedor (la pista del panel dice qué poner en cada uno). Se guardan **solo en el router** (`dnsfailover.conf`, permisos `600`). |
| **Extra** | Para Gandi, tu dominio base; para *Personalizado*, parámetros `dyndns2` de inadyn. |
| **Objetivo a vigilar** | Qué se comprueba para saber si el primario está vivo: una URL, un host (ping) o `host:puerto`. |
| **IP de respaldo** | IP a publicar cuando el primario cae (normalmente la IP pública de la otra sede). |
| **IP primaria** | Opcional; vacío = IP pública (WAN) automática del router. |
| **Desplegar cert con LocalCA** | Al conmutar, pide a LocalCA desplegar el certificado y recargar Caddy. |

El botón **Probar ahora** publica inmediatamente en el proveedor y te dice el resultado. El **watchdog** (cron, cada 5 min) vigila la salud y conmuta solo.

## Cómo funciona el failover entre dos sedes

Instálalo en **cada router** (p. ej. casa A y casa B). En cada uno configuras como *objetivo a vigilar* el servicio de la **otra** sede y como *IP de respaldo* la **propia**. Cuando una sede detecta que la principal ha caído, publica su IP en el segundo DNS, de forma que el dominio pase a resolver a la sede que sigue en pie (que alcanza los servicios de la caída por la VPN). Al recuperarse, el DNS vuelve a la sede principal.

## Seguridad

- Las credenciales de los proveedores se guardan **solo en el router**, en `dnsfailover.conf` con permisos `600`, y nunca salen de él salvo hacia el propio proveedor que elijas.
- El panel nunca muestra las claves ya guardadas (solo indica que existen).

## Desinstalar

Desde el router: `dnsfailover.sh desinstalar` (o desde amtm). Quita la pestaña y el cron; la configuración en `/jffs/addons/dnsfailover` se conserva por si reinstalas (bórrala a mano si quieres).

## Aviso

Proyecto personal, sin relación con ASUS ni con los proveedores DNS mencionados. Úsalo bajo tu responsabilidad.

---
<p align="right"><sub>DIAZGZA · asus_scripts-rmel</sub></p>
