<p align="center">
  <img src="assets/logo.svg" width="470" alt="AiMesh Rmel para Asuswrt-Merlin"/>
</p>

<p align="center">
  <b>Gestión avanzada de nodos AiMesh para routers ASUS con Asuswrt-Merlin.</b><br>
  Una pestaña propia en la interfaz del router, parte del hub <a href="https://github.com/DIAZGZA/asus_scripts-rmel">asus_scripts-rmel</a>.
</p>

<p align="center">
  <b>Español</b> ·
  <a href="docs/README.en.md">English</a> ·
  <a href="docs/README.fr.md">Français</a> ·
  <a href="docs/README.it.md">Italiano</a> ·
  <a href="docs/README.de.md">Deutsch</a> ·
  <a href="docs/README.pt.md">Português</a>
</p>

---

## Qué es

**AiMesh Rmel** añade una pestaña **«AiMesh»** a la interfaz web de tu router principal (CAP) desde la que ves y gestionas **todos los nodos AiMesh** de la malla, con mucho más detalle del que ofrece la interfaz de serie.

El router principal consulta cada nodo por SSH (`dbclient`, usando el mismo usuario y clave de administrador de la red) y reúne toda la información en un único panel. No hay que instalar nada en los nodos.

## Funciones

| Área | Qué muestra / hace |
|------|--------------------|
| 🗺️ **Inventario** | IP, MAC, modelo, firmware, tiempo encendido, temperatura, CPU y RAM de cada nodo; en línea / sin acceso |
| 📡 **Malla por banda** | SSID de la red mesh en **2,4 / 5 / 6 GHz** |
| 🔗 **Backhaul** | Tipo de enlace con el router (WiFi 5 GHz / 2,4 GHz o cable), **RSSI** y **velocidad** del enlace ↓/↑ |
| 🧩 **Puertos Ethernet** | Estado y velocidad de cada puerto + **contadores** RX/TX, **errores** y **colisiones** (a nivel de puerto) |
| 📶 **Clientes WiFi** | Por banda, con **velocidad de enlace**, **RSSI**, **tiempo de conexión**, **paquetes y bytes RX/TX** y **reintentos** por dispositivo |
| 🔌 **Clientes por cable** | Equipos cableados tras el nodo, con su **puerto** (presencia; ver nota) |
| 💾 **USB y servicios** | Almacenamiento USB montado, Entware y servicios activos del nodo |
| ⬆️ **Actualizar firmware** | Flasheo directo del nodo con una imagen `.pkgtb` del USB del router, con **comprobación de modelo** y reinicio vigilado |
| 🔄 **Reiniciar / Re-onboard** | Reinicia el nodo o fuerza la reconexión del backhaul |
| 🗄️ **Copia de seguridad** | Empaqueta `/jffs` (con permisos) + `nvram` del nodo y lo envía a **SMB** y/o **FTP** |
| 📄 **Informe PDF** | Exporta todo el panel a PDF desde el navegador |

> **Nota sobre clientes por cable:** el conmutador de estos routers **no** expone contadores por dispositivo (RX/TX/colisiones por MAC), solo **por puerto**. Por eso de los equipos cableados se muestra su presencia y puerto, y los contadores de tráfico se dan a nivel de puerto (sección «Puertos Ethernet»). Es el máximo posible en este hardware.

## Requisitos

- Router ASUS con **Asuswrt-Merlin** actuando como **router principal (CAP)** de una red AiMesh.
- **Custom scripts (JFFS)** activados (*Administración → Sistema*).
- Acceso **SSH** activado en router y nodos (puerto 222) — los nodos AiMesh lo comparten con el CAP.
- Las **credenciales de administrador** de la red (ver abajo).
- *(Opcional)* Un **USB** en el router para guardar las imágenes de firmware y, si quieres, como origen de copias.

## Instalación

Por SSH en el **router principal**:

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Aimesh_Rmel/instalar.sh | sh
```

Luego abre la interfaz del router y entra en la pestaña **«AiMesh»**. (Si no aparece, recarga con **Ctrl + F5**.)

## Credenciales

El addon necesita el usuario y la clave de administrador de la red para hablar con los nodos:

- Si tienes **MerlinAU** instalado, las toma automáticamente de su configuración.
- Si no, fíjalas a mano por SSH:

```sh
/jffs/addons/aimeshrmel/aimesh.sh creds <usuario> <clave_admin>
```

Se guardan solo en el router, en `aimesh.conf` con permisos `600`. **Nunca salen del router.**

## Copias de seguridad (SMB / FTP)

Edita `/jffs/addons/aimeshrmel/aimesh.conf` y añade el destino que quieras:

```ini
# SMB (Samba / carpeta de red)
smb_unc=//192.168.1.10/backups
smb_user=usuario
smb_pass=clave
smb_path=aimesh-backup

# FTP
ftp_host=192.168.1.10
ftp_user=usuario
ftp_pass=clave
ftp_path=/aimesh-backup
```

Después, el botón **«Backup»** de cada nodo genera la copia y la envía al destino configurado.

## Firmware de los nodos

1. Copia la imagen oficial `.pkgtb` del modelo del nodo a un USB del router (por defecto se busca en el primer USB montado; se puede fijar `fwdir=` en `aimesh.conf`).
2. En la pestaña AiMesh, despliega **«Actualizar firmware»** del nodo, elige la imagen y pulsa **«Flashear este nodo»**.
3. El addon comprueba que la imagen es del modelo correcto, inicia sesión en el nodo y la sube por `upgrade.cgi`. El nodo valida, graba y se reinicia (~1-2 min) con re-onboarding.

> ⚠️ El flasheo solo afecta al **nodo** elegido, nunca al router principal. Aun así, no apagues nada durante el proceso.

## Seguridad y privacidad

- Todo ocurre **dentro de tu red**: el router habla con sus nodos por SSH; nada se envía a Internet.
- Las credenciales se guardan solo en el router (`aimesh.conf`, permisos `600`).
- El agente que se ejecuta en cada nodo (`nodeagent.sh`) es de **solo lectura**: no cambia nada del nodo.
- Las acciones que modifican un nodo (reiniciar, re-onboard, flashear, copia) piden **confirmación** y quedan registradas en `aimesh.log`.

## Desinstalar

```sh
/jffs/addons/aimeshrmel/aimesh.sh desinstalar
```

## Aviso

Proyecto personal **no oficial**. *AiMesh*, *ASUS* y *Asuswrt-Merlin* son marcas de sus respectivos propietarios; este addon no está afiliado a ellos. Úsalo bajo tu responsabilidad.

---

<p align="center"><sub>DIAZGZA · parte de <a href="https://github.com/DIAZGZA/asus_scripts-rmel">asus_scripts-rmel</a></sub></p>
