<p align="center">
  <img src="assets/logo-panel.svg" alt="NetMon - Monitor de Red - for Entware Add-ons - DIAZGZA" width="460">
</p>

<h1 align="center">NetMon · Monitor de Red para ASUSWRT-Merlin</h1>

<p align="center">
  <i>Interfaces, puertos, IP, tx/rx y tiempo — en vivo, dentro de la WebUI del router.</i><br>
  <sub>for Entware Add-ons · by DIAZGZA · Licencia MIT</sub>
</p>

---

**NetMon** añade una pestaña propia a la interfaz web de tu router ASUS (ASUSWRT-Merlin) con un monitor de red completo y en tiempo real. Pensado y probado en el **RT-BE88U** (firmware WiFi 7 / SDN), reutilizando el patrón de los add-ons del ecosistema Entware.

## Características

- **Mapa de puertos físicos** con LEDs de color, como los del propio router:
  - ⚫ gris = apagado (sin enlace)
  - 🟢 verde = 10/100 Mbps
  - 🔵 azul = 1 Gbps
  - 🟦 cian = 2.5 Gbps
  - 🟠 naranja = 5 Gbps
  - 🟡 oro = 10 Gbps
  
  Distingue el rol **WAN/LAN**, la capacidad del puerto (1G/2.5G/5G/10G) y los puertos **SFP+/fibra**.
- **Grupos de interfaces**: WAN/Internet, LAN (puente), WiFi, VPN, AiMesh, otras y sistema. Para cada una: estado, IP v4/v6, MAC, MTU, SSID, sobre qué interfaz va (p. ej. `vlan2` sobre `eth9`), puente y velocidad de enlace.
- **tx/rx en vivo**: ritmo de bajada ▼ y subida ▲ por interfaz, más los totales acumulados, errores y descartes. Muestreo cada 2 s mediante un demonio ligero (lee `/proc/net/dev`, no satura la CPU).
- **Buscar actualizaciones** desde el propio panel.
- **100 % en español** y persistente a reinicios.

## Requisitos

- Router ASUS con firmware **ASUSWRT-Merlin**.
- **Custom scripts** habilitados (`/jffs`), SSH activo.

## Instalación

Conéctate por SSH al router y ejecuta:

```sh
/usr/sbin/curl -fsL --retry 3 "https://raw.githubusercontent.com/DIAZGZA/Netmon-AsusRmel/master/install/NetMon" -o /jffs/scripts/NetMon && chmod 0755 /jffs/scripts/NetMon && /jffs/scripts/NetMon install
```

Después, abre la WebUI del router y pulsa la pestaña **NetMon** (en el menú lateral).

## Uso

| Comando | Acción |
|---|---|
| `/jffs/scripts/NetMon startup` | Monta la pestaña y arranca el demonio (automático al reiniciar) |
| `/jffs/scripts/NetMon update` | Actualiza a la última versión |
| `/jffs/scripts/NetMon checkupdate` | Comprueba si hay versión nueva |
| `/jffs/scripts/NetMon uninstall` | Desinstala por completo |

## Licencia

[MIT](LICENSE) © 2026 DIAZGZA
