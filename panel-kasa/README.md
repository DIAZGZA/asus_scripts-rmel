<p align="center"><img src="assets/logo.svg" alt="Panel Kasa" width="440"></p>

# Panel Kasa (+ Tapo)

Addon para **Asuswrt-Merlin** (probado en ASUS RT-BE88U) que añade una pestaña a la web del router para **controlar y vigilar tus dispositivos TP-Link** hablando sus **protocolos locales**, **sin pasar por la nube**:

- **Kasa** (HS100/HS110/KP115…) por su protocolo local (**TCP 9999**).
- **Tapo** (hub **H200** y sus sensores T100/T110/T300/T315…, y enchufes Tapo) por el transporte cifrado **SslAesTransport** (HTTPS 443) sobre el protocolo de cámara, resuelto e implementado aquí solo con `openssl` + `curl` del router.

## Qué hace

- **Control y consumo en vivo** — tabla con tus enchufes (alias, IP, modelo), **estado ON/OFF** con botones para **encender/apagar** y **reiniciar** (power-cycle), y para los que tienen medidor (HS110/KP115) la **potencia (W), voltaje (V) y corriente (A)** al momento.
- **Descubrimiento** — botón «Buscar enchufes» (escanea el puerto 9999 de tu LAN) y alta manual por IP.
- **Histórico de consumo + coste** — gráfica de **potencia (W)** por enchufe, **consumo del día (kWh)** leído del propio enchufe y **estimación de gasto en €** con un **€/kWh configurable**.
- **Reinicio 1-clic + horarios** — botón de power-cycle (apaga unos segundos y enciende, útil para reiniciar módem/ONT/AP) y **programaciones** (encender/apagar a una hora, vía el cron del router).
- **Watchdog por dispositivo** — vigila un host por ping; si deja de responder, **reinicia automáticamente** el enchufe asociado (idea del `nodemon` de uKasa).
- **Tapo (hub, sensores, enchufes y cámaras)** — descubre el hub **H200** y lista **sus sensores hijos** con lectura en vivo: **temperatura/humedad** (T315/T310), **movimiento** (T100), **contacto puerta/ventana** (T110), **fuga de agua** (T300)…, con **estado** y **batería** (avisa de batería baja). Para enchufes Tapo, **encender/apagar**. Para **cámaras Tapo** (C100/C200/C210/C500…): **privacidad (tapar lente)**, **LED**, **detección de movimiento** y **mover (PTZ)** en las motorizadas. Alta por IP y descubrimiento en el puerto 443.

- **Autodescubrimiento de cámaras** — «Buscar enchufes y cámaras» escanea la LAN (puertos 554 RTSP, 2020 ONVIF‑Tapo, 8000 Hikvision, 88 Foscam), adivina la **marca** por puertos y nombre DHCP (Foscam, Reolink, Hikvision, Dahua, Amcrest, Tapo) y lista las cámaras encontradas con un botón **«Usar»** que rellena el formulario; solo pones usuario y clave.
- **Registro y avisos** — sección con **avisos en vivo** (faltan credenciales Tapo, falta openssl/ffmpeg/USB, grabación caída…) y un **registro** de los últimos eventos (descubrimientos, encendidos/apagados, grabaciones, fallos de hub/enchufes/cámaras), con botón de limpiar. También en el syslog (`logger -t panelkasa`) y por SSH con `panel-kasa verlog`.
- **Grabación de cámaras a USB (estilo NVR)** — graba el **RTSP** de una cámara (Tapo u otra ONVIF/RTSP) al **disco USB del router** con **ffmpeg**, por **segmentos** (sin recodificar, `-c copy`, bajo consumo de CPU), con **retención automática** (borra lo más viejo de X días) y **watchdog** que reinicia la grabación si se cae. Estado en el panel (grabando/parada, nº de segmentos, tamaño, último fichero, espacio libre del USB) y botones **iniciar/parar/quitar**. Los vídeos quedan en `panelkasa-rec/<nombre>/` del USB, accesibles por Samba/USB.

> El **vídeo en vivo** de las cámaras va por **RTSP (554) / ONVIF (2020)** y requiere crear una **«cuenta de dispositivo»** en la app Tapo; eso se ve mejor en **Home Assistant**, un NVR/Frigate o un visor, no en este panel del router. El panel hace el **control local** (no necesita esa cuenta: usa el login `admin` + clave de cuenta). La **grabación a USB** sí usa esa cuenta de dispositivo (va dentro de la URL RTSP).

Incluye **versión visible** y botón **«Buscar actualización»** (compara con el repositorio y ofrece **Actualizar ahora**).

> El control se hace en tu red local; nada sale a Internet.

## Credenciales Tapo

Los dispositivos Tapo exigen autenticación local. El **usuario es `admin`** (no el email de la nube) y la **contraseña es la de tu cuenta Tapo**. Se guardan **solo en el router** (`/jffs/addons/panelkasa/kasa.conf`, permisos `600`), nunca salen de tu red. Ponlas con la opción **«Credenciales Tapo»** del menú del addon, o por consola:

```sh
/jffs/addons/panelkasa/panel-kasa.sh tapocred admin TU_CLAVE_TAPO
```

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
/jffs/addons/panelkasa/panel-kasa.sh set 0 off       # apaga el enchufe Kasa 0
/jffs/addons/panelkasa/panel-kasa.sh cycle 0 5       # reinicia el enchufe Kasa 0 (5 s)
/jffs/addons/panelkasa/panel-kasa.sh tapocred admin CLAVE   # credenciales Tapo
/jffs/addons/panelkasa/panel-kasa.sh tset 0 on       # enciende el enchufe Tapo 0
```

### Grabar una cámara a USB

En la app Tapo crea una **«cuenta de dispositivo»** (Ajustes → Avanzado → Cuenta de la cámara) y usa esa URL RTSP. Luego, por consola:

```sh
# nombre, URL RTSP, segundos por segmento (opc., 600), días de retención (opc., 7)
/jffs/addons/panelkasa/panel-kasa.sh grabcfg salon rtsp://usuario:clave@192.168.0.60:554/stream1 600 7
/jffs/addons/panelkasa/panel-kasa.sh grabon salon    # empieza a grabar (o botón del panel)
/jffs/addons/panelkasa/panel-kasa.sh graboff salon   # para
/jffs/addons/panelkasa/panel-kasa.sh grablist        # lista lo configurado
/jffs/addons/panelkasa/panel-kasa.sh grabffmpeg      # instala ffmpeg si falta
/jffs/addons/panelkasa/panel-kasa.sh verlog          # muestra el registro del addon
/jffs/addons/panelkasa/panel-kasa.sh loglimpiar      # limpia el registro
```

**Detección por sonido**: marca «Sonido → detectar» y elige su sensibilidad (Baja −25 dB / Media −32 dB / Alta −40 dB; cada control tiene un ⓘ con la explicación). En modo **Por movimiento**, un ruido por encima del umbral **también inicia el clip** (dispara por movimiento *o* por sonido). En modo **Continua**, cada segmento con un pico de sonido se **anota en el registro**. Requiere que la cámara tenga audio en el RTSP.

**Modo movimiento**: en el formulario elige Modo → «Por movimiento» (o CLI: `grabcfg <nombre> <url> <seg> <dias> mov <sensibilidad 0.04-0.15> <clip_s>`). En ese modo el addon sondea el RTSP cada pocos segundos y, al detectar cambio de escena, graba un clip de los segundos indicados (detección por ffmpeg; usa la cámara con `-c copy`, sin recodificar la grabación).

**Editar una cámara**: en la lista de grabación, el botón **«Editar»** carga la cámara en el formulario. Cambia lo que quieras y pulsa «Añadir cámara» (sobrescribe la de ese nombre). Si dejas **usuario y clave en blanco**, se conservan los actuales (el panel no guarda la contraseña, solo está en el router).

**Registro en PDF**: en «Registro y avisos», el botón **«Descargar PDF»** abre una vista imprimible con los avisos y eventos; en el diálogo de impresión elige *Guardar como PDF*.

Requiere **ffmpeg** (Entware) y un **USB** montado en el router. Los vídeos se guardan en `<USB>/panelkasa-rec/<nombre>/` como **`.mkv`** con fecha/hora; el watchdog (cron cada 2 min) mantiene viva la grabación y borra lo más antiguo pasados los días de retención.

> **¿Por qué MKV y no MP4?** Las cámaras IP mandan *timestamps* irregulares y la grabación puede cortarse en cualquier momento (parar, corte de luz). El MP4 necesita un índice al final y es estricto con los timestamps, así que un MP4 cortado **no abre en el reproductor de Windows**. El MKV es *streamable* (cada segmento se reproduce aunque se corte) y tolera esos timestamps sin recodificar. Windows 10/11 reproducen MKV de forma nativa, igual que VLC. El vídeo se copia tal cual (sin gasto de CPU) y solo el audio se pasa a AAC.

## Desinstalar

```sh
/jffs/addons/panelkasa/panel-kasa.sh desinstalar
```

## Cómo funciona

Un cron cada 2 minutos (`panel-kasa.sh cron`) consulta cada enchufe Kasa por el puerto 9999 y cada dispositivo Tapo por HTTPS (handshake SslAesTransport → sesión AES-128-CBC → protocolo de cámara, todo con `openssl`/`curl`), y genera `kasa.json` en `/www/user/panelkasa/`; la pestaña lo lee y lo pinta. Los botones lanzan acciones vía `service-event`. Los horarios son entradas de `cru` que llaman a `panel-kasa.sh set …`, y el watchdog es un `cru` cada 2 min que hace ping y reinicia el enchufe si el host cae. Se monta con `am_get_webui_page` (mismo mecanismo que el resto del hub).

---

Parte de [**DIAZGZA/asus_scripts-rmel**](https://github.com/DIAZGZA/asus_scripts-rmel). Hecho para uso propio; pruébalo con una copia de seguridad del router.
