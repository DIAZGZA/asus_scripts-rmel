#!/bin/sh
# Instala o actualiza panel-kasa en un router con Asuswrt-Merlin
URL=https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/panel-kasa
D=/jffs/addons/panelkasa; N=/tmp/panelkasa.nuevo
[ -x /bin/nvram ] || [ -x /usr/sbin/nvram ] || which nvram >/dev/null 2>&1 || { echo "Ejecuta esto en el router, no en el ordenador."; exit 1; }
rm -rf "$N"; mkdir -p "$N"
for f in panel-kasa.sh comun.js kasa.asp; do
	curl -fsSL --retry 2 "$URL/$f" -o "$N/$f" && [ -s "$N/$f" ] || { echo "No se ha podido descargar $f. No se ha cambiado nada."; rm -rf "$N"; exit 1; }
done
sh -n "$N/panel-kasa.sh" || { echo "La descarga está dañada. No se ha cambiado nada."; rm -rf "$N"; exit 1; }
mkdir -p "$D"; cp "$N"/* "$D/"; rm -rf "$N"
chmod 700 "$D/panel-kasa.sh"
exec "$D/panel-kasa.sh" instalar
