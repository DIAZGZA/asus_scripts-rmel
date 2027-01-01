# Addons para Asuswrt-Merlin

Colección de addons que añaden una pestaña a la web del router ASUS (RT-BE88U con Merlin 3006). Los tres primeros se instalan desde este repo; **YazFi** y **NetMon** son forks propios que se mantienen aquí como catálogo, pero se instalan y auto‑actualizan desde su propio repositorio.

| Carpeta | Pestaña | Para qué sirve |
| --- | --- | --- |
| [`panel-estado`](panel-estado) | Panel Estado | CPU, memoria, temperatura, internet, WiFi y puertos. Avisa de anomalías y recomienda mejoras. |
| [`panel-servicios`](panel-servicios) | Servicios | Cron, watchdogs, addons instalados, puertos en escucha y scripts de evento del router. Avisa de anomalías. Botón de buscar/actualizar. |
| [`fibra-gpon`](fibra-gpon) | Fibra GPON | Señal, estado, temperatura y errores del módulo SFP Huawei MA5671A. |
| [`LocalCa-Letscripts`](LocalCa-Letscripts) | LocalCA | Autoridad de certificación local (cliente mTLS / servidor) + Let's Encrypt por DNS-01 (Dynu) con despliegue a proxy. |
| [`YazFi-AsusRmel`](YazFi-AsusRmel) | YazFi | Redes de invitados por SSID: subred/DHCP propios, acceso a LAN y a subred remota por VPN/túnel, horario on/off y límite de velocidad. Fork de [jackyaz/YazFi](https://github.com/jackyaz/YazFi) · repo propio: [DIAZGZA/YazFi-AsusRmel](https://github.com/DIAZGZA/YazFi-AsusRmel). |
| [`Netmon-AsusRmel`](Netmon-AsusRmel) | NetMon | Monitor de interfaces de red del router: puertos, IP, tráfico tx/rx y uptime · repo propio: [DIAZGZA/Netmon-AsusRmel](https://github.com/DIAZGZA/Netmon-AsusRmel). |
| [`Aimesh_Rmel`](Aimesh_Rmel) | AiMesh | Gestión avanzada de los nodos AiMesh: inventario, malla por banda 2,4/5/6 GHz, backhaul (RSSI/velocidad), puertos con contadores/errores/colisiones, clientes WiFi con stats por dispositivo y cableados por puerto, USB/servicios, **actualizar firmware**, reiniciar/re-onboard, **backup a SMB/FTP** e informe PDF. |
| [`Dns_Failover`](Dns_Failover) | DNS FaiLover | Segundo proveedor **DDNS** con **failover de DNS por salud**: publica tu IP en un 2º proveedor (Dynu/Cloudflare/DuckDNS/No-IP/Gandi/… vía inadyn) y, si el primario cae, conmuta a una IP de respaldo (otra sede). Se integra con **LocalCA** (dominio/IP, despliegue de cert al conmutar, estado). |

> Probados en un entorno simulado. Haz una copia de la configuración del router antes de instalarlos.

## Instalar

Activa SSH solo para la LAN en Administración > Sistema, entra en el router por SSH y pega la línea del addon que quieras.

Panel Estado:

```sh
curl -fsSL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/panel-estado/instalar.sh -o /tmp/pe.sh && sh /tmp/pe.sh
```

Panel Servicios (cron, watchdogs, addons, puertos UI y scripts):

```sh
curl -fsSL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/panel-servicios/instalar.sh -o /tmp/ps.sh && sh /tmp/ps.sh
```

Fibra GPON (pide la IP, el usuario y la contraseña del módulo):

```sh
curl -fsSL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/fibra-gpon/instalar.sh -o /tmp/fg.sh && sh /tmp/fg.sh
```

AiMesh (ejecútalo en el router principal/CAP de la red AiMesh):

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Aimesh_Rmel/instalar.sh | sh
```

DNS FaiLover (segundo DDNS + failover; usa inadyn, ya en Merlin):

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Dns_Failover/instalar.sh | sh
```

LocalCA (requiere Entware montado):

```sh
/usr/sbin/curl -fsL "https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/LocalCa-Letscripts/LocalCA" -o /jffs/scripts/LocalCA && chmod 0755 /jffs/scripts/LocalCA && /jffs/scripts/LocalCA install
```

YazFi y NetMon son forks propios; se instalan y auto‑actualizan desde **su** repositorio (no desde este), por eso usan su raw de GitHub:

```sh
# YazFi (redes de invitados)
/usr/sbin/curl -fsL --retry 3 "https://raw.githubusercontent.com/DIAZGZA/YazFi-AsusRmel/master/install/YazFi.sh" -o /jffs/scripts/YazFi && chmod 0755 /jffs/scripts/YazFi && /jffs/scripts/YazFi install

# NetMon (monitor de red)
/usr/sbin/curl -fsL --retry 3 "https://raw.githubusercontent.com/DIAZGZA/Netmon-AsusRmel/master/install/NetMon" -o /jffs/scripts/NetMon && chmod 0755 /jffs/scripts/NetMon && /jffs/scripts/NetMon install
```

## Usarlos desde amtm

El instalador los añade a los scripts personales de amtm, y aparecen en su menú como `p1`, `p2`, etc. Desde ahí se consultan, actualizan y desinstalan.

Si no aparecen, abre `amtm`, elige `p` y añade estas rutas:

```
/jffs/addons/panelestado/panel-estado.sh
/jffs/addons/fibragpon/fibra-gpon.sh
```
