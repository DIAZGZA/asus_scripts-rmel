# Changelog

Todas las versiones notables de **NetMon** se documentan aquí.

## [v1.0.0] - 2026-12-22
### Primera versión
- **Monitor de red** con panel web integrado en la interfaz del router (pestaña propia, compatible con el firmware SDN del RT-BE88U).
- **Mapa de puertos físicos** con LEDs de color por estado y velocidad: gris = apagado, verde = 10/100 Mbps, azul = 1 Gbps, cian = 2.5 Gbps, naranja = 5 Gbps, oro = 10 Gbps. Distingue rol WAN/LAN y puertos SFP+/fibra. Clasificación de puertos cacheada (ethtool solo al arrancar).
- **Grupos de interfaces** (WAN/Internet, LAN, WiFi, VPN, AiMesh, otras, sistema) con estado, IP v4/v6, MAC, MTU, SSID, interfaz sobre la que va (VLAN↔eth), puente, enlace y velocidad.
- **tx/rx en vivo**: ritmo de bajada/subida por interfaz (muestreo cada 2 s mediante demonio ligero) y totales acumulados, con errores y descartes.
- **Botón "Buscar actualizaciones"**: comprueba la versión del repositorio (lado servidor, sin CORS) e informa si hay actualización, con botón de actualizar.
- Panel 100 % en español, con logo propio ("for Entware Add-ons" y firma DIAZGZA).
- Persistente al reinicio (`services-start`) y al reinicio de servicios (`service-event`).
- Licencia MIT.
