#!/bin/sh
# Instalador de AiMesh Rmel  -  DIAZGZA / asus_scripts-rmel
# Uso (por SSH en el router principal/CAP):
#   curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Aimesh_Rmel/instalar.sh | sh
R="https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Aimesh_Rmel"
D="/jffs/addons/aimeshrmel"
mkdir -p "$D"
for f in aimesh.sh nodeagent.sh comun.js aimesh.asp; do
  echo "Descargando $f…"
  curl -fsL -m 40 "$R/$f" -o "$D/$f.new" || { echo "ERROR al descargar $f"; exit 1; }
done
for f in aimesh.sh nodeagent.sh; do sh -n "$D/$f.new" || { echo "ERROR de sintaxis en $f; abortado"; exit 1; }; done
for f in aimesh.sh nodeagent.sh comun.js aimesh.asp; do mv "$D/$f.new" "$D/$f"; done
curl -fsL -m 40 "$R/assets/logo.png" -o "$D/logo.png" 2>/dev/null || echo "(aviso: no se pudo bajar el logo para el PDF)"
chmod +x "$D/aimesh.sh" "$D/nodeagent.sh"
exec sh "$D/aimesh.sh" instalar
