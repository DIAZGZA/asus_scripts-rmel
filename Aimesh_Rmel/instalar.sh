#!/bin/sh
# Instalador de AiMesh Rmel  -  DIAZGZA / asus_scripts-rmel
# Uso (por SSH en el router principal/CAP):
#   curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Aimesh_Rmel/instalar.sh | sh
API="https://api.github.com/repos/DIAZGZA/asus_scripts-rmel/contents/Aimesh_Rmel"
RAW="https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Aimesh_Rmel"
D="/jffs/addons/aimeshrmel"
mkdir -p "$D"
# descarga por la API de GitHub (sin caché de CDN); si falla, respaldo por raw
get(){ curl -fsL -m 60 -H "Accept: application/vnd.github.raw" "$API/$1?ref=main&t=$(date +%s)" -o "$2" 2>/dev/null || curl -fsL -m 60 "$RAW/$1" -o "$2"; }
for f in aimesh.sh nodeagent.sh comun.js aimesh.asp; do
  echo "Descargando $f…"
  get "$f" "$D/$f.new" || { echo "ERROR al descargar $f"; exit 1; }
done
for f in aimesh.sh nodeagent.sh; do sh -n "$D/$f.new" || { echo "ERROR de sintaxis en $f; abortado"; exit 1; }; done
for f in aimesh.sh nodeagent.sh comun.js aimesh.asp; do mv "$D/$f.new" "$D/$f"; done
get "assets/logo.png" "$D/logo.png" || echo "(aviso: no se pudo bajar el logo para el PDF)"
chmod +x "$D/aimesh.sh" "$D/nodeagent.sh"
exec sh "$D/aimesh.sh" instalar
