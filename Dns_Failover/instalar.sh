#!/bin/sh
# Instalador de DNS FaiLover  -  DIAZGZA / asus_scripts-rmel
#   curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Dns_Failover/instalar.sh | sh
API="https://api.github.com/repos/DIAZGZA/asus_scripts-rmel/contents/Dns_Failover"
RAW="https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Dns_Failover"
D="/jffs/addons/dnsfailover"
mkdir -p "$D"
get(){ curl -fsL -m 60 -H "Accept: application/vnd.github.raw" "$API/$1?ref=main&t=$(date +%s)" -o "$2" 2>/dev/null || curl -fsL -m 60 "$RAW/$1" -o "$2"; }
for f in dnsfailover.sh comun.js dnsfailover.asp; do
  echo "Descargando $f…"
  get "$f" "$D/$f.new" || { echo "ERROR al descargar $f"; exit 1; }
done
sh -n "$D/dnsfailover.sh.new" || { echo "ERROR de sintaxis en dnsfailover.sh; abortado"; exit 1; }
for f in dnsfailover.sh comun.js dnsfailover.asp; do mv "$D/$f.new" "$D/$f"; done
get "assets/logo.png" "$D/logo.png" || echo "(aviso: no se pudo bajar el logo)"
chmod +x "$D/dnsfailover.sh"
exec sh "$D/dnsfailover.sh" instalar
