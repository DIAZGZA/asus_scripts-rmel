#!/bin/sh
# ==========================================================================
#  AiMesh Rmel  -  gestion avanzada de nodos AiMesh para Asuswrt-Merlin
#  Parte del hub DIAZGZA / asus_scripts-rmel
#  Pestania web propia en la interfaz del router. Solo el router como CAP.
# ==========================================================================
export PATH=/sbin:/bin:/usr/sbin:/usr/bin:/opt/sbin:/opt/bin:$PATH

VERSION="0.1.6"
NOMBRE="AiMesh Rmel"
REPO="https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Aimesh_Rmel"
ID="aimeshrmel"
DIR="/jffs/addons/$ID"
TMP="/tmp/$ID"
WEBDIR="/www/user/$ID"
YO="$DIR/aimesh.sh"
PAGINA="aimesh.asp"
PESTANA="Aimesh Rmel"
MENU="/www/require/modules/menuTree.js"
AMTM="/jffs/addons/amtm/personalscript.conf"
CONF="$DIR/aimesh.conf"
LOGF="$DIR/aimesh.log"
SSHP="222"

mkdir -p "$DIR" "$TMP" 2>/dev/null

# ---------------- utilidades JSON / texto ----------------
esc() { printf '%s' "$1" | tr '\n\t\r' '   ' | tr -d '\000-\037' | sed 's/\\/\\\\/g; s/"/\\"/g; s/</\\u003c/g'; }
N()   { case "$1" in ''|*[!0-9-]*) printf '%s' "${2:-0}";; *) printf '%s' "$1";; esac; }
log() { [ -d "$DIR" ] || return 0; printf '%s|%s\n' "$(date +%s)" "$1" >> "$LOGF"; tail -n 120 "$LOGF" > "$LOGF.t" 2>/dev/null && mv "$LOGF.t" "$LOGF"; }
tconf(){ v=$(grep -m1 "^$1=" "$CONF" 2>/dev/null | sed "s/^$1=//"); [ -n "$v" ] && printf '%s' "$v" || printf '%s' "$2"; }
setconf(){ mkdir -p "$DIR"; touch "$CONF"; grep -v "^$1=" "$CONF" > "$CONF.t" 2>/dev/null; mv "$CONF.t" "$CONF"; printf '%s=%s\n' "$1" "$2" >> "$CONF"; chmod 600 "$CONF"; }

bloquear(){ n=0; while ! mkdir "$TMP/lock" 2>/dev/null; do n=$((n+1)); [ $n -ge 30 ] && return 1; sleep 1; done; return 0; }
liberar(){ rmdir "$TMP/lock" 2>/dev/null; }

# escribe un JSON de forma atomica en el WEBDIR; lee el contenido de la entrada estandar
publicar(){ mkdir -p "$WEBDIR"; cat > "$WEBDIR/.$1.t"; mv "$WEBDIR/.$1.t" "$WEBDIR/$1"; chmod 644 "$WEBDIR/$1"; }

# ---------------- credenciales (compartidas con el login de los nodos) ----------------
OSSL=$(command -v openssl 2>/dev/null); [ -z "$OSSL" ] && OSSL=/usr/sbin/openssl
b64d(){ printf '%s' "$1" | "$OSSL" enc -base64 -d -A 2>/dev/null; }
b64e(){ printf '%s' "$1" | "$OSSL" enc -base64 -A 2>/dev/null; }
creds_b64(){ tconf creds_b64 ""; }                       # base64("usuario:clave") == login_authorization
creds_user(){ b64d "$(creds_b64)" | cut -d: -f1; }
creds_pass(){ b64d "$(creds_b64)" | cut -d: -f2-; }
creds_ok(){ [ -n "$(creds_b64)" ] && [ -n "$(creds_user)" ]; }
# siembra las credenciales desde MerlinAU si existe (mismo usuario/clave de administrador)
sembrar_creds(){
  [ -n "$(creds_b64)" ] && return 0
  cb=$(grep -m1 '^credentials_base64 ' /jffs/addons/MerlinAU.d/custom_settings.txt 2>/dev/null | awk '{print $2}')
  [ -n "$cb" ] && { setconf creds_b64 "$cb"; log "credenciales tomadas de MerlinAU"; return 0; }
  return 1
}
# permite fijarlas a mano:  aimesh.sh creds <usuario> <clave>
fijar_creds(){ [ -n "$1" ] && [ -n "$2" ] && { setconf creds_b64 "$(b64e "$1:$2")"; log "credenciales fijadas a mano"; echo OK; } || echo "uso: $YO creds <usuario> <clave>"; }

# ---------------- transporte a los nodos ----------------
# lista las IP de los nodos (role=2 en asus_device_list, metodo de MerlinAU)
nodos_ips(){
  rip=$(nvram get lan_ipaddr)
  nvram get asus_device_list 2>/dev/null | tr '<' '\n' | \
    awk -F'>' -v ex="$rip" 'NF>=4 && $3!=ex && $NF==2 {print $3}'
}
# ejecuta un comando remoto en el nodo $1 por dbclient; stdin/stdout se reenvian
nodo_cmd(){ ip="$1"; shift; DROPBEAR_PASSWORD="$(creds_pass)" dbclient -y -y -p "$SSHP" "$(creds_user)@$ip" "$@" 2>/dev/null; }
# lanza el agente en el nodo y devuelve su JSON
nodo_agente(){ DROPBEAR_PASSWORD="$(creds_pass)" dbclient -y -y -p "$SSHP" "$(creds_user)@$1" "sh -s" < "$DIR/nodeagent.sh" 2>/dev/null; }
# recuerda los nodos que han estado en la malla (para reconocer los que se salen pero siguen accesibles)
vistos_add(){ # $1=mac(minusculas)  $2=ip  $3=modelo
  [ -n "$1" ] || return 0
  touch "$DIR/vistos.conf"
  grep -vi "^$1|" "$DIR/vistos.conf" > "$DIR/vistos.t" 2>/dev/null; mv "$DIR/vistos.t" "$DIR/vistos.conf" 2>/dev/null
  printf '%s|%s|%s\n' "$1" "$2" "$3" >> "$DIR/vistos.conf"
  tail -n 16 "$DIR/vistos.conf" > "$DIR/vistos.t" 2>/dev/null && mv "$DIR/vistos.t" "$DIR/vistos.conf"
}

# ---------------- acciones sobre un nodo ----------------
accion_res(){ ts=$(date +%s); log "$1 $2 -> $3"; publicar accion.json <<FIN
{"ts":$ts,"accion":"$(esc "$1")","ip":"$(esc "$2")","estado":"$(esc "$3")","msg":"$(esc "$4")"}
FIN
}

# reinicio simple
nodo_reboot(){ nodo_cmd "$1" "reboot" >/dev/null 2>&1; accion_res reboot "$1" ok "Reinicio enviado. El nodo volverá en ~1 min y hará re-onboarding."; }
# re-onboard: fuerza al nodo a reconectar el backhaul y re-sincronizar con el CAP
nodo_reonboard(){ nodo_cmd "$1" "service restart_wlcconnect >/dev/null 2>&1; restart_wireless >/dev/null 2>&1; true" >/dev/null 2>&1; accion_res reonboard "$1" ok "Re-onboarding disparado (reconexión de backhaul)."; }

# flasheo directo del firmware por upgrade.cgi (metodo validado, solo afecta al nodo)
nodo_flash(){
  ip="$1"; fw="$2"
  creds_ok || { accion_res flash "$ip" err "No hay credenciales configuradas."; return 1; }
  [ -f "$fw" ] || { accion_res flash "$ip" err "No existe el fichero: $fw"; return 1; }
  # verifica que el modelo del nodo coincide con el del nombre del fichero (seguridad)
  mdl=$(nodo_cmd "$ip" "nvram get productid" 2>/dev/null)
  bn=$(basename "$fw"); mdlc=$(echo "$mdl" | tr -d '_-' | tr 'a-z' 'A-Z'); bnc=$(echo "$bn" | tr -d '_-' | tr 'a-z' 'A-Z')
  if [ -n "$mdl" ] && ! echo "$bnc" | grep -q "$mdlc"; then
    accion_res flash "$ip" err "El fichero ($bn) no parece de este modelo ($mdl). Cancelado por seguridad."; return 1
  fi
  auth=$(creds_b64); ck="$TMP/ck_$ip"
  lo=$(curl -kiLSs -m 25 "https://$ip:8443/login.cgi" --cookie-jar "$ck" \
      --data-raw "group_id=&action_mode=&action_script=&action_wait=5&current_page=Main_Login.asp&next_page=index.asp" \
      --data-urlencode "login_authorization=$auth" 2>/dev/null)
  if ! printf '%s' "$lo" | grep -q asus_s_token; then
    accion_res flash "$ip" err "Login al nodo rechazado (¿credenciales?)."; rm -f "$ck"; return 1
  fi
  accion_res flash "$ip" curso "Subiendo imagen a $ip ($bn)… no apagues nada."
  up=$(curl -sS -k -m 420 -o /dev/null -w "%{http_code}" "https://$ip:8443/upgrade.cgi" \
      --referer "https://$ip:8443/Advanced_FirmwareUpgrade_Content.asp" \
      -F current_page=Advanced_FirmwareUpgrade_Content.asp -F next_page= -F action_mode= \
      -F action_script= -F action_wait= -F preferred_lang=EN -F firmver=3.0.0.6 \
      -F "file=@$fw" --cookie "$ck" 2>/dev/null)
  rm -f "$ck"
  if [ "$up" = 200 ]; then
    accion_res flash "$ip" ok "Imagen enviada (HTTP 200). El nodo valida, graba y reinicia (~1-2 min) con re-onboarding."
  else
    accion_res flash "$ip" err "La subida devolvió HTTP $up."
  fi
}

# backup de /jffs (con permisos) + nvram del nodo, hacia SMB y/o FTP
push_smb(){
  unc=$(tconf smb_unc ""); [ -n "$unc" ] || return 1
  mp="$TMP/smb"; mkdir -p "$mp"
  mount -t cifs "$unc" "$mp" -o "username=$(tconf smb_user guest),password=$(tconf smb_pass ),vers=2.0,uid=0,gid=0" 2>/dev/null \
    || mount -t cifs "$unc" "$mp" -o "username=$(tconf smb_user guest),password=$(tconf smb_pass ),vers=1.0" 2>/dev/null || return 1
  sub=$(tconf smb_path "aimesh-backup"); mkdir -p "$mp/$sub" 2>/dev/null
  cp "$1" "$mp/$sub/" 2>/dev/null; r=$?
  umount "$mp" 2>/dev/null; return $r
}
push_ftp(){
  host=$(tconf ftp_host ""); [ -n "$host" ] || return 1
  curl -sS -m 120 --ftp-create-dirs -T "$1" "ftp://$host$(tconf ftp_path /)/" \
    --user "$(tconf ftp_user anonymous):$(tconf ftp_pass )" >/dev/null 2>&1
}
nodo_backup(){
  ip="$1"; creds_ok || { accion_res backup "$ip" err "No hay credenciales configuradas."; return 1; }
  [ -n "$(tconf smb_unc '')$(tconf ftp_host '')" ] || { accion_res backup "$ip" err "Configura antes un destino SMB o FTP."; return 1; }
  accion_res backup "$ip" curso "Generando copia del nodo $ip…"
  tsf=$(date +%Y%m%d_%H%M%S); base="aimesh_${ip}_${tsf}"; dst="$TMP/backup"; mkdir -p "$dst"
  nodo_cmd "$ip" "cd / && tar -czpf /tmp/$base.tgz jffs 2>/dev/null; nvram show > /tmp/$base.nvram 2>/dev/null; true" >/dev/null 2>&1
  # transporte binario seguro por base64 (openssl del propio nodo, con base64 como respaldo)
  nodo_cmd "$ip" "openssl enc -base64 -A < /tmp/$base.tgz 2>/dev/null || base64 /tmp/$base.tgz 2>/dev/null" | tr -d '\n\r' | b64d > "$dst/$base.tgz" 2>/dev/null
  nodo_cmd "$ip" "cat /tmp/$base.nvram" > "$dst/$base.nvram.txt" 2>/dev/null
  nodo_cmd "$ip" "rm -f /tmp/$base.tgz /tmp/$base.nvram" >/dev/null 2>&1
  sz=$(wc -c < "$dst/$base.tgz" 2>/dev/null); sz=$(N "$sz")
  [ "$sz" -gt 1000 ] 2>/dev/null || { accion_res backup "$ip" err "No se pudo traer la copia del nodo."; return 1; }
  ok=""; err=""
  [ -n "$(tconf smb_unc '')" ] && { push_smb "$dst/$base.tgz" && push_smb "$dst/$base.nvram.txt" && ok="$ok SMB" || err="$err SMB"; }
  [ -n "$(tconf ftp_host '')" ] && { push_ftp "$dst/$base.tgz" && push_ftp "$dst/$base.nvram.txt" && ok="$ok FTP" || err="$err FTP"; }
  if [ -n "$ok" ] && [ -z "$err" ]; then accion_res backup "$ip" ok "Copia ($base, $((sz/1024)) KiB) enviada a:$ok"
  elif [ -n "$ok" ]; then accion_res backup "$ip" aviso "Copia enviada a:$ok — falló:$err"
  else accion_res backup "$ip" err "No se pudo enviar la copia (revisa SMB/FTP).$err"; fi
  rm -f "$dst/$base.tgz" "$dst/$base.nvram.txt" 2>/dev/null
}

# guarda la configuracion del destino de copias desde el panel (pares  clave:base64(valor)  separados por &)
guardar_destino(){
  oi=$IFS; IFS='&'
  for par in $1; do
    [ -n "$par" ] || continue
    k=${par%%:*}; v=$(b64d "${par#*:}")
    case "$k" in smb_unc|smb_user|smb_pass|smb_path|ftp_host|ftp_user|ftp_pass|ftp_path|fwdir) setconf "$k" "$v";; esac
  done
  IFS=$oi
  accion_res destino "panel" ok "Destino de copias guardado."
}

# ---------------- recoleccion de datos (cron / boton) ----------------
datos(){
  bloquear || return
  ts=$(date +%s)
  rip=$(nvram get lan_ipaddr); rmodel=$(nvram get productid)
  rfw="$(nvram get firmver).$(nvram get buildno)_$(nvram get extendno)"
  rup=$(N "$(cut -d. -f1 /proc/uptime 2>/dev/null)")
  ssid24=$(nvram get wl0_ssid); ssid5=$(nvram get wl1_ssid); ssid6=$(nvram get wl2_ssid)
  capmacs="$(nvram get wl0_hwaddr) $(nvram get wl1_hwaddr) $(nvram get wl2_hwaddr)"
  capmacs=$(printf '%s' "$capmacs" | tr 'A-Z' 'a-z')
  sembrar_creds
  # MAC conocidas del propio mesh (router + nodos) para separar backhaul de clientes
  meshmacs=" $(nvram get lan_hwaddr | tr 'A-Z' 'a-z') "
  nodes=""; non=0; noff=0; nfuera=0; actuales=" "
  for ip in $(nodos_ips); do
    actuales="$actuales$ip "
    aj=""; online=0
    if creds_ok; then aj=$(nodo_agente "$ip"); fi
    if printf '%s' "$aj" | grep -q '"model"'; then online=1; non=$((non+1)); else online=0; noff=$((noff+1)); fi
    if [ "$online" = 1 ]; then
      vmac=$(printf '%s' "$aj" | grep -o '"mac":"[^"]*"' | head -1 | cut -d'"' -f4 | tr 'A-Z' 'a-z')
      vmdl=$(printf '%s' "$aj" | grep -o '"model":"[^"]*"' | head -1 | cut -d'"' -f4)
      vistos_add "$vmac" "$ip" "$vmdl"
      nodes="$nodes${nodes:+,}{\"ip\":\"$(esc "$ip")\",\"online\":1,\"fuera\":0,\"d\":$aj}"
    else
      nodes="$nodes${nodes:+,}{\"ip\":\"$(esc "$ip")\",\"online\":0,\"fuera\":0,\"d\":null}"
    fi
  done
  # nodos que estuvieron en la malla, ya no salen en asus_device_list, pero siguen accesibles -> "fuera de la malla"
  if creds_ok && [ -f "$DIR/vistos.conf" ]; then
    while IFS='|' read -r vmac vip vmdl; do
      [ -n "$vip" ] || continue
      case "$actuales" in *" $vip "*) continue;; esac       # ya esta en la malla este ciclo
      ping -c1 -W1 "$vip" >/dev/null 2>&1 || continue        # ya no responde -> no se muestra
      aj=$(nodo_agente "$vip")
      printf '%s' "$aj" | grep -q '"model"' || continue      # el agente no contesta
      nfuera=$((nfuera+1))
      nodes="$nodes${nodes:+,}{\"ip\":\"$(esc "$vip")\",\"online\":1,\"fuera\":1,\"d\":$aj}"
    done < "$DIR/vistos.conf"
  fi
  # firmwares .pkgtb disponibles en el USB (para la pestania de actualizar)
  fwdir=$(tconf fwdir ""); [ -z "$fwdir" ] && fwdir=$(ls -d /tmp/mnt/*/ 2>/dev/null | head -1)
  fwlist=""
  if [ -n "$fwdir" ] && [ -d "$fwdir" ]; then
    fwlist=$(find "$fwdir" -name '*.pkgtb' 2>/dev/null | head -40 | while read -r f; do
      printf ',{"path":"%s","name":"%s","size":%s}' "$(esc "$f")" "$(esc "$(basename "$f")")" "$(N "$(wc -c < "$f" 2>/dev/null)")"
    done | sed 's/^,//')
  fi
  dst_smb=0; [ -n "$(tconf smb_unc '')" ] && dst_smb=1
  dst_ftp=0; [ -n "$(tconf ftp_host '')" ] && dst_ftp=1
  publicar aimesh.json <<FIN
{"v":"$VERSION","ts":$ts,
"router":{"ip":"$(esc "$rip")","model":"$(esc "$rmodel")","fw":"$(esc "$rfw")","up":$rup},
"ssid":{"g24":"$(esc "$ssid24")","g5":"$(esc "$ssid5")","g6":"$(esc "$ssid6")"},
"capmacs":"$(esc "$capmacs")",
"resumen":{"on":$non,"off":$noff,"fuera":$nfuera},
"creds":$(creds_ok && echo 1 || echo 0),
"destino":{"smb":$dst_smb,"ftp":$dst_ftp,"fwdir":"$(esc "$fwdir")"},
"destinocfg":{"smb_unc":"$(esc "$(tconf smb_unc '')")","smb_user":"$(esc "$(tconf smb_user '')")","smb_path":"$(esc "$(tconf smb_path '')")","smb_pass":$([ -n "$(tconf smb_pass '')" ] && echo 1 || echo 0),"ftp_host":"$(esc "$(tconf ftp_host '')")","ftp_user":"$(esc "$(tconf ftp_user '')")","ftp_path":"$(esc "$(tconf ftp_path '')")","ftp_pass":$([ -n "$(tconf ftp_pass '')" ] && echo 1 || echo 0)},
"fw":[$fwlist],
"nodes":[$nodes]}
FIN
  liberar
}

# ---------------- actualizaciones del propio addon ----------------
buscar(){ # consulta la version del repo. Usa la API de GitHub (evita la cache del CDN de raw) y cae a raw.
  ts=$(date +%s)
  rem=$(curl -fsSL -m 15 -H "Accept: application/vnd.github.raw" "https://api.github.com/repos/DIAZGZA/asus_scripts-rmel/contents/Aimesh_Rmel/version?ref=main&t=$ts" 2>/dev/null | tr -d ' \r\n')
  [ -n "$rem" ] || rem=$(curl -fsSL -m 15 "$REPO/aimesh.sh?t=$ts" 2>/dev/null | grep -m1 '^VERSION=' | sed 's/^VERSION=//; s/"//g')
  hay=0; [ -n "$rem" ] && [ "$rem" != "$VERSION" ] && hay=1
  publicar buscar.json <<FIN
{"ts":$ts,"local":"$VERSION","remoto":"$(esc "$rem")","hay":$hay}
FIN
}
actualizar(){ # re-ejecuta el instalador: baja todos los ficheros frescos y reinstala
  log "actualizando: re-ejecuta el instalador"
  if curl -fsSL --retry 2 -m 40 "$REPO/instalar.sh?_=$(date +%s)" -o "$TMP/inst.sh" 2>/dev/null && [ -s "$TMP/inst.sh" ]; then
    chmod +x "$TMP/inst.sh"; exec sh "$TMP/inst.sh"
  fi
  echo "No se ha podido descargar el instalador."
}

# ---------------- integracion web Merlin (patron del hub) ----------------
borrar_paginas(){ for f in /www/user/user*.asp; do [ -f "$f" ] && grep -q "$ID-pagina" "$f" && rm -f "$f" "${f%.asp}.title"; done; }
quitar_menu(){ [ -f /tmp/menuTree.js ] || return 0; umount "$MENU" 2>/dev/null; sed -i "/tabName: \"$PESTANA\"/d" /tmp/menuTree.js; sed -i '\#url: "AiMesh.asp", tabName: "AiMesh"#d' /tmp/menuTree.js; mount -o bind /tmp/menuTree.js "$MENU"; }
montar(){
  n=0; while ! mkdir /tmp/panelmenu.lock 2>/dev/null; do n=$((n+1)); [ $n -ge 10 ] && break; sleep 1; done
  mkdir -p "$WEBDIR"; chmod 755 "$WEBDIR"; borrar_paginas
  cp "$DIR/comun.js" "$WEBDIR/comun.js" 2>/dev/null; chmod 644 "$WEBDIR/comun.js"
  cp "$DIR/logo.png" "$WEBDIR/logo.png" 2>/dev/null; chmod 644 "$WEBDIR/logo.png" 2>/dev/null
  . /usr/sbin/helper.sh
  am_get_webui_page "$DIR/$PAGINA"
  if [ "$am_webui_page" = none ]; then rmdir /tmp/panelmenu.lock; echo "No quedan huecos para páginas de addons."; return 1; fi
  cp "$DIR/$PAGINA" "/www/user/$am_webui_page"; chmod 644 "/www/user/$am_webui_page"
  echo "$PESTANA" > "/www/user/${am_webui_page%.asp}.title"
  [ -f /tmp/menuTree.js ] || cp "$MENU" /tmp/menuTree.js
  umount "$MENU" 2>/dev/null
  # limpia entradas previas nuestras y la pestaña explícita del panel original (se recrean limpias)
  sed -i "/tabName: \"$PESTANA\"/d" /tmp/menuTree.js
  sed -i '\#url: "AiMesh.asp", tabName: "AiMesh"#d' /tmp/menuTree.js
  linea="{url: \"$am_webui_page\", tabName: \"$PESTANA\"},"
  # dentro de la sección AiMesh de serie (menú lateral, debajo de «Mapa de la red»):
  # 1º el panel AiMesh ORIGINAL como pestaña (AiMesh.asp, queda por defecto), 2º la nuestra como sub-pestaña
  awk -v s='{url: "AiMesh.asp", tabName: "AiMesh"},' -v l="$linea" '
    /index: "menu_AiMesh"/{a=1}
    a && !h && /tab: \[/{print; print s; print l; h=1; next}
    {print}' /tmp/menuTree.js > "$TMP/menu"
  # respaldo: si este firmware no tuviera sección AiMesh, colgarla del menú de red
  grep -qF "$linea" "$TMP/menu" || awk -v l="$linea" '/index: "menu_GuestNetwork"/{a=1} a && !h && /url: "NULL"/{print l; h=1} {print}' /tmp/menuTree.js > "$TMP/menu"
  if grep -qF "$linea" "$TMP/menu"; then cat "$TMP/menu" > /tmp/menuTree.js; else echo "No he encontrado la sección AiMesh en el menú."; fi
  rm -f "$TMP/menu"; chmod 644 /tmp/menuTree.js
  mount -o bind /tmp/menuTree.js "$MENU"
  rmdir /tmp/panelmenu.lock
}
ganchos(){
  for s in services-start service-event; do
    f="/jffs/scripts/$s"; [ -f "$f" ] || { echo "#!/bin/sh" > "$f"; chmod +x "$f"; }
    grep -q "$ID #rmel" "$f" || {
      if [ "$s" = services-start ]; then echo "$YO arranque & #rmel $ID" >> "$f"
      else echo "echo \"\$2\" | grep -q \"^${ID}_\" && $YO evento \"\$2\" & #rmel $ID" >> "$f"; fi
    }
  done
}
en_amtm(){ [ -d /jffs/addons/amtm ] || return 0; touch "$AMTM"; grep -q "$YO" "$AMTM" || echo "$NOMBRE|$YO" >> "$AMTM"; }
arranque(){ montar; cru l | grep -q "#$ID#" || cru a "$ID" "*/3 * * * * $YO cron"; }
cron(){ montar 2>/dev/null; datos; }

instalar(){
  . /usr/sbin/helper.sh 2>/dev/null
  nvram get jffs2_scripts | grep -q 1 || { nvram set jffs2_scripts=1; nvram commit; }
  chmod +x "$DIR/aimesh.sh" "$DIR/nodeagent.sh" 2>/dev/null
  sembrar_creds
  ganchos; en_amtm; arranque; datos
  echo "$NOMBRE $VERSION instalado. Abre la pestaña «$PESTANA» en la interfaz del router."
  creds_ok || echo "AVISO: sin credenciales. Ejecuta: $YO creds <usuario> <clave_admin>"
}
desinstalar(){
  cru d "$ID" 2>/dev/null
  quitar_menu; borrar_paginas
  for s in services-start service-event; do f="/jffs/scripts/$s"; [ -f "$f" ] && sed -i "/#rmel $ID/d" "$f"; done
  [ -f "$AMTM" ] && sed -i "\#$YO#d" "$AMTM"
  rm -rf "$WEBDIR" "$TMP"
  echo "$NOMBRE desinstalado. La carpeta $DIR se conserva (borra a mano si quieres)."
}

# ---------------- despachador de eventos web (parametros en el nombre) ----------------
evento_web(){
  ev=${1#${ID}_}
  case "$ev" in
    datos)        datos;;
    buscar)       buscar;;
    actualizar)   actualizar;;
    reboot_*)     nodo_reboot   "$(echo "${ev#reboot_}"   | tr '_' '.')"; datos;;
    reonboard_*)  nodo_reonboard "$(echo "${ev#reonboard_}" | tr '_' '.')"; datos;;
    backup_*)     nodo_backup   "$(echo "${ev#backup_}"   | tr '_' '.')";;
    flash_*)      p=$(b64d "${ev#flash_}"); nodo_flash "${p%%|*}" "${p#*|}";;
    cfgdest_*)    guardar_destino "$(b64d "${ev#cfgdest_}")"; datos;;
  esac
}

# ---------------- despachador principal ----------------
case "$1" in
  instalar)    instalar;;
  desinstalar) desinstalar;;
  arranque)    arranque;;
  cron)        cron;;
  datos)       datos;;
  buscar)      buscar;;
  actualizar)  actualizar;;
  montar)      montar;;
  evento)      evento_web "$2";;
  creds)       fijar_creds "$2" "$3";;
  flash)       nodo_flash "$2" "$3";;
  reboot)      nodo_reboot "$2";;
  reonboard)   nodo_reonboard "$2";;
  backup)      nodo_backup "$2";;
  *)           echo "uso: $0 {instalar|desinstalar|datos|cron|buscar|actualizar|creds|flash|reboot|reonboard|backup}";;
esac
