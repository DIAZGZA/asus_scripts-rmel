#!/bin/sh
# ==========================================================================
#  DNS FaiLover  -  segundo proveedor DDNS + failover de DNS por salud
#  Parte del hub DIAZGZA / asus_scripts-rmel  ·  pestania web propia
#  Se apoya en inadyn (ya presente en Asuswrt-Merlin) para la lista grande
#  de proveedores, y anade un driver propio para Gandi LiveDNS.
#  Se comunica con LocalCA: lee dominio/IP, despliega cert al conmutar y
#  publica un fichero de estado.
# ==========================================================================
export PATH=/sbin:/bin:/usr/sbin:/usr/bin:/opt/sbin:/opt/bin:$PATH

VERSION="0.1.7"
NOMBRE="DNS FaiLover"
REPO="https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Dns_Failover"
APIBASE="https://api.github.com/repos/DIAZGZA/asus_scripts-rmel/contents/Dns_Failover"
ID="dnsfailover"
DIR="/jffs/addons/$ID"
TMP="/tmp/$ID"
WEBDIR="/www/user/$ID"
YO="$DIR/dnsfailover.sh"
PAGINA="dnsfailover.asp"
PESTANA="DNS FaiLover"
MENU="/www/require/modules/menuTree.js"
CONF="$DIR/dnsfailover.conf"
STATE="$DIR/dnsfailover.state"
LOGF="$DIR/dnsfailover.log"
INADYN="/usr/sbin/inadyn"
IConf="$TMP/inadyn.conf"
ICache="$DIR/cache"
# integracion con LocalCA
LCA_DIR="/jffs/addons/LocalCA.d"
LCA_DOMAIN="$LCA_DIR/domain"
LCA_BIN="/jffs/scripts/LocalCA"
LCA_STATUS="$LCA_DIR/failover.status"   # lo lee el panel de LocalCA

mkdir -p "$DIR" "$TMP" "$ICache" 2>/dev/null

# ---------------- utilidades JSON / texto ----------------
esc() { printf '%s' "$1" | tr '\n\t\r' '   ' | tr -d '\000-\037' | sed 's/\\/\\\\/g; s/"/\\"/g; s/</\\u003c/g'; }
N()   { case "$1" in ''|*[!0-9-]*) printf '%s' "${2:-0}";; *) printf '%s' "$1";; esac; }
log() { [ -d "$DIR" ] || return 0; printf '%s|%s\n' "$(date +%s)" "$1" >> "$LOGF"; tail -n 200 "$LOGF" > "$LOGF.t" 2>/dev/null && mv "$LOGF.t" "$LOGF"; }
tconf(){ v=$(grep -m1 "^$1=" "$CONF" 2>/dev/null | sed "s/^$1=//"); [ -n "$v" ] && printf '%s' "$v" || printf '%s' "$2"; }
setconf(){ mkdir -p "$DIR"; touch "$CONF"; grep -v "^$1=" "$CONF" > "$CONF.t" 2>/dev/null; mv "$CONF.t" "$CONF"; printf '%s=%s\n' "$1" "$2" >> "$CONF"; chmod 600 "$CONF"; }
tstate(){ v=$(grep -m1 "^$1=" "$STATE" 2>/dev/null | sed "s/^$1=//"); [ -n "$v" ] && printf '%s' "$v" || printf '%s' "$2"; }
setstate(){ touch "$STATE"; grep -v "^$1=" "$STATE" > "$STATE.t" 2>/dev/null; mv "$STATE.t" "$STATE"; printf '%s=%s\n' "$1" "$2" >> "$STATE"; }

bloquear(){ n=0; while ! mkdir "$TMP/lock" 2>/dev/null; do n=$((n+1)); [ $n -ge 30 ] && return 1; sleep 1; done; return 0; }
liberar(){ rmdir "$TMP/lock" 2>/dev/null; }
publicar(){ mkdir -p "$WEBDIR"; cat > "$WEBDIR/.$1.t"; mv "$WEBDIR/.$1.t" "$WEBDIR/$1"; chmod 644 "$WEBDIR/$1"; }

OSSL=$(command -v openssl 2>/dev/null); [ -z "$OSSL" ] && OSSL=/usr/sbin/openssl
b64d(){ printf '%s' "$1" | "$OSSL" enc -base64 -d -A 2>/dev/null; }

# ---------------- catalogo de proveedores ----------------
# key|etiqueta|inadyn_provider|campos(u=usuario,p=clave/token,h=host)|pista
# 'gandi' y 'custom' son drivers propios (inadyn_provider vacio).
catalogo(){ cat <<'FIN'
dynuapi|Dynu API (apex+comodin, multi-dominio)|dynuapi|u,p,h|Failover de sede por API de Dynu: en Host pon los dominios separados por coma (diazgza.net,diazgza.com); cambia su ipv4Address (apex+comodin). Credenciales OAuth: se toman de LocalCA (acme.conf) o pon Usuario=ClientId y Clave=Secret.
dynu|Dynu (DDNS/inadyn)|default@dynu.com|u,p,h|Usuario Dynu (o IP Update) y contrasena; host = tu dominio/hostname.
cloudflare|Cloudflare|default@cloudflare.com|u,p,h|Usuario = zona (tudominio.com); clave = API Token (Zone:DNS:Edit); host = FQDN del registro.
duckdns|DuckDNS|default@duckdns.org|p,h|Clave = token DuckDNS; host = tu-nombre (sin .duckdns.org).
noip|No-IP|default@no-ip.com|u,p,h|Usuario y contrasena de No-IP; host = tu hostname.
afraid|FreeDNS (afraid.org)|default@freedns.afraid.org|u,p,h|Usuario y contrasena de afraid.org; host = tu dominio.
dyndns|DynDNS / dyndns2|default@dyndns.org|u,p,h|Compatible dyndns2 (Dyn y clones). Usuario, contrasena y host.
google|Google Domains|default@domains.google.com|u,p,h|Usuario y contrasena generados en Google Domains; host = FQDN.
ovh|OVH|default@ovh.com|u,p,h|Usuario y contrasena DynHost de OVH; host = FQDN.
desec|deSEC|default@dedyn.io|u,p,h|Usuario = tu dominio dedyn.io; clave = token; host = FQDN.
dnsexit|DNSExit|default@dnsexit.com|u,p,h|Usuario y contrasena de DNSExit; host = FQDN.
dnsomatic|DNS-O-Matic|default@dnsomatic.com|u,p,h|Usuario y contrasena de DNS-O-Matic.
dynv6|dynv6|default@dynv6.com|p,h|Clave = token dynv6; host = tu zona dynv6.
spdyn|SPDYN|default@spdyn.de|u,p,h|Usuario/host y token de SPDYN.
strato|Strato|default@strato.com|u,p,h|Usuario y contrasena de Strato; host = dominio.
zoneedit|ZoneEdit|default@zoneedit.com|u,p,h|Usuario y contrasena de ZoneEdit; host = FQDN.
easydns|easyDNS|default@easydns.com|u,p,h|Usuario y token de easyDNS; host = FQDN.
nsupdate|nsupdate.info|ipv4@nsupdate.info|u,p,h|Usuario = hostname nsupdate.info; clave = secret; host = FQDN.
freemyip|freemyip.com|default@freemyip.com|p,h|Clave = token freemyip; host = tu subdominio.
changeip|ChangeIP|default@changeip.com|u,p,h|Usuario y contrasena de ChangeIP; host = FQDN.
gandi|Gandi LiveDNS|gandi|p,h|Clave = PAT/API key de Gandi; host = FQDN (usa el dominio + nombre del registro).
custom|Personalizado (dyndns2)|custom|u,p,h|Avanzado: define servidor/ruta dyndns2 en 'Extra' (ddns-server,ddns-path).
FIN
}
prov_campo(){ catalogo | awk -F'|' -v k="$1" -v c="$2" '$1==k{print $'"$2"'}'; }
prov_inadyn(){ catalogo | awk -F'|' -v k="$1" '$1==k{print $3}'; }

# ---------------- IP y salud ----------------
# 0 si la IP dada es publica (encaminable desde internet); 1 si es privada/CGNAT/vacia.
# Cubre 10/8, 172.16/12, 192.168/16, 169.254/16, loopback y CGNAT 100.64.0.0/10.
es_publica(){
  case "$1" in
    ''|0.0.0.0|10.*|127.*|169.254.*|192.168.*|172.1[6-9].*|172.2[0-9].*|172.3[01].*|100.6[4-9].*|100.[7-9][0-9].*|100.1[01][0-9].*|100.12[0-7].*) return 1;;
    *) return 0;;
  esac
}
# IP de la WAN activa tal cual la ve el router (sin consultar servicios externos):
# la del origen de la ruta por defecto, con respaldo a nvram wanN_ipaddr.
wan_cruda(){
  w=$(ip route get 8.8.8.8 2>/dev/null | sed -n 's/.* src \([0-9.]*\).*/\1/p' | head -1)
  [ -n "$w" ] || w=$(nvram get wan0_ipaddr 2>/dev/null)
  [ -n "$w" ] && [ "$w" != 0.0.0.0 ] || w=$(nvram get wan1_ipaddr 2>/dev/null)
  printf '%s' "$w"
}
# IP publica actual del WAN (nvram, con respaldo a servicio externo)
ip_publica(){
  ip=$(nvram get wan0_ipaddr 2>/dev/null)
  es_publica "$ip" || ip=$(curl -fsS --max-time 8 https://api.ipify.org 2>/dev/null || curl -fsS --max-time 8 https://checkip.dns.he.net 2>/dev/null | sed 's/[^0-9.]//g')
  printf '%s' "$ip"
}
# comprueba la salud del objetivo primario.  0 = sano, 1 = caido
salud(){
  tipo=$(tconf health_type url); to=$(N "$(tconf health_timeout 8)" 8)
  # "wan": sano mientras la WAN del router tenga IP PUBLICA; caido si cae a privada/CGNAT (p.ej. 4G).
  # No necesita objetivo externo: detecta que ZGZ ha dejado de ser alcanzable desde fuera.
  if [ "$tipo" = wan ]; then es_publica "$(wan_cruda)" && return 0 || return 1; fi
  tgt=$(tconf health_host ""); [ -n "$tgt" ] || return 0
  case "$tipo" in
    ping) ping -c1 -W"$to" "$tgt" >/dev/null 2>&1 && return 0 || return 1;;
    port) h=${tgt%%:*}; p=${tgt##*:}; [ "$h" = "$p" ] && p=443
          (exec 3<>"/dev/tcp/$h/$p") 2>/dev/null && return 0
          curl -fsS -m "$to" -o /dev/null "https://$h:$p" 2>/dev/null && return 0 || return 1;;
    *)    case "$tgt" in http*) url="$tgt";; *) url="https://$tgt";; esac
          curl -fsS -k -m "$to" -o /dev/null "$url" 2>/dev/null && return 0 || return 1;;
  esac
}
# convierte un valor a IPv4: si ya es una IP la devuelve; si es un nombre (p.ej. el DDNS de
# la otra sede, con IP dinamica) lo resuelve a su IP actual. Asi el registro A siempre apunta bien.
a_ip(){
  v="$1"; [ -n "$v" ] || return 0
  case "$v" in *[!0-9.]*) ;; *) printf '%s' "$v"; return 0;; esac   # solo digitos y puntos => ya es IPv4
  # busybox: la seccion de respuesta va tras "Name:"; la IP es el 3er campo ("Address 1: <IP> [ptr]")
  nslookup "$v" 1.1.1.1 2>/dev/null | awk '/^Name:/{n=1} n&&/^Address/{print $3}' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | head -1
}
# decide que IP se debe publicar ahora (usada por inadyn via --cmd y por los drivers).
# Usa el ESTADO YA CONFIRMADO por el watchdog (con histeresis), no una lectura instantanea,
# para que el salto de IP y la conmutacion real vayan siempre sincronizados.
decidir_ip(){
  modo=$(tconf modo ambos); bip=$(a_ip "$(tconf backup_ip '')")
  pip=$(tconf primary_ip ""); if [ -n "$pip" ]; then pip=$(a_ip "$pip"); else pip=$(ip_publica); fi
  case "$modo" in
    redundancia) printf '%s' "$pip"; return;;
  esac
  est=$(tstate estado primario)
  if [ "$est" = respaldo ] && [ -n "$bip" ]; then printf '%s' "$bip"; else printf '%s' "$pip"; fi
}

# ---------------- integracion LocalCA ----------------
lca_dominio(){
  d=""
  [ -f "$LCA_DOMAIN" ] && d=$(sed -n '1p' "$LCA_DOMAIN" 2>/dev/null | tr -d ' \r\n')
  [ -n "$d" ] || d=$(ls -1 "$LCA_DIR/acme" 2>/dev/null | grep '\.' | grep -vE 'account|acme\.sh|completion|\.conf$' | sed 's/_ecc$//' | head -1)
  [ -n "$d" ] || d=$(nvram get ddns_hostname_x 2>/dev/null | tr -d ' \r\n')
  printf '%s' "$d"
}
lca_hay(){ [ -d "$LCA_DIR" ]; }
# al conmutar de estado: pide a LocalCA desplegar el cert y recargar el proxy
lca_desplegar(){
  [ "$(tconf localca_deploy 1)" = 1 ] || return 0
  lca_hay || return 0
  dom=$(lca_dominio); [ -n "$dom" ] || return 0
  if [ -x "$LCA_BIN" ]; then sh "$LCA_BIN" deploy "$dom" >/dev/null 2>&1; log "LocalCA deploy $dom solicitado"; fi
}
# escribe el estado del failover donde LocalCA/panel lo puedan leer
lca_estado(){
  lca_hay || return 0
  { printf 'estado=%s\n' "$1"; printf 'ip=%s\n' "$2"; printf 'ts=%s\n' "$(date +%s)"; printf 'host=%s\n' "$(tconf host '')"; } > "$LCA_STATUS" 2>/dev/null
}

# ---------------- publicacion DDNS ----------------
# genera el inadyn.conf para el proveedor configurado
genera_inadyn(){
  prov=$(tconf prov ""); pid=$(prov_inadyn "$prov")
  host=$(tconf host ""); u=$(tconf cuser ""); p=$(tconf cpass ""); extra=$(tconf cextra "")
  [ -n "$pid" ] && [ "$pid" != gandi ] || return 1
  fup=$(N "$(tconf forced_days 7)" 7)
  {
    echo "# generado por $NOMBRE $VERSION - no editar a mano"
    echo "period        = 300"
    echo "forced-update = $((fup*86400))"
    if [ "$prov" = custom ]; then
      echo "custom $host {"
      echo "  ddns-server = \"$(tconf custom_server '')\""
      echo "  ddns-path   = \"$(tconf custom_path '')\""
      [ -n "$u" ] && echo "  username = \"$u\""
      [ -n "$p" ] && echo "  password = \"$p\""
      echo "  hostname = \"$host\""
      echo "}"
    else
      echo "provider $pid {"
      [ -n "$u" ] && echo "  username = \"$u\""
      [ -n "$p" ] && echo "  password = \"$p\""
      echo "  hostname = \"$host\""
      [ -n "$extra" ] && echo "  $extra"
      echo "}"
    fi
  } > "$IConf"
  chmod 600 "$IConf"
}
# empuja via inadyn (una pasada). Devuelve 0 si ok.
push_inadyn(){
  genera_inadyn || return 2
  # -1 (una pasada) -n (primer plano) -c (comando que decide la IP: primaria o respaldo)
  out=$("$INADYN" -1 -n -f "$IConf" -c "$YO checkip" 2>&1)
  rc=$?; log "inadyn rc=$rc: $(printf '%s' "$out" | grep -iE 'error|fail|success|updat' | tail -1)"
  return $rc
}
# driver propio: Gandi LiveDNS (PUT del registro A a la IP decidida)
push_gandi(){
  key=$(tconf cpass ""); host=$(tconf host ""); ttl=$(N "$(tconf ttl 300)" 300)
  dom=$(tconf cextra ""); [ -n "$dom" ] || dom="$host"
  name="@"
  case "$host" in *.*) case "$host" in *"$dom") name=$(printf '%s' "$host" | sed "s/\.*$dom\$//"); [ -n "$name" ] || name="@";; esac;; esac
  ip=$(decidir_ip); [ -n "$ip" ] || return 1
  code=$(curl -fsS -m 20 -o /dev/null -w '%{http_code}' -X PUT \
    "https://api.gandi.net/v5/livedns/domains/$dom/records/$name/A" \
    -H "Authorization: Bearer $key" -H "Content-Type: application/json" \
    --data "{\"rrset_ttl\":$ttl,\"rrset_values\":[\"$ip\"]}" 2>/dev/null)
  log "gandi $name.$dom -> $ip (HTTP $code)"
  case "$code" in 20*|201) return 0;; *) return 1;; esac
}
# --- driver propio: Dynu API v2 (failover de sede, apex+comodin, varios dominios) ---
# credenciales OAuth: del propio addon (cuser=ClientId, cpass=Secret) o de LocalCA (acme.conf)
dynu_creds(){
  DYNU_CID=$(tconf cuser ""); DYNU_SEC=$(tconf cpass "")
  if { [ -z "$DYNU_CID" ] || [ -z "$DYNU_SEC" ]; } && [ -f "$LCA_DIR/acme.conf" ]; then
    [ -n "$DYNU_CID" ] || DYNU_CID=$(. "$LCA_DIR/acme.conf" >/dev/null 2>&1; printf '%s' "$Dynu_ClientId")
    [ -n "$DYNU_SEC" ] || DYNU_SEC=$(. "$LCA_DIR/acme.conf" >/dev/null 2>&1; printf '%s' "$Dynu_Secret")
  fi
  [ -n "$DYNU_CID" ] && [ -n "$DYNU_SEC" ]
}
dynu_token(){
  dynu_creds || return 1
  curl -fsS -m 20 -u "$DYNU_CID:$DYNU_SEC" "https://api.dynu.com/v2/oauth2/token" 2>/dev/null \
    | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p' | head -1
}
# pone la ipv4Address de cada dominio (host = lista coma) a la IP decidida, conservando el resto del objeto
push_dynu_api(){
  ip=$(decidir_ip); [ -n "$ip" ] || return 3
  tok=$(dynu_token); [ -n "$tok" ] || { log "dynu-api: sin token (revisa ClientId/Secret)"; return 4; }
  doms=$(tconf host ""); [ -n "$doms" ] || { log "dynu-api: no hay dominios en Host"; return 2; }
  fallo=0; n=0; oIFS=$IFS; IFS=', '
  for d in $doms; do
    [ -n "$d" ] || continue; n=$((n+1))
    id=$(curl -fsS -m 20 -H "Authorization: Bearer $tok" "https://api.dynu.com/v2/dns/getroot/$d" 2>/dev/null | sed -n 's/.*"id":\([0-9]*\).*/\1/p' | head -1)
    [ -n "$id" ] || { log "dynu-api: '$d' sin id"; fallo=1; continue; }
    obj=$(curl -fsS -m 20 -H "Authorization: Bearer $tok" "https://api.dynu.com/v2/dns/$id" 2>/dev/null)
    name=$(printf '%s' "$obj" | sed -n 's/.*"name":"\([^"]*\)".*/\1/p' | head -1)
    group=$(printf '%s' "$obj" | sed -n 's/.*"group":"\([^"]*\)".*/\1/p' | head -1)
    ttl=$(printf '%s' "$obj" | sed -n 's/.*"ttl":\([0-9]*\).*/\1/p' | head -1)
    bo(){ printf '%s' "$obj" | grep -oE "\"$1\":(true|false)" | head -1 | sed 's/.*://'; }
    body="{\"name\":\"$name\",\"group\":\"$group\",\"ipv4Address\":\"$ip\",\"ipv6Address\":null,\"ttl\":${ttl:-90},\"ipv4\":$(bo ipv4),\"ipv6\":$(bo ipv6),\"ipv4WildcardAlias\":$(bo ipv4WildcardAlias),\"ipv6WildcardAlias\":$(bo ipv6WildcardAlias),\"allowZoneTransfer\":$(bo allowZoneTransfer),\"dnssec\":$(bo dnssec)}"
    code=$(curl -fsS -m 20 -o "$TMP/dynu.out" -w '%{http_code}' -X POST "https://api.dynu.com/v2/dns/$id" \
      -H "Authorization: Bearer $tok" -H "Content-Type: application/json" --data "$body" 2>/dev/null)
    sc=$(sed -n 's/.*"statusCode":\([0-9]*\).*/\1/p' "$TMP/dynu.out" 2>/dev/null | head -1)
    if [ "$code" = 200 ] && { [ -z "$sc" ] || [ "$sc" = 200 ]; }; then log "dynu-api: $name -> $ip OK"
    else log "dynu-api: $name -> $ip FALLO (HTTP $code / sc ${sc:-?})"; fallo=1; fi
    rm -f "$TMP/dynu.out"
  done
  IFS=$oIFS
  [ "$n" -gt 0 ] || return 2
  return $fallo
}
# empuja con el driver adecuado segun proveedor
publicar_ddns(){
  prov=$(tconf prov "");
  case "$prov" in
    gandi)   push_gandi;;
    dynuapi) push_dynu_api;;
    "")      return 2;;
    *)       push_inadyn;;
  esac
}

# ---------------- resolucion actual (para el panel) ----------------
resolver(){ host=$(tconf host ""); [ -n "$host" ] || return; nslookup "$host" 1.1.1.1 2>/dev/null | awk '/^Name:/{n=1} n&&/^Address/{print $3}' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | head -3 | tr '\n' ' '; }
# resuelve CADA dominio de la lista por separado -> JSON array [{"h":dom,"ip":ip}]
resolver_map(){
  host=$(tconf host ""); [ -n "$host" ] || { printf ''; return; }
  oi=$IFS; IFS=', '; out=""
  for d in $host; do
    [ -n "$d" ] || continue
    rip=$(nslookup "$d" 1.1.1.1 2>/dev/null | awk '/^Name:/{n=1} n&&/^Address/{print $3}' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | head -1)
    out="$out${out:+,}{\"h\":\"$(esc "$d")\",\"ip\":\"$(esc "$rip")\"}"
  done
  IFS=$oi; printf '%s' "$out"
}

# ---------------- watchdog (cron) ----------------
watchdog(){
  bloquear || return
  prov=$(tconf prov "")
  if [ -z "$prov" ]; then liberar; return; fi
  if [ "$(tconf enabled 1)" != 1 ]; then liberar; return; fi   # en pausa: no toca el DNS
  modo=$(tconf modo ambos); bip=$(tconf backup_ip "")
  prev_est=$(tstate estado primario)
  vb=$(tconf log_detallado 0)
  # --- decision de estado con HISTERESIS ---
  # raw = lectura instantanea de salud; solo se "confirma" tras N lecturas seguidas iguales.
  if [ "$modo" = redundancia ] || [ -z "$bip" ]; then
    est=primario; setstate pend_est ""; setstate pend_n 0
  else
    salud && raw=primario || raw=respaldo
    [ "$vb" = 1 ] && log "detalle: salud primario=$([ "$raw" = primario ] && echo OK || echo CAIDO), estado actual=$prev_est"
    if [ "$raw" = "$prev_est" ]; then
      est="$prev_est"; setstate pend_est ""; setstate pend_n 0          # estable: sin cambio pendiente
    else
      thr=$(N "$(tconf hist_n 3)" 3); [ "$thr" -ge 1 ] || thr=3
      pe=$(tstate pend_est ""); pn=$(N "$(tstate pend_n 0)" 0)
      if [ "$pe" = "$raw" ]; then pn=$((pn+1)); else pn=1; fi
      if [ "$pn" -ge "$thr" ]; then
        est="$raw"; setstate pend_est ""; setstate pend_n 0             # confirmado: conmuta
      else
        est="$prev_est"; setstate pend_est "$raw"; setstate pend_n "$pn"
        log "histeresis: WAN sugiere '$raw' ($pn/$thr); sigo en '$prev_est'"
      fi
    fi
  fi
  setstate estado "$est"                 # decidir_ip leera este estado confirmado
  nueva=$(decidir_ip)
  prev_ip=$(tstate ip "")
  conm=0; [ "$est" != "$prev_est" ] && conm=1
  cambio=0; [ "$nueva" != "$prev_ip" ] && cambio=1
  if [ "$cambio" = 1 ] || [ "$conm" = 1 ]; then
    publicar_ddns; rc=$?
    setstate ip "$nueva"; setstate last_ts "$(date +%s)"; setstate last_rc "$rc"
    setstate last_msg "$([ "$rc" = 0 ] && echo "Publicado ($est, IP $nueva)" || echo "Error al publicar (código $rc)")"
    if [ "$conm" = 1 ]; then
      log "CONMUTACION: $prev_est -> $est (IP $nueva)"
      lca_estado "$est" "$nueva"; lca_desplegar
    fi
  fi
  liberar
  datos
}

# ---------------- datos para el panel ----------------
datos(){
  ts=$(date +%s)
  prov=$(tconf prov ""); host=$(tconf host ""); modo=$(tconf modo ambos)
  pip=$(tconf primary_ip ""); [ -n "$pip" ] || pip=$(ip_publica)
  bip=$(tconf backup_ip ""); brip=$(a_ip "$bip")
  salud && sal=1 || sal=0
  res=$(resolver)
  cat_json=$(catalogo | awk -F'|' '{printf "%s{\"k\":\"%s\",\"n\":\"%s\",\"campos\":\"%s\",\"pista\":\"%s\"}", (NR>1?",":""), $1,$2,$4,$5}')
  logj=""; oIFS=$IFS; IFS='
'
  for line in $(tail -n 25 "$LOGF" 2>/dev/null); do
    lts=${line%%|*}; lmsg=${line#*|}
    logj="$logj${logj:+,}{\"ts\":$(N "$lts" 0),\"m\":\"$(esc "$lmsg")\"}"
  done
  IFS=$oIFS
  publicar "$PAGINA.json" <<FIN
{"v":"$VERSION","ts":$ts,
"catalogo":[$cat_json],
"cfg":{"modo":"$(esc "$modo")","prov":"$(esc "$prov")","host":"$(esc "$host")","cuser":"$(esc "$(tconf cuser '')")","cpass":$([ -n "$(tconf cpass '')" ] && echo 1 || echo 0),"cextra":"$(esc "$(tconf cextra '')")","health_host":"$(esc "$(tconf health_host '')")","health_type":"$(esc "$(tconf health_type url)")","backup_ip":"$(esc "$bip")","primary_ip":"$(esc "$(tconf primary_ip '')")","ttl":$(N "$(tconf ttl 300)" 300),"hist_n":$(N "$(tconf hist_n 3)" 3),"enabled":$(tconf enabled 1),"log_detallado":$(tconf log_detallado 0),"localca_deploy":$(tconf localca_deploy 1)},
"estado":{"ip_publica":"$(esc "$pip")","backup_ip":"$(esc "$bip")","backup_resuelto":"$(esc "$brip")","salud_primario":$sal,"resuelve":"$(esc "$res")","failover_activo":$([ "$(tstate estado primario)" = respaldo ] && echo 1 || echo 0),"est":"$(esc "$(tstate estado primario)")","pend_est":"$(esc "$(tstate pend_est '')")","pend_n":$(N "$(tstate pend_n 0)" 0),"resuelve_map":[$(resolver_map)],"last_ts":$(N "$(tstate last_ts 0)" 0),"last_rc":$(N "$(tstate last_rc -1)" -1),"last_msg":"$(esc "$(tstate last_msg '')")"},
"localca":{"hay":$(lca_hay && echo 1 || echo 0),"dominio":"$(esc "$(lca_dominio)")"},
"backups":[$(backups_json)],
"log":[$logj],
"inadyn":$([ -x "$INADYN" ] && echo 1 || echo 0)}
FIN
}

# guarda la configuracion desde el panel (pares clave:base64 separados por &)
guardar_cfg(){
  oi=$IFS; IFS='&'
  for par in $1; do
    [ -n "$par" ] || continue
    k=${par%%:*}; v=$(b64d "${par#*:}")
    case "$k" in modo|prov|host|cuser|cpass|cextra|health_host|health_type|backup_ip|primary_ip|ttl|hist_n|enabled|log_detallado|localca_deploy|forced_days|custom_server|custom_path|health_timeout) setconf "$k" "$v";; esac
  done
  IFS=$oi
  log "configuracion guardada desde el panel"
}
# prueba: publica ahora y reporta
probar(){
  prov=$(tconf prov ""); host=$(tconf host "")
  if [ -z "$prov" ]; then setstate last_rc 9; setstate last_msg "Elige un proveedor y guarda la configuración antes de probar."; datos; return; fi
  if [ -z "$host" ]; then setstate last_rc 9; setstate last_msg "Falta el Host/FQDN a actualizar."; datos; return; fi
  publicar_ddns; rc=$?
  case "$rc" in
    0) m="Publicado correctamente en $prov (IP $(decidir_ip)).";;
    2) m="Proveedor sin configurar.";;
    *) m="El proveedor devolvió error (código $rc). Revisa usuario, clave/token y host.";;
  esac
  setstate last_ts "$(date +%s)"; setstate last_rc "$rc"; setstate last_msg "$m"; log "prueba manual rc=$rc"; datos
}

# ---------------- web / menu / cron / instalar ----------------
evento_web(){
  ev="$1"
  case "$ev" in
    datos)     datos;;
    probar)    probar;;
    watchdog)  watchdog;;
    buscar)    buscar;;
    actualizar) actualizar;;
    habilitar)    setconf enabled 1; log "failover HABILITADO desde el panel"; datos;;
    deshabilitar) setconf enabled 0; log "failover DESHABILITADO desde el panel (en pausa)"; datos;;
    logvaciar)    : > "$LOGF"; log "registro vaciado desde el panel"; datos;;
    confbackup)   conf_backup; datos;;
    confrestore_*) conf_restore "$(b64d "${ev#confrestore_}")"; datos;;
    cfg_*)     guardar_cfg "$(b64d "${ev#cfg_}")"; datos;;
  esac
}

# --- copias de seguridad de la configuracion (en el router, los secretos NO salen) ---
BKDIR="$DIR/backups"
conf_backup(){
  mkdir -p "$BKDIR"; chmod 700 "$BKDIR"
  f="$BKDIR/conf-$(date +%Y%m%d-%H%M%S).bak"
  cp "$CONF" "$f" 2>/dev/null && chmod 600 "$f" && log "copia de configuracion creada: $(basename "$f")"
  # conserva solo las 10 ultimas
  ls -1t "$BKDIR"/conf-*.bak 2>/dev/null | tail -n +11 | while read -r old; do rm -f "$old"; done
}
conf_restore(){
  f="$BKDIR/$(basename "$1")"
  case "$f" in "$BKDIR"/conf-*.bak) ;; *) log "restore: nombre invalido"; return 1;; esac
  [ -f "$f" ] || { log "restore: no existe $(basename "$f")"; return 1; }
  cp "$f" "$CONF" 2>/dev/null && chmod 600 "$CONF" && log "configuracion restaurada desde $(basename "$f")"
}
# lista de copias para el panel (JSON array de nombres)
backups_json(){
  b=""; for f in $(ls -1t "$BKDIR"/conf-*.bak 2>/dev/null); do b="$b${b:+,}\"$(esc "$(basename "$f")")\""; done
  printf '%s' "$b"
}

buscar(){
  tsn=$(date +%s)
  rem=$(curl -fsSL -m 15 -H "Accept: application/vnd.github.raw" "$APIBASE/version?ref=main&t=$tsn" 2>/dev/null | tr -d ' \r\n')
  [ -n "$rem" ] || rem=$(curl -fsSL -m 15 "$REPO/dnsfailover.sh?t=$tsn" 2>/dev/null | grep -m1 '^VERSION=' | sed 's/^VERSION=//; s/"//g')
  hay=0; [ -n "$rem" ] && [ "$rem" != "$VERSION" ] && hay=1
  publicar buscar.json <<FIN
{"ts":$tsn,"local":"$VERSION","remoto":"$(esc "$rem")","hay":$hay}
FIN
}
actualizar(){ curl -fsL -m 60 -H "Accept: application/vnd.github.raw" "$APIBASE/instalar.sh?ref=main&t=$(date +%s)" -o "$TMP/inst.sh" 2>/dev/null \
    || curl -fsL -m 60 "$REPO/instalar.sh" -o "$TMP/inst.sh"; [ -s "$TMP/inst.sh" ] && exec sh "$TMP/inst.sh"; }

borrar_paginas(){
  for f in /www/user/user*.title; do [ -f "$f" ] || continue
    if grep -qxF "$PESTANA" "$f" 2>/dev/null; then b=$(echo "$f" | sed 's/\.title$//'); rm -f "$b.asp" "$f"; fi
  done
}
montar(){
  n=0; while ! mkdir /tmp/panelmenu.lock 2>/dev/null; do n=$((n+1)); [ $n -ge 10 ] && break; sleep 1; done
  mkdir -p "$WEBDIR"; chmod 755 "$WEBDIR"; borrar_paginas
  cp "$DIR/comun.js" "$WEBDIR/comun.js" 2>/dev/null; chmod 644 "$WEBDIR/comun.js"
  cp "$DIR/logo.png" "$WEBDIR/logo.png" 2>/dev/null; chmod 644 "$WEBDIR/logo.png" 2>/dev/null
  . /usr/sbin/helper.sh
  am_get_webui_page "$DIR/$PAGINA"
  if [ "$am_webui_page" = none ]; then rmdir /tmp/panelmenu.lock; echo "No quedan huecos para paginas de addons."; return 1; fi
  cp "$DIR/$PAGINA" "/www/user/$am_webui_page"; chmod 644 "/www/user/$am_webui_page"
  echo "$PESTANA" > "/www/user/${am_webui_page%.asp}.title"
  setstate pagina "$am_webui_page"
  [ -f /tmp/menuTree.js ] || cp "$MENU" /tmp/menuTree.js
  umount "$MENU" 2>/dev/null
  sed -i "/tabName: \"$PESTANA\"/d" /tmp/menuTree.js
  linea="{url: \"$am_webui_page\", tabName: \"$PESTANA\"},"
  awk -v l="$linea" '/index: "menu_GuestNetwork"/{a=1} a && !h && /tab: \[/{print; print l; h=1; next} {print}' /tmp/menuTree.js > "$TMP/menu"
  grep -qF "$linea" "$TMP/menu" || awk -v l="$linea" '/index: "menu_GuestNetwork"/{a=1} a && !h && /url: "NULL"/{print l; h=1} {print}' /tmp/menuTree.js > "$TMP/menu"
  if grep -qF "$linea" "$TMP/menu"; then cat "$TMP/menu" > /tmp/menuTree.js; else echo "No he encontrado la seccion del menu."; fi
  rm -f "$TMP/menu"; chmod 644 /tmp/menuTree.js
  mount -o bind /tmp/menuTree.js "$MENU"
  rmdir /tmp/panelmenu.lock
  log "pagina montada en $am_webui_page"
}
quitar_menu(){
  [ -f /tmp/menuTree.js ] || cp "$MENU" /tmp/menuTree.js
  umount "$MENU" 2>/dev/null
  sed -i "/tabName: \"$PESTANA\"/d" /tmp/menuTree.js
  mount -o bind /tmp/menuTree.js "$MENU"
}
ganchos(){
  SS="/jffs/scripts/services-start"; SE="/jffs/scripts/service-event"
  for f in "$SS" "$SE"; do [ -f "$f" ] || { echo '#!/bin/sh' > "$f"; chmod +x "$f"; }; done
  grep -q "$YO montar" "$SS" || echo "[ -x \"$YO\" ] && sh $YO montar &   # $ID" >> "$SS"
  grep -q "${ID}_" "$SE" || cat >> "$SE" <<FIN
echo "\$2" | grep -q "^${ID}_" && { sh $YO event "\${2#${ID}_}" & }   # $ID
FIN
  chmod +x "$SS" "$SE"
}
cron(){ cru a "$ID" "*/5 * * * * $YO watchdog" 2>/dev/null; }
en_amtm(){ :; }
arranque(){ montar; }
instalar(){ ganchos; cron; montar; datos; echo "$NOMBRE $VERSION instalado. Abre la pestana «$PESTANA» en la interfaz del router."; }
desinstalar(){
  cru d "$ID" 2>/dev/null
  quitar_menu
  borrar_paginas
  sed -i "/# $ID\$/d" /jffs/scripts/services-start /jffs/scripts/service-event 2>/dev/null
  rm -rf "$WEBDIR" "$TMP"
  echo "$NOMBRE desinstalado. La configuracion en $DIR se conserva (borrala a mano si quieres)."
}

case "$1" in
  instalar)    instalar;;
  desinstalar) desinstalar;;
  montar)      montar;;
  datos)       datos;;
  watchdog)    watchdog;;
  checkip)     decidir_ip;;
  probar)      probar;;
  buscar)      buscar;;
  actualizar)  actualizar;;
  event)       evento_web "$2";;
  *) echo "uso: $0 {instalar|desinstalar|datos|watchdog|checkip|probar|buscar|actualizar|event <ev>}";;
esac
