# Fibra GPON

Lee el módulo Huawei MA5671A por SSH cada 5 minutos: estado de registro (O1 a O7), señal recibida y emitida, temperatura, errores y enlace con el router.

Desde la pestaña también puedes reiniciar el módulo y abrir su web, solo desde la red local. No cambia el número de serie ni el IDONT.

La contraseña del módulo se guarda en el router, en `/jffs/addons/fibragpon/gpon.clave`, legible solo por el administrador.

## Si no lee el módulo

- **No contesta en 192.168.1.10:** algunos routers no llegan al módulo mientras el SFP+ es la WAN. Comprueba que ningún equipo de tu red usa esa IP y pulsa «Buscar módulo».
- **Cifrado SSH antiguo:** instala Entware desde amtm y después ejecuta `opkg install openssh-client`.
- **Sin acceso por SSH:** si el puerto lo permite, el panel muestra al menos la señal y la temperatura que lee el propio router.

Comandos: `fibra-gpon fibra`, `configurar`, `actualizar`, `desinstalar`. Sin Entware, usa la ruta completa: `/jffs/addons/fibragpon/fibra-gpon.sh`.
