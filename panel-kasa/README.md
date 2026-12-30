<p align="center"><img src="assets/logo.svg" alt="Panel Kasa" width="440"></p>

# Panel Kasa

Addon para **Asuswrt-Merlin** (probado en ASUS RT-BE88U) que añade una pestaña **Kasa** a la web del router para **controlar y vigilar tus enchufes inteligentes TP-Link Kasa** (HS100/HS110/KP115…) hablando su **protocolo local** (TCP 9999), **sin pasar por la nube**.

## Qué hace

- **Control y consumo en vivo** — tabla con tus enchufes (alias, IP, modelo), **estado ON/OFF** con botones para **encender/apagar** y **reiniciar** (power-cycle), y para los que tienen medidor (HS110/KP115) la **potencia (W), voltaje (V) y corriente (A)** al momento.
- **Descubrimiento** — botón «Buscar enchufes» (escanea el puerto 9999 de tu LAN) y alta manual por IP.
- **Histórico de consumo + coste** — gráfica de **potencia (W)** por enchufe, **consumo del día (kWh)** leído del propio enchufe y **estimación de gasto en €** con un **€/kWh configurable**.
- **Reinicio 1-clic + horarios** — botón de power-cycle (apaga unos segundos y enciende, útil para reiniciar módem/ONT/AP) y **programaciones** (encender/apagar a una hora, vía el cron del router).
- **Watchdog por dispositivo** — vigila un host por ping; si deja de responder, **reinicia automáticamente** el enchufe asociado (idea del `nodemon` de uKasa).

Incluye **versión visible** y botón **«Buscar actualización»** (compara con el repositorio y ofrece **Actualizar ahora**).

> El protocolo Kasa de este addon está validado contra los payloads del script uKasa. El control se hace en tu red local; nada sale a Internet.

## Instalar

Activa SSH solo para la LAN en *Administración > Sistema*, entra por SSH y pega:

```sh
curl -fsSL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/panel-kasa/instalar.sh -o /tmp/pk.sh && sh /tmp/pk.sh
```

Después abre la web del router: **Administración (o Addons) > Kasa**. En la primera instalación busca enchufes automáticamente; si no aparecen, usa «Buscar enchufes» o añádelos por IP.

## Actualizar

Desde la pestaña, **Buscar actualización** → **Actualizar ahora**. O por consola:

```sh
/jffs/addons/panelkasa/panel-kasa.sh actualizar
```

## Desde consola / amtm

El instalador lo añade a los scripts personales de amtm (opción `p`). También:

```sh
/jffs/addons/panelkasa/panel-kasa.sh                 # menú
/jffs/addons/panelkasa/panel-kasa.sh datos           # vuelca el estado
/jffs/addons/panelkasa/panel-kasa.sh descubrir       # busca enchufes
/jffs/addons/panelkasa/panel-kasa.sh set 0 off       # apaga el enchufe 0
/jffs/addons/panelkasa/panel-kasa.sh cycle 0 5       # reinicia el enchufe 0 (5 s)
```

## Desinstalar

```sh
/jffs/addons/panelkasa/panel-kasa.sh desinstalar
```

## Cómo funciona

Un cron cada 2 minutos (`panel-kasa.sh cron`) consulta cada enchufe por el puerto 9999 y genera `kasa.json` en `/www/user/panelkasa/`; la pestaña lo lee y lo pinta. Los botones lanzan acciones vía `service-event`. Los horarios son entradas de `cru` que llaman a `panel-kasa.sh set …`, y el watchdog es un `cru` cada 2 min que hace ping y reinicia el enchufe si el host cae. Se monta con `am_get_webui_page` (mismo mecanismo que el resto del hub).

---

Parte de [**DIAZGZA/asus_scripts-rmel**](https://github.com/DIAZGZA/asus_scripts-rmel). Hecho para uso propio; pruébalo con una copia de seguridad del router.
