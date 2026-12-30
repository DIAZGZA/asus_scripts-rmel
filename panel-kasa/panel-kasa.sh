#!/bin/sh
# Panel Kasa - control y consumo de enchufes TP-Link Kasa desde el router (Asuswrt-Merlin)
# Habla el protocolo local de Kasa (TCP 9999, XOR autokey) sin depender de la nube.
# Sin argumentos abre el menu (tambien desde amtm).
VERSION="0.1.1"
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
CONF=$DIR/kasa.conf    # EUR=...
HISTMAX=500
umask 077
mkdir -p "$TMP" "$DIR"

log() { logger -t "$ID" "$*"; }
nv() { nvram get "$1" 2>/dev/null; }
num() { case "$1" in ''|*[!0-9]*) echo "${2:-0}";; *) echo "$1";; esac; }
esc() { printf '%s' "$1" | tr '\n\t\r' '   ' | tr -d '\000-\037' | sed 's/\\/\\\\/g; s/"/\\"/g; s/</\\u003c/g'; }
publicar() { mkdir -p "$WEBDIR"; cat > "$WEBDIR/.$1" && mv "$WEBDIR/.$1" "$WEBDIR/$1"; }
eur() { e=$(grep -m1 '^EUR=' "$CONF" 2>/dev/null | sed 's/^EUR=//'); case "$e" in ''|*[!0-9.]*) echo "0.15";; *) echo "$e";; esac; }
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

	publicar kasa.json <<-FIN
	{"v":"$VERSION","ts":$ahora,"eur":$EU,
	"disp":[$disp],
	"prog":[$prog_json],
	"wd":[$wd_json],
	"an":[$an_json],
	"hist":$hist}
	FIN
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
	publicar accion.json <<-FIN
	{"ts":$(date +%s),"ok":1,"msg":"Descubrimiento: $nuevos enchufe(s) nuevo(s)."}
	FIN
	datos
}

# anade/quita dispositivos, horarios y watchdogs
dev_add() { echo "$1" | grep -qE '^([0-9]{1,3}\.){3}[0-9]{1,3}$' || return; grep -qxF "$1" "$DEVF" 2>/dev/null || echo "$1" >> "$DEVF"; }
dev_del() { sed -i "$(( $1 + 1 ))d" "$DEVF" 2>/dev/null; for s in csv; do rm -f "$DIR/h$1.$s"; done; }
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
		add_*)   dev_add "$(echo "${ev#add_}" | tr '_' '.')"; datos;;
		del_*)   dev_del "${ev#del_}"; datos;;
		eur_*)   mkdir -p "$DIR"; echo "EUR=$(echo "${ev#eur_}" | tr '_' '.')" > "$CONF"; datos;;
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
	chmod 700 "$YO"; ganchos; arranque
	mkdir -p /opt/bin 2>/dev/null && ln -sf "$YO" /opt/bin/panel-kasa 2>/dev/null
	echo "Busco enchufes en la red..."; descubrir >/dev/null 2>&1
	echo "Primera lectura..."; datos
	echo "Instalado. Abre la web del router: Administracion (o Addons) > $PESTANA."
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
desinstalar() {
	cru d "$ID"; cru d kasawd
	[ -f "$PROGF" ] && while IFS='|' read -r i h a cid; do [ -n "$cid" ] && cru d "kasa$cid"; done < "$PROGF"
	quitar_menu; borrar_paginas
	for f in services-start service-event; do [ -f /jffs/scripts/$f ] && sed -i "/# $ID\$/d" /jffs/scripts/$f; done
	[ -f "$AMTM" ] && sed -i "\\#^$YO\$#d" "$AMTM"
	rm -f "/opt/bin/panel-kasa"; rm -rf "$WEBDIR" "$TMP" "$DIR"
	echo "Desinstalado."
}
cron() { grep -q "\"$PESTANA\"" "$MENU" 2>/dev/null || montar; datos; :; }
confirma() { printf '%s [s/N]: ' "$1"; read -r r; case "$r" in [sS]*) return 0;; esac; return 1; }
pausa() { printf '\nPulsa Intro para seguir '; read -r _; }
menu() {
	while :; do
		printf '\n== %s %s ==\n 1. Ver estado\n 2. Descubrir enchufes\n 3. Actualizar\n 4. Desinstalar\n e. Salir\nOpcion: ' "$NOMBRE" "$VERSION"
		read -r o || return 0
		case "$o" in 1) datos; cat "$WEBDIR/kasa.json" 2>/dev/null; pausa;; 2) descubrir; pausa;; 3) actualizar; pausa;;
			4) confirma "Desinstalar $NOMBRE?" && { desinstalar; return; };; [eE]) return;; esac
	done
}

case "$1" in
	'') menu;; instalar) instalar;; desinstalar) desinstalar;; actualizar) actualizar;; arranque) arranque;;
	cron) cron;; datos) datos;; evento) evento_web "$2";;
	set) cli_set "$2" "$3";; cycle) cli_cycle "$2" "$3";; wdcheck) wdcheck;; descubrir|discover) descubrir;;
	*) echo "$NOMBRE $VERSION"; echo "Uso: panel-kasa [datos|descubrir|set <i> on|off|cycle <i>|actualizar|desinstalar]";;
esac
