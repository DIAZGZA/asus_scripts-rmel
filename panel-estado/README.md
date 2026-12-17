# Panel Estado

Lee el router cada minuto y guarda 24 horas de historial en memoria.

- **Anomalías:** CPU, memoria, temperatura, pérdida de paquetes, latencia, DNS, errores del puerto WAN, cortes PPPoE y fallos del registro.
- **Mejoras recomendadas:** solo informa; no cambia ningún ajuste.
- **Equipos nuevos:** anota en el historial cada MAC que no conocía.
- **Informe:** reúne ajustes y registro sin contraseñas, y oculta IP públicas, MAC y nombres de WiFi. Léelo antes de compartirlo.

Comandos: `panel-estado estado`, `informe`, `actualizar`, `desinstalar`. Sin Entware, usa la ruta completa: `/jffs/addons/panelestado/panel-estado.sh`.
