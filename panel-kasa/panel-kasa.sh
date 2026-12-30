#!/bin/sh
# Panel Kasa - control y consumo de enchufes TP-Link Kasa desde el router (Asuswrt-Merlin)
# Habla el protocolo local de Kasa (TCP 9999, XOR autokey) sin depender de la nube.
# Sin argumentos abre el menu (tambien desde amtm).
VERSION="0.10.0"
NOMBRE="Panel Kasa"
REPO=https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/panel-kasa
export PATH=/sbin:/bin:/usr/sbin:/usr/bin:/opt/sbin:/opt/bin:$PATH
ID=panelkasa
DIR=/jffs/addons/$ID
TMP=/tmp/$ID
WEBDIR=/www/user/$ID
YO=$DIR/panel-kasa.sh
PAGINA=kasa.asp
PESTANA="Kasa"
MENU=/www/require/modules/menuTree.js
AMTM=/jffs/addons/amtm/personalscript.conf
DEVF=$DIR/devices      # una IP por linea
PROGF=$DIR/prog        # i|HHMM|on/off|cronid
WDF=$DIR/wd            # i|host
CONF=$DIR/kasa.conf    # EUR=...  TAPO_USER=...  TAPO_PASS=...
TAPOF=$DIR/tapo        # una IP Tapo (firmware camara/hub, HTTPS 443) por linea
OSSL=$(which openssl 2>/dev/null); [ -x "$OSSL" ] || OSSL=/usr/sbin/openssl
HISTMAX=500
umask 077
mkdir -p "$TMP" "$DIR"

LOGF=$DIR/log          # registro propio: epoch|nivel(i/w/e)|mensaje
_logf() { [ -d "$DIR" ] || return 0; _l=$(tail -n1 "$LOGF" 2>/dev/null | cut -d'|' -f3-); [ "$_l" = "$2" ] && return 0; printf '%s|%s|%s\n' "$(date +%s)" "$1" "$2" >> "$LOGF"; tail -n 150 "$LOGF" > "$LOGF.t" 2>/dev/null && mv "$LOGF.t" "$LOGF"; }
log()  { logger -t "$ID" "$*"; _logf i "$*"; }
logw() { logger -t "$ID" "AVISO: $*"; _logf w "$*"; }
loge() { logger -t "$ID" "ERROR: $*"; _logf e "$*"; }
nv() { nvram get "$1" 2>/dev/null; }
num() { case "$1" in ''|*[!0-9]*) echo "${2:-0}";; *) echo "$1";; esac; }
esc() { printf '%s' "$1" | tr '\n\t\r' '   ' | tr -d '\000-\037' | sed 's/\\/\\\\/g; s/"/\\"/g; s/</\\u003c/g'; }
publicar() { mkdir -p "$WEBDIR"; cat > "$WEBDIR/.$1" && mv "$WEBDIR/.$1" "$WEBDIR/$1"; }
eur() { e=$(grep -m1 '^EUR=' "$CONF" 2>/dev/null | sed 's/^EUR=//'); case "$e" in ''|*[!0-9.]*) echo "0.15";; *) echo "$e";; esac; }
tconf() { v=$(grep -m1 "^$1=" "$CONF" 2>/dev/null | sed "s/^$1=//"); [ -n "$v" ] && printf '%s' "$v" || printf '%s' "$2"; }
conf_set() { k="$1"; v="$2"; t="$CONF.t"; { [ -f "$CONF" ] && grep -v "^$k=" "$CONF" 2>/dev/null; echo "$k=$v"; } > "$t" && mv "$t" "$CONF"; chmod 600 "$CONF" 2>/dev/null; }
nc_bin() { for n in /usr/bin/nc /bin/nc /opt/bin/nc; do [ -x "$n" ] && { echo "$n"; return; }; done; echo nc; }

# ---------- protocolo Kasa ----------
# frame = 4 bytes big-endian de longitud + cifrado XOR autokey (clave inicial 171)
k_frame() {
	printf '%s' "$1" | hexdump -v -e '/1 "%u\n"' | awk '
		function xor8(a,k,  j,r,ba,bk){ r=0; for(j=128;j>=1;j/=2){ ba=(a>=j); bk=(k>=j); if(ba)a-=j; if(bk)k-=j; if(ba!=bk)r+=j } return r }
		BEGIN{ key=171; n=0 }
		{ c=xor8($1,key); key=c; out[n++]=c }
		END{ printf "%c%c%c%c", int(n/16777216)%256,int(n/65536)%256,int(n/256)%256,n%256; for(i=0;i<n;i++) printf "%c", out[i] }'
}
# envia json a <ip>:9999 y devuelve el json descifrado (vacio si no responde)
k_send() {
	k_frame "$2" | $(nc_bin) -w "${3:-3}" "$1" 9999 2>/dev/null | hexdump -v -e '/1 "%u\n"' | awk '
		function xor8(a,k,  j,r,ba,bk){ r=0; for(j=128;j>=1;j/=2){ ba=(a>=j); bk=(k>=j); if(ba)a-=j; if(bk)k-=j; if(ba!=bk)r+=j } return r }
		BEGIN{ key=171; i=0 }
		{ v[i++]=$1 }
		END{ for(j=4;j<i;j++){ c=v[j]; printf "%c", xor8(c,key); key=c } }'
}
k_sysinfo() { k_send "$1" '{"system":{"get_sysinfo":null}}'; }
k_emeter()  { k_send "$1" '{"emeter":{"get_realtime":null}}'; }
k_set()     { k_send "$1" "{\"system\":{\"set_relay_state\":{\"state\":$2}}}" >/dev/null 2>&1; }
# extrae "campo":valor (texto entre comillas) o "campo":numero
js()  { echo "$1" | sed -n "s/.*\"$2\":\"\([^\"]*\)\".*/\1/p" | head -n1; }
jn()  { echo "$1" | sed -n "s/.*\"$2\":\([0-9.-]*\).*/\1/p" | head -n1; }

# set <i> on|off   (para cron de horarios)
cli_set() {
	ip=$(sed -n "$(( $1 + 1 ))p" "$DEVF" 2>/dev/null); [ -z "$ip" ] && return
	case "$2" in on|1) k_set "$ip" 1; log "set $ip ON";; off|0) k_set "$ip" 0; log "set $ip OFF";; esac
}
cli_cycle() {
	ip=$(sed -n "$(( $1 + 1 ))p" "$DEVF" 2>/dev/null); [ -z "$ip" ] && return
	k_set "$ip" 0; log "cycle $ip: OFF"; sleep "${2:-5}"; k_set "$ip" 1; log "cycle $ip: ON"
}
# watchdog: si el host no responde, reinicia el enchufe de ese dispositivo
wdcheck() {
	[ -f "$WDF" ] || return 0
	while IFS='|' read -r i host; do
		[ -n "$host" ] || continue
		if ! ping -c 2 -W 2 "$host" >/dev/null 2>&1; then
			log "watchdog: $host NO responde -> reinicio enchufe $i"
			echo "$(date '+%Y-%m-%d %H:%M:%S') $host caido -> power-cycle enchufe $i" >> "$DIR/wd.log"
			cli_cycle "$i" 6
		fi
	done < "$WDF"
}

# ---------- protocolo Tapo (SslAesTransport: H200 y firmware camara, HTTPS 443) ----------
# usuario local = admin (el email de la nube lo rechaza); clave = la de la cuenta Tapo (SHA256).
t_up()  { tr 'a-f' 'A-F'; }
t_sh()  { printf '%s' "$1" | $OSSL dgst -sha256 | sed 's/^.*= //' | t_up; }
t_mh()  { printf '%s' "$1" | $OSSL dgst -md5    | sed 's/^.*= //' | t_up; }
t_k16() { printf '%s' "$1" | $OSSL dgst -sha256 | sed 's/^.*= //' | cut -c1-32; }
t_b64d(){ printf '%s' "$1" | $OSSL base64 -d -A 2>/dev/null; }
t_post(){ curl -sk -m "${3:-6}" -X POST "https://$1" -H 'Content-Type: application/json; charset=UTF-8' -H 'requestByApp: true' -H 'Accept: application/json' -H 'User-Agent: Tapo CameraClient Android' -d "$2" 2>/dev/null; }
# abre sesion con <ip>; define T_KEY T_IV T_PNH T_SEQ T_URL. 0 ok / 1 sin respuesta / 2 clave / 3 handshake2
t_login() {
	tip="$1"; tu=$(tconf TAPO_USER admin); tp=$(tconf TAPO_PASS)
	T_URL=""; [ -n "$tp" ] || return 1
	T_SN=""; for user in "$tu" admin; do
		[ -n "$user" ] || continue
		T_LN=$($OSSL rand -hex 8 | t_up)
		r=$(t_post "$tip" "{\"method\":\"login\",\"params\":{\"cnonce\":\"$T_LN\",\"encrypt_type\":\"3\",\"username\":\"$user\"}}")
		T_SN=$(echo "$r" | sed -n 's/.*"nonce":"\([^"]*\)".*/\1/p')
		T_DC=$(echo "$r" | sed -n 's/.*"device_confirm":"\([^"]*\)".*/\1/p')
		[ -n "$T_SN" ] && { T_USER="$user"; break; }
	done
	[ -n "$T_SN" ] || return 1
	ph=$(t_sh "$tp"); if [ "$(t_sh "$T_LN$ph$T_SN")$T_SN$T_LN" = "$T_DC" ]; then T_PH="$ph"
	else ph=$(t_mh "$tp"); if [ "$(t_sh "$T_LN$ph$T_SN")$T_SN$T_LN" = "$T_DC" ]; then T_PH="$ph"; else return 2; fi; fi
	dp="$(t_sh "$T_PH$T_LN$T_SN")$T_LN$T_SN"
	r=$(t_post "$tip" "{\"method\":\"login\",\"params\":{\"cnonce\":\"$T_LN\",\"encrypt_type\":\"3\",\"digest_passwd\":\"$dp\",\"username\":\"$T_USER\"}}")
	T_STOK=$(echo "$r" | sed -n 's/.*"stok":"\([^"]*\)".*/\1/p')
	T_SEQ=$(echo "$r" | sed -n 's/.*"start_seq":\([0-9]*\).*/\1/p')
	[ -n "$T_STOK" ] || return 3
	hk=$(t_sh "$T_LN$T_PH$T_SN")
	T_KEY=$(t_k16 "lsk$T_LN$T_SN$hk"); T_IV=$(t_k16 "ivb$T_LN$T_SN$hk")
	T_PNH=$(t_sh "$T_PH$T_LN"); T_URL="https://$tip/stok=$T_STOK/ds"; return 0
}
# envia peticion interna <json> por la sesion abierta y devuelve el json descifrado
t_cmd() {
	[ -n "$T_URL" ] || return 1
	enc=$(printf '%s' "$1" | $OSSL enc -aes-128-cbc -K "$T_KEY" -iv "$T_IV" 2>/dev/null | $OSSL base64 -A)
	env="{\"method\":\"securePassthrough\",\"params\":{\"request\":\"$enc\"}}"
	tag=$(t_sh "$T_PNH$env$T_SEQ")
	resp=$(curl -sk -m 6 -X POST "$T_URL" -H 'Content-Type: application/json; charset=UTF-8' -H 'requestByApp: true' -H 'Accept: application/json' -H 'User-Agent: Tapo CameraClient Android' -H "Seq: $T_SEQ" -H "Tapo_tag: $tag" -d "$env" 2>/dev/null)
	T_SEQ=$((T_SEQ+1))
	er=$(echo "$resp" | sed -n 's/.*"response":"\([^"]*\)".*/\1/p')
	[ -n "$er" ] && t_b64d "$er" | $OSSL enc -d -aes-128-cbc -K "$T_KEY" -iv "$T_IV" 2>/dev/null
}
# enciende/apaga un enchufe Tapo (por indice en TAPOF)
t_cli_set() {
	ip=$(sed -n "$(( $1 + 1 ))p" "$TAPOF" 2>/dev/null); [ -z "$ip" ] && return
	t_login "$ip" || return
	case "$2" in on|1) v=true;; *) v=false;; esac
	t_cmd "{\"method\":\"set\",\"device_info\":{\"device_on\":$v}}" >/dev/null 2>&1; log "tapo set $ip $2"
}
# control de camara Tapo:  <indice> <priv|led|md> <on|off>   o   <indice> ptz <up|down|left|right>
t_cam_set() {
	ip=$(sed -n "$(( $1 + 1 ))p" "$TAPOF" 2>/dev/null); [ -z "$ip" ] && return
	t_login "$ip" || return
	case "$2" in
		priv) t_cmd "{\"method\":\"set\",\"lens_mask\":{\"lens_mask_info\":{\"enabled\":\"$3\"}}}" >/dev/null 2>&1;;
		led)  t_cmd "{\"method\":\"set\",\"led\":{\"config\":{\"enabled\":\"$3\"}}}" >/dev/null 2>&1;;
		md)   t_cmd "{\"method\":\"set\",\"motion_detection\":{\"motion_det\":{\"enabled\":\"$3\"}}}" >/dev/null 2>&1;;
		ptz)  case "$3" in up) xy='"x_coord":"0","y_coord":"15"';; down) xy='"x_coord":"0","y_coord":"-15"';; left) xy='"x_coord":"-15","y_coord":"0"';; right) xy='"x_coord":"15","y_coord":"0"';; *) return;; esac
		      t_cmd "{\"method\":\"do\",\"motor\":{\"move\":{$xy}}}" >/dev/null 2>&1;;
	esac
	log "tapo cam $ip $2 $3"
}

# ---------- grabacion RTSP -> USB (estilo NVR, con ffmpeg) ----------
GRABF=$DIR/grab        # tag|rtsp_url|segsecs|keepdays|on
CAMF=$DIR/cam          # camaras RTSP/ONVIF descubiertas: ip|nombre|marca|puertos
FFMPEG=$(which ffmpeg 2>/dev/null); [ -x "$FFMPEG" ] || FFMPEG=/opt/bin/ffmpeg
# Autodetecta el punto de montaje del USB (robusto: no depende del ultimo campo de df,
# que se parte si el nombre del dispositivo es largo). Busca un campo que sea un
# punto de montaje bajo /tmp/mnt o /mnt; si falla, escanea esos directorios.
usb_base() {
	b=$(df 2>/dev/null | awk '/\/dev\/sd/{for(i=1;i<=NF;i++) if($i ~ /^\/(tmp\/mnt|mnt)\/./){print $i; exit}}')
	[ -n "$b" ] && [ -d "$b" ] && { echo "$b"; return; }
	for d in /tmp/mnt/*/ /mnt/*/; do
		[ -d "$d" ] || continue
		case "$d" in */defaults/) continue;; esac
		m="${d%/}"
		if command -v mountpoint >/dev/null 2>&1; then mountpoint -q "$m" 2>/dev/null && { echo "$m"; return; }
		elif grep -q " $m " /proc/mounts 2>/dev/null; then echo "$m"; return
		elif [ -w "$m" ]; then echo "$m"; return; fi
	done
}
rec_base() { b=$(usb_base); [ -n "$b" ] && echo "$b/panelkasa-rec"; }
g_pid()   { echo "$TMP/grab.$1.pid"; }
g_run()   { p=$(cat "$(g_pid "$1")" 2>/dev/null); [ -n "$p" ] && kill -0 "$p" 2>/dev/null; }
g_line()  { grep -m1 "^$1|" "$GRABF" 2>/dev/null; }
g_tagat() { sed -n "$(( $1 + 1 ))p" "$GRABF" 2>/dev/null | cut -d'|' -f1; }
grab_start() {
	umask 022
	tag="$1"; ln=$(g_line "$tag"); [ -n "$ln" ] || return 1
	g_run "$tag" && return 0
	rb=$(rec_base); [ -n "$rb" ] || { loge "grabacion $tag: no hay disco USB montado"; return 1; }
	"$FFMPEG" -version >/dev/null 2>&1 || { loge "grabacion $tag: falta ffmpeg o esta roto (instalalo en el panel)"; return 1; }
	url=$(echo "$ln" | cut -d'|' -f2); seg=$(num "$(echo "$ln" | cut -d'|' -f3)" 600)
	mode=$(echo "$ln" | cut -d'|' -f6); [ -n "$mode" ] || mode=cont
	dir="$rb/$tag"; mkdir -p "$dir"; chmod 755 "$rb" "$dir" 2>/dev/null
	if [ "$mode" = mov ]; then
		nohup "$YO" motionloop "$tag" >/dev/null 2>>"$dir/ffmpeg.log" &
		echo $! > "$(g_pid "$tag")"; log "grab start $tag (movimiento)"
	else
		nohup "$FFMPEG" -nostdin -loglevel error -rtsp_transport tcp -i "$url" \
			-c:v copy -c:a aac -f segment -segment_time "$seg" -segment_format matroska -reset_timestamps 1 -strftime 1 \
			"$dir/${tag}_%Y%m%d_%H%M%S.mkv" >/dev/null 2>"$dir/ffmpeg.log" &
		echo $! > "$(g_pid "$tag")"; log "grab start $tag (continua)"
	fi
}
# bucle de deteccion de movimiento: sondea 2s el RTSP; si hay cambio de escena > sens, graba un clip
grab_motion() {
	umask 022
	tag="$1"; ln=$(g_line "$tag"); [ -n "$ln" ] || return 1
	url=$(echo "$ln" | cut -d'|' -f2); sens=$(echo "$ln" | cut -d'|' -f7); [ -n "$sens" ] || sens=0.08
	clip=$(num "$(echo "$ln" | cut -d'|' -f8)" 30)
	aud=$(echo "$ln" | cut -d'|' -f9); asens=$(echo "$ln" | cut -d'|' -f10); [ -n "$asens" ] || asens=-32
	rb=$(rec_base); dir="$rb/$tag"; mkdir -p "$dir"; chmod 755 "$rb" "$dir" 2>/dev/null
	if [ "$aud" = 1 ]; then log "movimiento $tag: vigilando (video $sens + sonido ${asens}dB, clip ${clip}s)"
	else log "movimiento $tag: vigilando (sensibilidad $sens, clip ${clip}s)"; fi
	while :; do
		if [ "$aud" = 1 ]; then
			out=$("$FFMPEG" -nostdin -rtsp_transport tcp -i "$url" -t 2 -vf "select='gt(scene,$sens)',metadata=print" -af "astats=metadata=1:reset=1,ametadata=print:key=lavfi.astats.Overall.RMS_level" -map 0:v? -map 0:a? -f null - 2>&1)
		else
			out=$("$FFMPEG" -nostdin -rtsp_transport tcp -i "$url" -t 2 -an -vf "select='gt(scene,$sens)',metadata=print" -f null - 2>&1)
		fi
		trig=""; echo "$out" | grep -q "lavfi.scene_score" && trig=movimiento
		if [ -z "$trig" ] && [ "$aud" = 1 ]; then
			mx=$(echo "$out" | sed -n 's/.*RMS_level=\(-*[0-9.]*\).*/\1/p' | sort -n 2>/dev/null | tail -1)
			[ -n "$mx" ] && awk "BEGIN{exit !($mx > $asens)}" 2>/dev/null && trig=sonido
		fi
		if [ -n "$trig" ]; then
			ts=$(date +%Y%m%d_%H%M%S); log "$trig en $tag: grabo ${clip}s"
			"$FFMPEG" -nostdin -loglevel error -rtsp_transport tcp -i "$url" -t "$clip" -c:v copy -c:a aac -f matroska "$dir/${tag}_$ts.mkv" >/dev/null 2>>"$dir/ffmpeg.log"
		else
			case "$out" in
				*401*|*Unauthorized*)        logw "camara $tag: usuario/clave RTSP incorrectos";;
				*404*|*"Not Found"*)         logw "camara $tag: ruta RTSP incorrecta";;
				*"Connection refused"*|*"timed out"*|*"No route"*|*"Connection reset"*) logw "camara $tag: no responde (red/puerto)";;
				*"Invalid data received"*|*"Server returned 4"*|*"Server returned 5"*|*"method DESCRIBE failed"*) logw "camara $tag: error RTSP";;
			esac
			sleep 2
		fi
	done
}
grab_stop() {
	tag="$1"; p=$(cat "$(g_pid "$1")" 2>/dev/null)
	[ -n "$p" ] && kill "$p" 2>/dev/null
	pkill -f "panel-kasa.sh motionloop $tag" 2>/dev/null
	pkill -f "/panelkasa-rec/$tag/${tag}_" 2>/dev/null
	rm -f "$(g_pid "$1")"; log "grab stop $tag"
}
grab_prune() {
	tag="$1"; keep=$(num "$(g_line "$tag" | cut -d'|' -f4)" 7); rb=$(rec_base)
	[ -n "$rb" ] && [ "$keep" -gt 0 ] 2>/dev/null && find "$rb/$tag" \( -name "${tag}_*.mkv" -o -name "${tag}_*.mp4" \) -mtime +"$keep" -delete 2>/dev/null
}
grab_seton() { awk -F'|' -v t="$1" -v v="$2" 'BEGIN{OFS="|"} $1==t{$5=v} {print}' "$GRABF" > "$GRABF.t" 2>/dev/null && mv "$GRABF.t" "$GRABF"; chmod 600 "$GRABF" 2>/dev/null; }
grabcfg() {
	tag=$(printf '%s' "$1" | tr -c 'A-Za-z0-9_.-' '_'); url="$2"; seg="${3:-600}"; keep="${4:-7}"; mode="${5:-cont}"; sens="${6:-0.08}"; clip="${7:-30}"; aud="${8:-0}"; asens="${9:--32}"
	[ -n "$tag" ] && [ -n "$url" ] || { echo "Uso: panel-kasa grabcfg <nombre> <rtsp://usuario:clave@ip:554/stream1> [seg] [dias] [cont|mov] [sens] [clip] [aud 0|1] [asens dB]"; return 1; }
	on=0; old=$(g_line "$tag"); [ -n "$old" ] && on=$(echo "$old" | cut -d'|' -f5)
	# al editar: si la URL nueva no trae credenciales y la anterior si, conservar las de antes
	case "$url" in
		rtsp://*@*) ;;
		rtsp://*) oldcred=$(echo "$old" | cut -d'|' -f2 | sed -n 's#^rtsp://\([^@/]*@\).*#\1#p'); [ -n "$oldcred" ] && url="rtsp://$oldcred$(echo "$url" | sed 's#^rtsp://##')";;
	esac
	[ -f "$GRABF" ] && { grep -v "^$tag|" "$GRABF" > "$GRABF.t" 2>/dev/null; mv "$GRABF.t" "$GRABF"; }
	echo "$tag|$url|$seg|$keep|${on:-0}|$mode|$sens|$clip|$aud|$asens" >> "$GRABF"; chmod 600 "$GRABF"
	echo "Grabacion '$tag' configurada (modo $mode, $seg s/segmento, $keep dias, sonido=$aud). Iniciala en el panel o con: $YO grabon $tag"
}
grab_add_b64() {   # payload base64url = nombre|rtsp_url|seg|keep|modo|sens|clip (desde el panel web)
	b=$(echo "$1" | tr '_-' '/+'); case $(( ${#b} % 4 )) in 2) b="$b==";; 3) b="$b=";; esac
	dec=$("$OSSL" base64 -d -A 2>/dev/null <<EOF
$b
EOF
)
	[ -n "$dec" ] || { loge "alta de camara: datos ilegibles"; return 1; }
	nm=$(echo "$dec" | cut -d'|' -f1); url=$(echo "$dec" | cut -d'|' -f2)
	sg=$(echo "$dec" | cut -d'|' -f3); kp=$(echo "$dec" | cut -d'|' -f4)
	md=$(echo "$dec" | cut -d'|' -f5); sn=$(echo "$dec" | cut -d'|' -f6); cl=$(echo "$dec" | cut -d'|' -f7)
	ad=$(echo "$dec" | cut -d'|' -f8); as=$(echo "$dec" | cut -d'|' -f9)
	[ -n "$nm" ] && [ -n "$url" ] || return 1
	grabcfg "$nm" "$url" "${sg:-600}" "${kp:-7}" "${md:-cont}" "${sn:-0.08}" "${cl:-30}" "${ad:-0}" "${as:--32}" >/dev/null
}
grabon()  { [ -f "$GRABF" ] && grab_seton "$1" 1; grab_start "$1"; }
graboff() { [ -f "$GRABF" ] && grab_seton "$1" 0; grab_stop "$1"; }
grabdel() { graboff "$1"; grep -v "^$1|" "$GRABF" > "$GRABF.t" 2>/dev/null; mv "$GRABF.t" "$GRABF" 2>/dev/null; }
# analiza el ultimo segmento COMPLETO (no el que se esta grabando) y avisa si hubo un pico de sonido
grab_audscan() {
	tag="$1"; athr="${2:--32}"; rb=$(rec_base); dir="$rb/$tag"
	seg=$(ls -t "$dir/${tag}_"*.mkv 2>/dev/null | sed -n 2p); [ -n "$seg" ] || return 0
	mark="$dir/.audlast"; [ "$(cat "$mark" 2>/dev/null)" = "$seg" ] && return 0
	echo "$seg" > "$mark"
	mx=$("$FFMPEG" -nostdin -i "$seg" -vn -af volumedetect -f null - 2>&1 | sed -n 's/.*max_volume: *\(-*[0-9.]*\) dB.*/\1/p' | head -1)
	[ -n "$mx" ] && awk "BEGIN{exit !($mx > $athr)}" 2>/dev/null && logw "sonido fuerte en $tag (${mx} dB) en $(basename "$seg")"
}
grabwatch() {
	[ -f "$GRABF" ] || return 0
	while IFS='|' read -r tag url seg keep on mode sens clip aud asens; do
		[ -n "$tag" ] || continue
		[ "$on" = 1 ] || continue
		g_run "$tag" || grab_start "$tag"; grab_prune "$tag"
		[ "$mode" != mov ] && [ "$aud" = 1 ] && grab_audscan "$tag" "${asens:--32}"
	done < "$GRABF"
}

# ---------- recogida de datos ----------
datos() {
	ahora=$(date +%s); EU=$(eur)
	[ -f "$DEVF" ] || : > "$DEVF"
	AV=""; disp=""; idx=0; mes=$(date +%-m 2>/dev/null || date +%m); anio=$(date +%Y)
	while IFS= read -r ip; do
		[ -n "$ip" ] || { idx=$((idx+1)); continue; }
		si=$(k_sysinfo "$ip")
		if [ -z "$si" ]; then
			disp="$disp${disp:+,}{\"i\":$idx,\"ip\":\"$(esc "$ip")\",\"online\":0,\"alias\":\"$(esc "$ip")\"}"
			AV="$AV${AV:+|}aviso#Enchufe sin respuesta: $ip#No contesta en el puerto 9999#Comprueba que esta encendido y en esta red."
			idx=$((idx+1)); continue
		fi
		alias=$(js "$si" alias); [ -n "$alias" ] || alias=$ip
		modelo=$(js "$si" model)
		on=$(jn "$si" relay_state); on=$(num "$on")
		feat=$(js "$si" feature)
		w=null; v=null; a=null; dia=null; tot=null; em=0
		case "$feat" in *ENE*)
			em=1
			er=$(k_emeter "$ip")
			pw=$(jn "$er" power_mw); [ -n "$pw" ] && w=$(awk "BEGIN{printf \"%.1f\",$pw/1000}") || { pw=$(jn "$er" power); [ -n "$pw" ] && w=$pw; }
			vm=$(jn "$er" voltage_mv); [ -n "$vm" ] && v=$(awk "BEGIN{printf \"%.1f\",$vm/1000}") || { vm=$(jn "$er" voltage); [ -n "$vm" ] && v=$vm; }
			cm=$(jn "$er" current_ma); [ -n "$cm" ] && a=$(awk "BEGIN{printf \"%.2f\",$cm/1000}") || { cm=$(jn "$er" current); [ -n "$cm" ] && a=$cm; }
			# consumo de hoy (get_daystat)
			ds=$(k_send "$ip" "{\"emeter\":{\"get_daystat\":{\"month\":$mes,\"year\":$anio}}}")
			hoy=$(date +%-d 2>/dev/null || date +%d)
			ewh=$(echo "$ds" | sed -n "s/.*\"day\":$hoy,[^}]*\"energy_wh\":\([0-9]*\).*/\1/p" | head -n1)
			[ -n "$ewh" ] && dia=$(awk "BEGIN{printf \"%.2f\",$ewh/1000}") || { ek=$(echo "$ds" | sed -n "s/.*\"day\":$hoy,[^}]*\"energy\":\([0-9.]*\).*/\1/p" | head -n1); [ -n "$ek" ] && dia=$ek; }
			# historico de potencia (csv ts,w) por dispositivo
			if [ "$w" != null ]; then
				echo "$ahora,$w" >> "$DIR/h$idx.csv"
				tail -n "$HISTMAX" "$DIR/h$idx.csv" > "$DIR/h$idx.tmp" 2>/dev/null && mv "$DIR/h$idx.tmp" "$DIR/h$idx.csv"
			fi
		esac
		disp="$disp${disp:+,}{\"i\":$idx,\"ip\":\"$(esc "$ip")\",\"online\":1,\"alias\":\"$(esc "$alias")\",\"modelo\":\"$(esc "$modelo")\",\"on\":$on,\"em\":$em,\"w\":${w:-null},\"v\":${v:-null},\"a\":${a:-null},\"dia\":${dia:-null},\"eur_dia\":$( [ "$dia" != null ] && awk "BEGIN{printf \"%.2f\",$dia*$EU}" || echo null )}"
		idx=$((idx+1))
	done < "$DEVF"

	# ---- dispositivos Tapo (SslAes: hub H200 + sensores, o enchufe Tapo) ----
	tapo_json=""; tcfg=0; [ -n "$(tconf TAPO_PASS)" ] && tcfg=1
	tidx=0
	if [ -f "$TAPOF" ]; then
	while IFS= read -r tip; do
		[ -n "$tip" ] || { tidx=$((tidx+1)); continue; }
		t_login "$tip"; lr=$?
		if [ $lr -ne 0 ]; then
			emsg=$(case $lr in 2) echo "credenciales Tapo incorrectas";; 3) echo "fallo de sesion";; *) [ -z "$(tconf TAPO_PASS)" ] && echo "faltan credenciales Tapo" || echo "sin respuesta";; esac)
			tapo_json="$tapo_json${tapo_json:+,}{\"i\":$tidx,\"ip\":\"$(esc "$tip")\",\"online\":0,\"alias\":\"$(esc "$tip")\",\"err\":\"$(esc "$emsg")\"}"
			logw "Tapo $tip: $emsg"
			[ $lr -eq 2 ] && AV="$AV${AV:+|}aviso#Tapo $tip: credenciales#El usuario o la clave Tapo no son correctos#Configuralos en el router (menu del addon, opcion Tapo)."
			tidx=$((tidx+1)); continue
		fi
		di=$(t_cmd '{"method":"get","device_info":{"name":["basic_info"]}}')
		alias=$(js "$di" device_alias); [ -n "$alias" ] || alias=$tip
		modelo=$(js "$di" device_model); dtype=$(js "$di" device_type)
		don=$(echo "$di" | sed -n 's/.*"device_on":\(true\|false\).*/\1/p' | head -n1)
		case "$don" in true) don=1;; false) don=0;; *) don=null;; esac
		eshub=0; case "$dtype" in *HUB*) eshub=1;; esac
		escam=0; case "$dtype" in *CAMERA*) escam=1;; esac
		hijos=""; priv=""; ledv=""; mdv=""
		if [ $eshub = 1 ]; then
			cl=$(t_cmd '{"method":"getChildDeviceList","params":{"childControl":{"start_index":0}}}')
			lista=$(echo "$cl" | sed -n 's/.*"child_device_list":\[\(.*\)\],"sum".*/\1/p')
			[ -z "$lista" ] && lista=$(echo "$cl" | sed -n 's/.*"child_device_list":\[\(.*\)\]}.*/\1/p')
			hijos=$(echo "$lista" | sed 's/},{/}\n{/g' | while IFS= read -r ch; do
				[ -n "$ch" ] || continue
				cn=$(js "$ch" nickname); cn=$(t_b64d "$cn"); [ -n "$cn" ] || cn=$(js "$ch" model)
				cm=$(js "$ch" model); cc=$(js "$ch" category); cs=$(js "$ch" status)
				ct=$(jn "$ch" current_temp); chu=$(jn "$ch" current_humidity); cb=$(jn "$ch" battery_percentage)
				clow=$(echo "$ch" | sed -n 's/.*"at_low_battery":\(true\|false\).*/\1/p' | head -n1); [ "$clow" = true ] && clow=1 || clow=0
				printf ',{"n":"%s","m":"%s","cat":"%s","st":"%s","bat":%s,"low":%s,"temp":%s,"hum":%s}' \
					"$(esc "$cn")" "$(esc "$cm")" "$(esc "$cc")" "$(esc "$cs")" "${cb:-null}" "$clow" "${ct:-null}" "${chu:-null}"
			done)
			hijos=$(printf '%s' "$hijos" | sed 's/^,//')
		elif [ $escam = 1 ]; then
			lm=$(t_cmd '{"method":"get","lens_mask":{"name":["lens_mask_info"]}}')
			priv=$(echo "$lm" | sed -n 's/.*"enabled":"\(on\|off\)".*/\1/p' | head -n1)
			lc=$(t_cmd '{"method":"get","led":{"name":["config"]}}')
			ledv=$(echo "$lc" | sed -n 's/.*"enabled":"\(on\|off\)".*/\1/p' | head -n1)
			mdd=$(t_cmd '{"method":"get","motion_detection":{"name":["motion_det"]}}')
			mdv=$(echo "$mdd" | sed -n 's/.*"enabled":"\(on\|off\)".*/\1/p' | head -n1)
		fi
		tapo_json="$tapo_json${tapo_json:+,}{\"i\":$tidx,\"ip\":\"$(esc "$tip")\",\"online\":1,\"alias\":\"$(esc "$alias")\",\"modelo\":\"$(esc "$modelo")\",\"tipo\":\"$(esc "$dtype")\",\"hub\":$eshub,\"cam\":$escam,\"on\":${don:-null},\"priv\":\"$(esc "$priv")\",\"led\":\"$(esc "$ledv")\",\"md\":\"$(esc "$mdv")\",\"hijos\":[$hijos]}"
		tidx=$((tidx+1))
	done < "$TAPOF"
	fi

	# historico combinado {"i":[[ts,w],...]}
	hist="{"; first=1
	for f in "$DIR"/h*.csv; do
		[ -f "$f" ] || continue
		n=$(basename "$f" .csv); n=${n#h}
		serie=$(awk -F, '{printf "%s[%s,%s]",(NR>1?",":""),$1,$2}' "$f")
		hist="$hist$( [ $first = 1 ] || echo , )\"$n\":[$serie]"; first=0
	done
	hist="$hist}"

	# programaciones y watchdogs
	prog_json=""; [ -f "$PROGF" ] && prog_json=$(awk -F'|' 'NF>=3{printf "%s{\"i\":%s,\"h\":\"%s\",\"acc\":\"%s\"}",(NR>1&&p?",":""),$1,$2,$3; p=1}' "$PROGF")
	wd_json="";   [ -f "$WDF" ]   && wd_json=$(awk -F'|' 'NF>=2{printf "%s{\"i\":%s,\"host\":\"%s\"}",(NR>1&&p?",":""),$1,$2; p=1}' "$WDF")

	an_json=$(printf '%s' "$AV" | awk -F'#' 'BEGIN{RS="|"} NF>=4{printf "%s{\"n\":\"%s\",\"t\":\"%s\",\"d\":\"%s\",\"a\":\"%s\"}",(c++?",":""),$1,$2,$3,$4}')

	# grabaciones RTSP->USB
	grab_json=""; usbfree=null; ffok=0; "$FFMPEG" -version >/dev/null 2>&1 && ffok=1
	recbase=$(rec_base); ub=$(usb_base)
	[ -n "$ub" ] && usbfree=$(df -k "$ub" 2>/dev/null | awk 'NR==2{printf "%.1f",$4/1048576}')
	gi=0
	if [ -f "$GRABF" ]; then
	while IFS='|' read -r gtag gurl gseg gkeep gon gmode gsens gclip gaud gasens; do
		[ -n "$gtag" ] || { gi=$((gi+1)); continue; }
		[ -n "$gmode" ] || gmode=cont; [ -n "$gsens" ] || gsens=0.08; [ -n "$gclip" ] || gclip=30; [ -n "$gaud" ] || gaud=0; [ -n "$gasens" ] || gasens=-32
		grun=0; g_run "$gtag" && grun=1; nseg=0; gsz=0; gult=""; gerr=""
		if [ -n "$recbase" ] && [ -d "$recbase/$gtag" ]; then
			nseg=$(ls "$recbase/$gtag/${gtag}_"*.mkv "$recbase/$gtag/${gtag}_"*.mp4 2>/dev/null | wc -l)
			gsz=$(du -sk "$recbase/$gtag" 2>/dev/null | awk '{printf "%.2f",$1/1048576}')
			gult=$(ls -t "$recbase/$gtag/${gtag}_"*.mkv "$recbase/$gtag/${gtag}_"*.mp4 2>/dev/null | head -1); gult=$(basename "$gult" 2>/dev/null)
		fi
		if [ "$grun" = 0 ] && [ "${gon:-0}" = 1 ]; then
			[ "$ffok" = 1 ] || gerr="falta ffmpeg (instálalo en el panel)"
			[ -z "$gerr" ] && [ -z "$recbase" ] && gerr="sin disco USB"
			[ -z "$gerr" ] && [ -f "$recbase/$gtag/ffmpeg.log" ] && gerr=$(tail -n1 "$recbase/$gtag/ffmpeg.log" 2>/dev/null | tr -d '\r' | sed 's/^\[[^]]*\] *//' | cut -c1-140)
		fi
		murl=$(echo "$gurl" | sed 's#://[^@]*@#://#')
		grab_json="$grab_json${grab_json:+,}{\"i\":$gi,\"tag\":\"$(esc "$gtag")\",\"url\":\"$(esc "$murl")\",\"on\":${gon:-0},\"run\":$grun,\"mode\":\"$(esc "$gmode")\",\"sens\":\"$(esc "$gsens")\",\"clip\":$(num "$gclip" 30),\"aud\":${gaud:-0},\"asens\":\"$(esc "$gasens")\",\"seg\":$(num "$gseg" 600),\"keep\":$(num "$gkeep" 7),\"nseg\":$(num "$nseg" 0),\"gb\":${gsz:-0},\"ultimo\":\"$(esc "$gult")\",\"err\":\"$(esc "$gerr")\"}"
		gi=$((gi+1))
	done < "$GRABF"
	fi

	# camaras descubiertas (candidatas a grabar)
	cams_json=""
	if [ -f "$CAMF" ]; then
	while IFS='|' read -r cip cname cbrand cpath csrv; do
		[ -n "$cip" ] || continue
		cams_json="$cams_json${cams_json:+,}{\"ip\":\"$(esc "$cip")\",\"name\":\"$(esc "$cname")\",\"brand\":\"$(esc "$cbrand")\",\"path\":\"$(esc "$cpath")\",\"server\":\"$(esc "$csrv")\"}"
	done < "$CAMF"
	fi

	# registro propio (ultimas lineas, mas nuevas primero)
	logs_json=""
	[ -f "$LOGF" ] && logs_json=$(tail -n 40 "$LOGF" | awk -F'|' '{m=$3; for(i=4;i<=NF;i++) m=m"|"$i; gsub(/\\/,"\\\\",m); gsub(/"/,"\\\"",m); ln="{\"t\":"$1",\"l\":\""$2"\",\"m\":\""m"\"}"; o=(o==""?ln:ln","o)} END{print o}')
	# avisos en vivo (configuracion y estado actual)
	avisos=""
	if [ -s "$TAPOF" ]; then
		[ "$tcfg" = 1 ] || avisos="$avisos${avisos:+,}{\"l\":\"w\",\"m\":\"Faltan las credenciales Tapo (menú → Credenciales Tapo)\"}"
		[ -x "$OSSL" ] || avisos="$avisos${avisos:+,}{\"l\":\"e\",\"m\":\"Falta openssl: el soporte Tapo no funciona\"}"
	fi
	if [ -s "$GRABF" ]; then
		[ "$ffok" = 1 ] || avisos="$avisos${avisos:+,}{\"l\":\"e\",\"m\":\"Falta ffmpeg: no se puede grabar\"}"
		[ -n "$recbase" ] || avisos="$avisos${avisos:+,}{\"l\":\"e\",\"m\":\"Sin disco USB montado: no se puede grabar\"}"
		while IFS='|' read -r _t _u _s _k _on; do [ "$_on" = 1 ] && { g_run "$_t" || avisos="$avisos${avisos:+,}{\"l\":\"w\",\"m\":\"Grabación '$(esc "$_t")' activada pero sin grabar\"}"; }; done < "$GRABF"
	fi

	publicar kasa.json <<-FIN
	{"v":"$VERSION","ts":$ahora,"eur":$EU,"tcfg":$tcfg,"ffmpeg":$ffok,"usbfree":${usbfree:-null},
	"disp":[$disp],
	"tapo":[$tapo_json],
	"grab":[$grab_json],
	"cams":[$cams_json],
	"avisos":[$avisos],
	"logs":[$logs_json],
	"prog":[$prog_json],
	"wd":[$wd_json],
	"an":[$an_json],
	"hist":$hist}
	FIN
}

# ---------- descubrimiento de camaras (barrido RTSP en el 554) ----------
# nmap suele NO ver camaras; un OPTIONS/DESCRIBE RTSP al 554 es fiable y no necesita login.
rtsp_opt()  { printf 'OPTIONS rtsp://%s:554 RTSP/1.0\r\nCSeq: 1\r\n\r\n' "$1" | nc -w 2 "$1" 554 2>/dev/null; }
rtsp_code() { printf 'DESCRIBE rtsp://%s:554%s RTSP/1.0\r\nCSeq: 1\r\n\r\n' "$1" "$2" | nc -w 2 "$1" 554 2>/dev/null | head -n1 | tr -d '\r' | awk '{print $2}'; }
rtsp_path() {
	for p in /videoMain /stream1 /h264Preview_01_main "/Streaming/Channels/101" "/cam/realmonitor?channel=1&subtype=0" /live/ch00_0 /11 /live.sdp /media/video1 /ch0_0.h264; do
		case "$(rtsp_code "$1" "$p")" in 200|401|403) echo "$p"; return;; esac
	done
}
cam_scan() {
	base=$(nv lan_ipaddr | sed 's/\.[0-9]*$//'); [ -n "$base" ] || base=192.168.1
	: > "$CAMF"; rm -rf "$TMP/cs"; mkdir -p "$TMP/cs"
	i=1
	while [ $i -le 254 ]; do
		cip="$base.$i"
		( r=$(rtsp_opt "$cip"); case "$r" in *RTSP/1.0*) echo "$r" | tr -d '\r' | awk 'tolower($0)~/^server:/{sub(/^[Ss]erver:[ ]*/,"");print;exit}' > "$TMP/cs/$cip";; esac ) &
		i=$((i+1)); [ $((i % 30)) -eq 0 ] && wait
	done
	wait
	cnum=0
	for F in "$TMP/cs"/*; do
		[ -f "$F" ] || continue
		cip=$(basename "$F"); srv=$(cat "$F" 2>/dev/null)
		cname=""
		for L in /var/lib/misc/dnsmasq.leases /tmp/dnsmasq.leases; do
			[ -f "$L" ] && { cname=$(awk -v ip="$cip" '$3==ip{print $4; exit}' "$L"); [ "$cname" = "*" ] && cname=""; [ -n "$cname" ] && break; }
		done
		cpath=$(rtsp_path "$cip")
		ls=$(echo "$srv $cname" | tr 'A-Z' 'a-z'); brand=onvif
		case "$cpath" in */Streaming/Channels/*) brand=hik;; */cam/realmonitor*) brand=dahua;; */h264Preview*) brand=reolink;; /stream1) brand=tapo;; /videoMain) brand=foscam;; esac
		case "$ls" in *foscam*) brand=foscam;; *reolink*) brand=reolink;; *hikvision*) brand=hik;; *dahua*) brand=dahua;; *amcrest*) brand=amcrest;; *tapo*) brand=tapo;; esac
		echo "$cip|$cname|$brand|${cpath:-/}|$srv" >> "$CAMF"; cnum=$((cnum+1)); log "camara $cip ($brand${srv:+, $srv})"
	done
	rm -rf "$TMP/cs"; echo "$cnum"
}
buscarcam() {
	cn=$(cam_scan)
	publicar accion.json <<-FIN
	{"ts":$(date +%s),"ok":1,"msg":"Busqueda de camaras: $cn encontrada(s)."}
	FIN
	datos
}

# ---------- descubrimiento ----------
descubrir() {
	red=$(ip -4 route show dev br0 2>/dev/null | awk '/\/24/{print $1; exit}')
	[ -z "$red" ] && red="$(nv lan_ipaddr | sed 's/\.[0-9]*$/.0/')/24"
	: > "$TMP/found"
	if which nmap >/dev/null 2>&1; then
		nmap -p 9999 --open -n "$red" 2>/dev/null | awk '/report for/{ip=$NF; gsub(/[()]/,"",ip)} /9999.*open/{print ip}' >> "$TMP/found"
	fi
	# tambien por los leases DHCP con nombre tipico de Kasa (HS1xx, KP1xx, plug, kasa, tapo)
	for L in /var/lib/misc/dnsmasq.leases /tmp/dnsmasq.leases; do
		[ -f "$L" ] && awk 'tolower($4) ~ /hs1|kp1|kp2|kp3|plug|kasa|tapo|hs110|hs100/{print $3}' "$L" >> "$TMP/found"
	done
	sort -u "$TMP/found" 2>/dev/null -o "$TMP/found"
	nuevos=0
	while read -r ip; do
		[ -n "$ip" ] || continue
		grep -qxF "$ip" "$DEVF" 2>/dev/null && continue
		# confirma que es Kasa
		[ -n "$(k_sysinfo "$ip")" ] && { echo "$ip" >> "$DEVF"; nuevos=$((nuevos+1)); log "descubierto $ip"; }
	done < "$TMP/found"

	# --- Tapo (firmware camara/hub, HTTPS 443) ---
	[ -f "$TAPOF" ] || : > "$TAPOF"
	: > "$TMP/tfound"
	if which nmap >/dev/null 2>&1; then
		nmap -p 443 --open -n "$red" 2>/dev/null | awk '/report for/{ip=$NF; gsub(/[()]/,"",ip)} /443.*open/{print ip}' >> "$TMP/tfound"
	fi
	for L in /var/lib/misc/dnsmasq.leases /tmp/dnsmasq.leases; do
		[ -f "$L" ] && awk 'tolower($4) ~ /tapo|hub|sensor|^h[12]0|^t[13][0-9][05]|^p1[01]|^l[59][0-9]|^c[1-9][0-9][0-9]/{print $3}' "$L" >> "$TMP/tfound"
	done
	sort -u "$TMP/tfound" 2>/dev/null -o "$TMP/tfound"
	tnuevos=0
	while read -r ip; do
		[ -n "$ip" ] || continue
		grep -qxF "$ip" "$TAPOF" 2>/dev/null && continue
		grep -qxF "$ip" "$DEVF" 2>/dev/null && continue
		pr=$(t_post "$ip" '{"method":"login","params":{"cnonce":"0000000000000000","encrypt_type":"3","username":"admin"}}' 4)
		case "$pr" in *device_confirm*|*-60502*|*-40413*) echo "$ip" >> "$TAPOF"; tnuevos=$((tnuevos+1)); log "tapo descubierto $ip";; esac
	done < "$TMP/tfound"

	publicar accion.json <<-FIN
	{"ts":$(date +%s),"ok":1,"msg":"Descubrimiento: $nuevos enchufe(s) Kasa y $tnuevos Tapo nuevo(s). Las camaras: boton «Buscar camaras»."}
	FIN
	datos
}

# anade/quita dispositivos, horarios y watchdogs
dev_add() { echo "$1" | grep -qE '^([0-9]{1,3}\.){3}[0-9]{1,3}$' || return; grep -qxF "$1" "$DEVF" 2>/dev/null || echo "$1" >> "$DEVF"; }
dev_del() { sed -i "$(( $1 + 1 ))d" "$DEVF" 2>/dev/null; for s in csv; do rm -f "$DIR/h$1.$s"; done; }
tapo_add() { echo "$1" | grep -qE '^([0-9]{1,3}\.){3}[0-9]{1,3}$' || return; [ -f "$TAPOF" ] || : > "$TAPOF"; grep -qxF "$1" "$TAPOF" 2>/dev/null || echo "$1" >> "$TAPOF"; }
tapo_del() { sed -i "$(( $1 + 1 ))d" "$TAPOF" 2>/dev/null; }
prog_add() { cid="P$(date +%s)$$"; echo "$1|$2|$3|$cid" >> "$PROGF"; h=$(echo "$2"|cut -c1-2); m=$(echo "$2"|cut -c3-4); cru a "kasa$cid" "$m $h * * * $YO set $1 $3"; }
prog_del() { line=$(sed -n "$(( $1 + 1 ))p" "$PROGF"); cid=$(echo "$line"|cut -d'|' -f4); [ -n "$cid" ] && cru d "kasa$cid"; sed -i "$(( $1 + 1 ))d" "$PROGF" 2>/dev/null; }
wd_add() { echo "$2" | grep -qE '^([0-9]{1,3}\.){3}[0-9]{1,3}$' || return; echo "$1|$2" >> "$WDF"; cru l | grep -q '#kasawd#' || cru a kasawd "*/2 * * * * $YO wdcheck"; }
wd_del() { sed -i "$(( $1 + 1 ))d" "$WDF" 2>/dev/null; [ -s "$WDF" ] || cru d kasawd; }

# traduce el nombre del evento web en una accion (los parametros van en el propio nombre)
evento_web() {
	ev=${1#${ID}_}
	case "$ev" in
		datos) datos;;
		discover) descubrir;;
		buscar) buscar;;
		actualizar) actualizar;;
		on_*)    cli_set "${ev#on_}" on; datos;;
		off_*)   cli_set "${ev#off_}" off; datos;;
		cycle_*) cli_cycle "${ev#cycle_}" 5; datos;;
		ton_*)   t_cli_set "${ev#ton_}" on; datos;;
		toff_*)  t_cli_set "${ev#toff_}" off; datos;;
		tadd_*)  tapo_add "$(echo "${ev#tadd_}" | tr '_' '.')"; datos;;
		tdel_*)  tapo_del "${ev#tdel_}"; datos;;
		tprivon_*)  t_cam_set "${ev#tprivon_}" priv on; datos;;
		tprivoff_*) t_cam_set "${ev#tprivoff_}" priv off; datos;;
		tledon_*)   t_cam_set "${ev#tledon_}" led on; datos;;
		tledoff_*)  t_cam_set "${ev#tledoff_}" led off; datos;;
		tmdon_*)    t_cam_set "${ev#tmdon_}" md on; datos;;
		tmdoff_*)   t_cam_set "${ev#tmdoff_}" md off; datos;;
		tpu_*)      t_cam_set "${ev#tpu_}" ptz up; datos;;
		tpd_*)      t_cam_set "${ev#tpd_}" ptz down; datos;;
		tpl_*)      t_cam_set "${ev#tpl_}" ptz left; datos;;
		tpr_*)      t_cam_set "${ev#tpr_}" ptz right; datos;;
		grabadd_*)  grab_add_b64 "${ev#grabadd_}"; datos;;
		grabon_*)   gt=$(g_tagat "${ev#grabon_}"); [ -n "$gt" ] && grabon "$gt"; datos;;
		graboff_*)  gt=$(g_tagat "${ev#graboff_}"); [ -n "$gt" ] && graboff "$gt"; datos;;
		grabdel_*)  gt=$(g_tagat "${ev#grabdel_}"); [ -n "$gt" ] && grabdel "$gt"; datos;;
		grabffmpeg) opkg install ffmpeg >/dev/null 2>&1; datos;;
		buscarcam)  buscarcam;;
		loglimpiar) : > "$LOGF"; log "registro limpiado"; datos;;
		add_*)   dev_add "$(echo "${ev#add_}" | tr '_' '.')"; datos;;
		del_*)   dev_del "${ev#del_}"; datos;;
		eur_*)   conf_set EUR "$(echo "${ev#eur_}" | tr '_' '.')"; datos;;
		prog_*)  set -- $(echo "${ev#prog_}" | tr '_' ' '); prog_add "$1" "$2" "$3"; datos;;
		progdel_*) prog_del "${ev#progdel_}"; datos;;
		wd_*)    rest=${ev#wd_}; i=${rest%%_*}; host=$(echo "${rest#*_}" | tr '_' '.'); wd_add "$i" "$host"; datos;;
		wddel_*) wd_del "${ev#wddel_}"; datos;;
	esac
}

# ---------- integracion web Merlin (identico patron al resto del hub) ----------
borrar_paginas() { for f in /www/user/user*.asp; do [ -f "$f" ] && grep -q "$ID-pagina" "$f" && rm -f "$f" "${f%.asp}.title"; done; }
quitar_menu() { [ -f /tmp/menuTree.js ] || return 0; umount "$MENU" 2>/dev/null; sed -i "/tabName: \"$PESTANA\"/d" /tmp/menuTree.js; mount -o bind /tmp/menuTree.js "$MENU"; }
montar() {
	n=0; while ! mkdir /tmp/panelmenu.lock 2>/dev/null; do n=$((n + 1)); [ $n -ge 10 ] && break; sleep 1; done
	mkdir -p "$WEBDIR"; chmod 755 "$WEBDIR"; borrar_paginas
	. /usr/sbin/helper.sh
	am_get_webui_page "$DIR/$PAGINA"
	if [ "$am_webui_page" = none ]; then rmdir /tmp/panelmenu.lock; echo "No quedan huecos para paginas de addons."; return 1; fi
	cp "$DIR/$PAGINA" "/www/user/$am_webui_page"; chmod 644 "/www/user/$am_webui_page"
	echo "$PESTANA" > "/www/user/${am_webui_page%.asp}.title"
	cp "$DIR/comun.js" "$WEBDIR/comun.js"; chmod 644 "$WEBDIR/comun.js"
	[ -f /tmp/menuTree.js ] || cp "$MENU" /tmp/menuTree.js
	umount "$MENU" 2>/dev/null
	sed -i "/tabName: \"$PESTANA\"/d" /tmp/menuTree.js
	linea="{url: \"$am_webui_page\", tabName: \"$PESTANA\"},"
	awk -v l="$linea" '{ if(!h && a && /url: "NULL"|Help & Support/){print l; h=1} print } /index: "menu_Addons"/{a=1}' /tmp/menuTree.js > "$TMP/menu"
	grep -qF "$linea" "$TMP/menu" || awk -v l="$linea" '{print} !h && /Tools_OtherSettings\.asp/{print l; h=1}' /tmp/menuTree.js > "$TMP/menu"
	if grep -qF "$linea" "$TMP/menu"; then cat "$TMP/menu" > /tmp/menuTree.js; else echo "No he encontrado donde anadir la pestana."; fi
	rm -f "$TMP/menu"; chmod 644 /tmp/menuTree.js
	mount -o bind /tmp/menuTree.js "$MENU"
	rmdir /tmp/panelmenu.lock 2>/dev/null
}
ganchos() {
	mkdir -p /jffs/scripts
	for g in "services-start|$YO arranque &" "service-event|case \"\$2\" in ${ID}_*) $YO evento \"\$2\" & ;; esac"; do
		f=/jffs/scripts/${g%%|*}
		[ -f "$f" ] || echo '#!/bin/sh' > "$f"
		sed -i "/# $ID\$/d" "$f"
		[ -n "$(tail -c 1 "$f")" ] && echo >> "$f"
		echo "${g#*|} # $ID" >> "$f"; chmod 755 "$f"
	done
}
en_amtm() {
	[ -d "${AMTM%/*}" ] || { echo "Abre amtm una vez y anadelo con la opcion p: $YO"; return; }
	grep -qxF "$YO" "$AMTM" 2>/dev/null && return
	[ -s "$AMTM" ] && [ -n "$(tail -c 1 "$AMTM")" ] && echo >> "$AMTM"
	echo "$YO" >> "$AMTM"; echo "Anadido a amtm: aparece en su menu como p1, p2..."
}
instalar() {
	nvram get rc_support | grep -q am_addons || { echo "Este firmware no admite addons web."; exit 1; }
	[ "$(nv jffs2_scripts)" = 1 ] || { nvram set jffs2_scripts=1; nvram commit; echo "He activado los scripts JFFS."; }
	[ -x /usr/bin/nc ] || which nc >/dev/null 2>&1 || opkg install netcat >/dev/null 2>&1
	[ -f "$CONF" ] || echo "EUR=0.15" > "$CONF"
	[ -f "$TAPOF" ] || : > "$TAPOF"
	[ -f "$GRABF" ] || : > "$GRABF"
	[ -f "$CAMF" ] || : > "$CAMF"
	[ -x "$OSSL" ] || which openssl >/dev/null 2>&1 || echo "Aviso: no encuentro openssl; el soporte Tapo lo necesita (en estos routers suele estar en /usr/sbin)."
	chmod 700 "$YO"; ganchos; arranque
	mkdir -p /opt/bin 2>/dev/null && ln -sf "$YO" /opt/bin/panel-kasa 2>/dev/null
	echo "Busco enchufes en la red..."; descubrir >/dev/null 2>&1
	echo "Primera lectura..."; datos
	echo "Instalado. Abre la web del router: Administracion (o Addons) > $PESTANA."
	echo "Para Tapo (hub H200, sensores, enchufes) pon tus credenciales: opcion 3 del menu, o  $YO tapocred admin <clave_de_tu_cuenta_Tapo>"
	[ -x "$FFMPEG" ] || which ffmpeg >/dev/null 2>&1 || echo "Para grabar camaras Tapo a USB hace falta ffmpeg: instalalo desde el panel (seccion Grabacion) o con  opkg install ffmpeg"
	en_amtm
}
arranque() { montar; cru l | grep -q "#$ID#" || cru a "$ID" "*/2 * * * * $YO cron"; [ -s "$WDF" ] && { cru l | grep -q '#kasawd#' || cru a kasawd "*/2 * * * * $YO wdcheck"; }; :; }
actualizar() { echo "Descargando..."; curl -fsSL --retry 2 "$REPO/instalar.sh" -o /tmp/$ID.sh && exec sh /tmp/$ID.sh; echo "No se ha podido descargar."; }
vernuevo() { [ "$1" = "$2" ] && return 1; _h=$(printf '%s\n%s\n' "${1#v}" "${2#v}" | sort -t. -k1,1n -k2,2n -k3,3n 2>/dev/null | tail -n1); [ "$_h" = "${2#v}" ]; }
buscar() {
	rv=$(curl -fsSL --retry 2 "$REPO/panel-kasa.sh" 2>/dev/null | grep -m1 '^VERSION=' | sed 's/^VERSION=//; s/"//g')
	hay=0; [ -n "$rv" ] && vernuevo "$VERSION" "$rv" && hay=1
	publicar buscar.json <<-FIN
	{"ts":$(date +%s),"local":"$(esc "$VERSION")","remoto":"$(esc "$rv")","hay":$hay}
	FIN
}
tapocred() {
	u="${1:-admin}"; p="$2"
	[ -n "$p" ] || { echo "Uso: panel-kasa tapocred <usuario> <clave>"; return 1; }
	conf_set TAPO_USER "$u"; conf_set TAPO_PASS "$p"
	echo "Credenciales Tapo guardadas (usuario: $u). Clave protegida en $CONF (600)."
}
menu_tapocred() {
	echo "Credenciales de tu cuenta Tapo (se guardan solo en este router, archivo protegido)."
	echo "El usuario local suele ser 'admin'; la clave es la de tu cuenta Tapo."
	printf 'Usuario [admin]: '; read -r tu; [ -z "$tu" ] && tu=admin
	printf 'Clave: '; read -r tp
	[ -n "$tp" ] && tapocred "$tu" "$tp" || echo "Sin cambios."
}
desinstalar() {
	cru d "$ID"; cru d kasawd
	[ -f "$GRABF" ] && while IFS='|' read -r gt gr; do [ -n "$gt" ] && grab_stop "$gt"; done < "$GRABF"
	[ -f "$PROGF" ] && while IFS='|' read -r i h a cid; do [ -n "$cid" ] && cru d "kasa$cid"; done < "$PROGF"
	quitar_menu; borrar_paginas
	for f in services-start service-event; do [ -f /jffs/scripts/$f ] && sed -i "/# $ID\$/d" /jffs/scripts/$f; done
	[ -f "$AMTM" ] && sed -i "\\#^$YO\$#d" "$AMTM"
	rm -f "/opt/bin/panel-kasa"; rm -rf "$WEBDIR" "$TMP" "$DIR"
	echo "Desinstalado."
}
cron() { grep -q "\"$PESTANA\"" "$MENU" 2>/dev/null || montar; datos; grabwatch; :; }
confirma() { printf '%s [s/N]: ' "$1"; read -r r; case "$r" in [sS]*) return 0;; esac; return 1; }
pausa() { printf '\nPulsa Intro para seguir '; read -r _; }
menu() {
	while :; do
		printf '\n== %s %s ==\n 1. Ver estado\n 2. Descubrir enchufes y Tapo\n 3. Credenciales Tapo\n 4. Actualizar\n 5. Desinstalar\n e. Salir\nOpcion: ' "$NOMBRE" "$VERSION"
		read -r o || return 0
		case "$o" in 1) datos; cat "$WEBDIR/kasa.json" 2>/dev/null; pausa;; 2) descubrir; pausa;; 3) menu_tapocred; pausa;; 4) actualizar; pausa;;
			5) confirma "Desinstalar $NOMBRE?" && { desinstalar; return; };; [eE]) return;; esac
	done
}

case "$1" in
	'') menu;; instalar) instalar;; desinstalar) desinstalar;; actualizar) actualizar;; arranque) arranque;;
	cron) cron;; datos) datos;; evento) evento_web "$2";;
	set) cli_set "$2" "$3";; cycle) cli_cycle "$2" "$3";; wdcheck) wdcheck;; descubrir|discover) descubrir;;
	tset) t_cli_set "$2" "$3";; tapocred) tapocred "$2" "$3";;
	grabcfg) grabcfg "$2" "$3" "$4" "$5" "$6" "$7" "$8" "$9" "${10}";; grabon) grabon "$2";; graboff) graboff "$2";; grabdel) grabdel "$2";; grabwatch) grabwatch;; motionloop) grab_motion "$2";;
	grablist) [ -f "$GRABF" ] && sed 's/|/   /g' "$GRABF" || echo "(sin grabaciones)";;
	buscarcam) buscarcam;; camlist) [ -f "$CAMF" ] && sed 's/|/   /g' "$CAMF" || echo "(sin camaras)";;
	verlog) [ -f "$LOGF" ] && cat "$LOGF" || echo "(registro vacio)";; loglimpiar) : > "$LOGF"; echo "Registro limpiado.";;
	grabffmpeg) echo "Instalando ffmpeg..."; opkg install ffmpeg;;
	*) echo "$NOMBRE $VERSION"; echo "Uso: panel-kasa [datos|descubrir|set <i> on|off|cycle <i>|tset <i> on|off|tapocred <u> <clave>|grabcfg <nombre> <rtsp_url> [seg] [dias]|grabon|graboff|grabdel|grablist|actualizar|desinstalar]";;
esac
