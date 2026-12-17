#!/bin/sh
# Instala o actualiza panel-estado en un router con Asuswrt-Merlin
URL=https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/panel-estado
D=/jffs/addons/panelestado; N=/tmp/panelestado.nuevo
command -v nvram >/dev/null || { echo "Ejecuta esto en el router, no en el ordenador."; exit 1; }
rm -rf "$N"; mkdir -p "$N"
for f in panel-estado.sh comun.js estado.asp; do
	curl -fsSL --retry 2 "$URL/$f" -o "$N/$f" && [ -s "$N/$f" ] || { echo "No se ha podido descargar $f. No se ha cambiado nada."; rm -rf "$N"; exit 1; }
done
sh -n "$N/panel-estado.sh" || { echo "La descarga está dañada. No se ha cambiado nada."; rm -rf "$N"; exit 1; }
mkdir -p "$D"; cp "$N"/* "$D/"; rm -rf "$N"
chmod 700 "$D/panel-estado.sh"
exec "$D/panel-estado.sh" instalar
