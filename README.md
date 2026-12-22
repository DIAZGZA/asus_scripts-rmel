# Addons para Asuswrt-Merlin

Dos addons independientes que añaden una pestaña a la web del router. Hechos para el ASUS RT-BE88U con Merlin 3006.

| Carpeta | Pestaña | Para qué sirve |
| --- | --- | --- |
| [`panel-estado`](panel-estado) | Panel Estado | CPU, memoria, temperatura, internet, WiFi y puertos. Avisa de anomalías y recomienda mejoras. |
| [`fibra-gpon`](fibra-gpon) | Fibra GPON | Señal, estado, temperatura y errores del módulo SFP Huawei MA5671A. |
| [`LocalCa-Letscripts`](LocalCa-Letscripts) | LocalCA | Autoridad de certificación local (cliente mTLS / servidor) + Let's Encrypt por DNS-01 (Dynu) con despliegue a proxy. |

> Probados en un entorno simulado. Haz una copia de la configuración del router antes de instalarlos.

## Instalar

Activa SSH solo para la LAN en Administración > Sistema, entra en el router por SSH y pega la línea del addon que quieras.

Panel Estado:

```sh
curl -fsSL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/panel-estado/instalar.sh -o /tmp/pe.sh && sh /tmp/pe.sh
```

Fibra GPON (pide la IP, el usuario y la contraseña del módulo):

```sh
curl -fsSL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/fibra-gpon/instalar.sh -o /tmp/fg.sh && sh /tmp/fg.sh
```

LocalCA (requiere Entware montado):

```sh
/usr/sbin/curl -fsL "https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/LocalCa-Letscripts/LocalCA" -o /jffs/scripts/LocalCA && chmod 0755 /jffs/scripts/LocalCA && /jffs/scripts/LocalCA install
```

## Usarlos desde amtm

El instalador los añade a los scripts personales de amtm, y aparecen en su menú como `p1`, `p2`, etc. Desde ahí se consultan, actualizan y desinstalan.

Si no aparecen, abre `amtm`, elige `p` y añade estas rutas:

```
/jffs/addons/panelestado/panel-estado.sh
/jffs/addons/fibragpon/fibra-gpon.sh
```
