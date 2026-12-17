#!/bin/sh
# Instala o actualiza fibra-gpon en un router con Asuswrt-Merlin
URL=https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/fibra-gpon
D=/jffs/addons/fibragpon; N=/tmp/fibragpon.nuevo
[ -x /bin/nvram ] || [ -x /usr/sbin/nvram ] || which nvram >/dev/null 2>&1 || { echo "Ejecuta esto en el router, no en el ordenador."; exit 1; }
rm -rf "$N"; mkdir -p "$N"
for f in fibra-gpon.sh comun.js fibra.asp; do
	curl -fsSL --retry 2 "$URL/$f" -o "$N/$f" && [ -s "$N/$f" ] || { echo "No se ha podido descargar $f. No se ha cambiado nada."; rm -rf "$N"; exit 1; }
done
sh -n "$N/fibra-gpon.sh" || { echo "La descarga está dañada. No se ha cambiado nada."; rm -rf "$N"; exit 1; }
mkdir -p "$D"; cp "$N"/* "$D/"; rm -rf "$N"
chmod 700 "$D/fibra-gpon.sh"
exec "$D/fibra-gpon.sh" instalar
