#!/bin/sh
# Panel Servicios - estado de cron, watchdogs, addons, puertos UI y scripts de evento
# Addon para Asuswrt-Merlin. Sin argumentos abre el menu (tambien desde amtm).
VERSION="0.3.0"
NOMBRE="Panel Servicios"
REPO=https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/panel-servicios
export PATH=/sbin:/bin:/usr/sbin:/usr/bin:/opt/sbin:/opt/bin:$PATH
ID=panelservicios
DIR=/jffs/addons/$ID
TMP=/tmp/$ID
WEBDIR=/www/user/$ID
YO=$DIR/panel-servicios.sh
PAGINA=servicios.asp
PESTANA="Servicios"
MENU=/www/require/modules/menuTree.js
AMTM=/jffs/addons/amtm/personalscript.conf
umask 077
mkdir -p "$TMP"

# ---------- utilidades ----------
log() { logger -t "$ID" "$*"; }
nv() { nvram get "$1" 2>/dev/null; }
num() { case "$1" in ''|*[!0-9]*) echo "${2:-0}";; *) echo "$1";; esac; }
# localiza el ejecutable de un proceso y de donde viene
bin_de() { for _d in /opt/sbin /opt/bin /usr/sbin /usr/bin /sbin /bin /jffs/scripts; do [ -x "$_d/$1" ] && { echo "$_d/$1"; return; }; done; which "$1" 2>/dev/null; }
via_de() { case "$1" in /opt/*|*/entware/*|/tmp/mnt/*) echo Entware;; /jffs/*) echo Addon;; "") echo "";; *) echo Firmware;; esac; }
# Escapa texto para JSON. "<" se escapa porque la web del router interpreta "<%".
esc() { printf '%s' "$1" | tr '\n\t\r' '   ' | tr -d '\000-\037' | sed 's/\\/\\\\/g; s/"/\\"/g; s/</\\u003c/g'; }
escf() { sed 's/\\/\\\\/g; s/"/\\"/g; s/</\\u003c/g'; }   # para ficheros/tuberias
bloquear() {
	_l=$TMP/lock.$1; _t=$(cut -d. -f1 /proc/uptime)
	if ! mkdir "$_l" 2>/dev/null; then
		_v=$(num "$(cat "$_l/t" 2>/dev/null)")
		[ $((_t - _v)) -lt 180 ] && return 1
	fi
	echo "$_t" > "$_l/t"
}
liberar() { rm -rf "$TMP/lock.$1"; }
publicar() { mkdir -p "$WEBDIR"; cat > "$WEBDIR/.$1" && mv "$WEBDIR/.$1" "$WEBDIR/$1"; }
aviso() { printf '%s|%s|%s|%s|%s\n' "$1" "$2" "$(echo "$3" | tr '|' '/')" "$(echo "$4" | tr '|' '/')" "$(echo "$5" | tr '|' '/')" >> "$AV"; }
avisos_json() {
	escf < "$1" 2>/dev/null |
	awk -F'|' 'NF>=5{printf "%s{\"id\":\"%s\",\"n\":\"%s\",\"t\":\"%s\",\"d\":\"%s\",\"a\":\"%s\"}", (c++?",":""),$1,$2,$3,$4,$5}'
}

# ---------- recogida de datos ----------
datos() {
	bloquear datos || return 0
	AV=$TMP/av; : > "$AV"
	ahora=$(date +%s); up=$(cut -d. -f1 /proc/uptime)
	mod=$(nv productid); fwv="$(nv firmver).$(nv buildno)_$(nv extendno)"
	js2=$(nv jffs2_scripts)

	# Entware / /opt montado
	ent=0; optmp=""
	if [ -d /opt/bin ] && [ -n "$(ls -A /opt/bin 2>/dev/null)" ]; then ent=1; optmp=$(df /opt 2>/dev/null | awk 'END{print $NF}'); fi

	# ----- CRON (cru l): "sched(5) cmd #comentario#" -----
	cru l 2>/dev/null > "$TMP/cron.raw"
	cron_json=$(escf < "$TMP/cron.raw" | awk '
		NF>=6{
			s=$1" "$2" "$3" "$4" "$5;
			r=$0; sub(/^([^ ]+[ ]+){5}/,"",r);
			c="";
			if(match(r,/#[^#]*#[ ]*$/)){ c=substr(r,RSTART+1,RLENGTH-2); sub(/[ ]*#[^#]*#[ ]*$/,"",c); sub(/[ ]*#[^#]*#[ ]*$/,"",r); }
			gsub(/[ ]+$/,"",r);
			printf "%s[\"%s\",\"%s\",\"%s\"]",(k++?",":""),s,r,c
		}')
	ncron=$(grep -c . "$TMP/cron.raw" 2>/dev/null); ncron=$(num "$ncron")

	# ----- WATCHDOGS: cualquier /jffs/scripts/*watchdog*.sh -----
	watch_json=""
	for w in /jffs/scripts/*watchdog*.sh; do
		[ -f "$w" ] || continue
		nm=$(basename "$w" .sh)
		x=0; [ -x "$w" ] && x=1
		cr=0; grep -qF "$w" "$TMP/cron.raw" && cr=1
		# log probable: /jffs/<nombre>.log
		lg="/jffs/$nm.log"; edad=null; ult=""
		if [ -f "$lg" ]; then
			m=$(date -r "$lg" +%s 2>/dev/null); [ -n "$m" ] && edad=$((ahora - m))
			ult=$(tail -n 1 "$lg" 2>/dev/null)
		fi
		watch_json="$watch_json${watch_json:+,}{\"n\":\"$(esc "$nm")\",\"x\":$x,\"cron\":$cr,\"edad\":$edad,\"ult\":\"$(esc "$ult")\"}"
		[ "$cr" = 0 ] && aviso "wd_$nm" aviso "Watchdog sin cron: $nm" "El script existe pero no esta programado en cron" "Revisa su instalacion (cru a ...) o reinstala el addon que lo pone."
		[ "$x" = 0 ] && aviso "wx_$nm" aviso "Watchdog sin permiso de ejecucion: $nm" "$w no es ejecutable" "chmod 0755 $w"
	done

	# ----- ADDONS instalados en /jffs/addons -----
	addons_json=""
	for d in /jffs/addons/*/; do
		[ -d "$d" ] || continue
		nm=$(basename "$d"); case "$nm" in amtm) continue;; esac
		ver=$(grep -hoE 'VERSION=["'"'"']?v?[0-9][0-9.]*' "$d"*.sh 2>/dev/null | head -n1 | sed 's/.*=//; s/["'"'"']//g')
		[ -n "$ver" ] || ver="?"
		addons_json="$addons_json${addons_json:+,}[\"$(esc "$nm")\",\"$(esc "$ver")\"]"
	done

	# ----- PUERTOS EN ESCUCHA (UI y servicios) -----
	# netstat -lnp: proto, LocalAddr:Port, ..., PID/Programa
	puertos_json=$(netstat -lnp 2>/dev/null | awk '
		$1 ~ /^(tcp|udp)/ && ($6=="LISTEN" || $1 ~ /^udp/) {
			proto=$1; la=$4; pr="";
			for(i=NF;i>=1;i--) if($i ~ /\//){ pr=$i; break }
			sub(/^[0-9]+\//,"",pr);
			n=split(la,a,":"); port=a[n]; addr=la; sub(":"port"$","",addr);
			if(port=="" || port=="*") next;
			key=proto" "port; if(seen[key]++) next;
			gsub(/["\\]/,"",pr); gsub(/["\\]/,"",addr);
			printf "%s[\"%s\",\"%s\",\"%s\",\"%s\"]",(k++?",":""),proto,port,pr,addr
		}')

	# ----- SCRIPTS DE EVENTO de Merlin presentes -----
	scripts_json=""
	for s in services-start services-stop service-event service-event-end firewall-start nat-start init-start wan-start wan-event dnsmasq.postconf pre-mount post-mount unmount openvpn-event wgserver-start wgclient-start; do
		f=/jffs/scripts/$s; [ -f "$f" ] || continue
		x=0; [ -x "$f" ] && x=1
		ln=$(grep -cvE '^[[:space:]]*(#|$)' "$f" 2>/dev/null); ln=$(num "$ln")
		scripts_json="$scripts_json${scripts_json:+,}[\"$(esc "$s")\",$x,$ln]"
		[ "$x" = 0 ] && aviso "sx_$s" aviso "Script de evento sin permiso: $s" "$f no es ejecutable; Merlin no lo ejecutara" "chmod 0755 $f"
	done

	# ----- PROCESOS relevantes (estado, PIDs, ruta y origen) -----
	proc_json=""
	for p in caddy dnsmasq httpd dropbear openvpn nginx cloudflared tailscaled; do
		pids=$(pidof "$p" 2>/dev/null)
		[ -z "$pids" ] && pids=$(ps w 2>/dev/null | awk -v n="$p" '$0 ~ ("(/| )" n "( |$)"){print $1}' | grep -E '^[0-9]+$' | tr '\n' ' ')
		pids=$(echo $pids); cnt=0; for _q in $pids; do cnt=$((cnt + 1)); done
		if [ "$cnt" -gt 0 ]; then
			bin=$(readlink "/proc/${pids%% *}/exe" 2>/dev/null); [ -n "$bin" ] || bin=$(bin_de "$p"); st=activo
		else
			bin=$(bin_de "$p"); if [ -n "$bin" ]; then st=parado; else st=noinst; fi
		fi
		proc_json="$proc_json${proc_json:+,}{\"n\":\"$(esc "$p")\",\"st\":\"$st\",\"cnt\":$cnt,\"pids\":\"$(esc "$pids")\",\"bin\":\"$(esc "$bin")\",\"via\":\"$(esc "$(via_de "$bin")")\"}"
	done
	# wireguard por interfaz (modulo)
	wg=0; ip link 2>/dev/null | grep -q ': wg' && wg=1

	# ----- anomalias generales -----
	[ "$js2" = 1 ] || aviso js2 critico "Scripts JFFS desactivados" "Los scripts de /jffs/scripts NO se ejecutan" "Administracion > Sistema > Habilitar scripts JFFS: Si (nvram set jffs2_scripts=1)."

	publicar servicios.json <<-FIN
	{"v":"$VERSION","ts":$ahora,"modelo":"$(esc "$mod")","fw":"$(esc "$fwv")","up":$up,
	"sys":{"js2":$(num "$js2" 0),"ent":$ent,"opt":"$(esc "$optmp")","wg":$wg,"ncron":$ncron},
	"an":[$(avisos_json "$AV")],
	"cron":[$cron_json],
	"watch":[$watch_json],
	"addons":[$addons_json],
	"puertos":[$puertos_json],
	"scripts":[$scripts_json],
	"proc":[$proc_json]}
	FIN
	liberar datos
}

# ---------- integracion en la web de Merlin ----------
borrar_paginas() { for f in /www/user/user*.asp; do [ -f "$f" ] && grep -q "$ID-pagina" "$f" && rm -f "$f" "${f%.asp}.title"; done; }
quitar_menu() {
	[ -f /tmp/menuTree.js ] || return 0
	umount "$MENU" 2>/dev/null
	sed -i "/tabName: \"$PESTANA\"/d" /tmp/menuTree.js
	mount -o bind /tmp/menuTree.js "$MENU"
}
montar() {
	n=0; while ! mkdir /tmp/panelmenu.lock 2>/dev/null; do n=$((n + 1)); [ $n -ge 10 ] && break; sleep 1; done
	mkdir -p "$WEBDIR"; chmod 755 "$WEBDIR"; borrar_paginas
	. /usr/sbin/helper.sh
	am_get_webui_page "$DIR/$PAGINA"
	if [ "$am_webui_page" = none ]; then rmdir /tmp/panelmenu.lock; log "No quedan huecos para paginas"; echo "No quedan huecos para paginas de addons."; return 1; fi
	cp "$DIR/$PAGINA" "/www/user/$am_webui_page"; chmod 644 "/www/user/$am_webui_page"
	echo "$PESTANA" > "/www/user/${am_webui_page%.asp}.title"
	cp "$DIR/comun.js" "$WEBDIR/comun.js"; chmod 644 "$WEBDIR/comun.js"
	[ -f /tmp/menuTree.js ] || cp "$MENU" /tmp/menuTree.js
	umount "$MENU" 2>/dev/null
	sed -i "/tabName: \"$PESTANA\"/d" /tmp/menuTree.js
	linea="{url: \"$am_webui_page\", tabName: \"$PESTANA\"},"
	awk -v l="$linea" '{ if(!h && a && /url: "NULL"|Help & Support/){print l; h=1} print } /index: "menu_Addons"/{a=1}' /tmp/menuTree.js > "$TMP/menu"
	grep -qF "$linea" "$TMP/menu" || awk -v l="$linea" '{print} !h && /Tools_OtherSettings\.asp/{print l; h=1}' /tmp/menuTree.js > "$TMP/menu"
	if grep -qF "$linea" "$TMP/menu"; then cat "$TMP/menu" > /tmp/menuTree.js; else echo "No he encontrado donde anadir la pestana en el menu."; fi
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
	if [ "$(grep -c . "$AMTM" 2>/dev/null)" -ge 8 ] 2>/dev/null; then echo "amtm ya tiene 8 scripts personales: quita uno y anade $YO"; return; fi
	[ -s "$AMTM" ] && [ -n "$(tail -c 1 "$AMTM")" ] && echo >> "$AMTM"
	echo "$YO" >> "$AMTM"; echo "Anadido a amtm: aparece en su menu como p1, p2..."
}
instalar() {
	nvram get rc_support | grep -q am_addons || { echo "Este firmware no admite addons web."; exit 1; }
	[ "$(nv jffs2_scripts)" = 1 ] || { nvram set jffs2_scripts=1; nvram commit; echo "He activado los scripts JFFS (Administracion > Sistema)."; }
	chmod 700 "$YO"
	ganchos; arranque
	mkdir -p /opt/bin 2>/dev/null && ln -sf "$YO" /opt/bin/panel-servicios 2>/dev/null
	echo "Primera lectura..."; datos
	echo "Instalado. Abre la web del router: Administracion (o Addons) > $PESTANA."
	en_amtm
}
arranque() { montar; cru a "$ID" "*/2 * * * * $YO cron"; :; }
actualizar() {
	echo "Descargando..."
	curl -fsSL --retry 2 "$REPO/instalar.sh" -o /tmp/$ID.sh && exec sh /tmp/$ID.sh
	echo "No se ha podido descargar. Se queda la version actual."
}
# vernuevo LOCAL REMOTO -> 0 si REMOTO es mas nuevo que LOCAL
vernuevo() { [ "$1" = "$2" ] && return 1; _h=$(printf '%s\n%s\n' "${1#v}" "${2#v}" | sort -t. -k1,1n -k2,2n -k3,3n 2>/dev/null | tail -n1); [ "$_h" = "${2#v}" ]; }
buscar() { # consulta la version del repo y publica si hay una nueva
	rv=$(curl -fsSL --retry 2 "$REPO/panel-servicios.sh" 2>/dev/null | grep -m1 '^VERSION=' | sed 's/^VERSION=//; s/"//g')
	hay=0; [ -n "$rv" ] && vernuevo "$VERSION" "$rv" && hay=1
	publicar buscar.json <<-FIN
	{"ts":$(date +%s),"local":"$(esc "$VERSION")","remoto":"$(esc "$rv")","hay":$hay}
	FIN
}
reparar() { # repone en cron los watchdogs que lo han perdido (idempotente)
	cru l 2>/dev/null > "$TMP/cron.rep"; n=0
	for w in /jffs/scripts/*watchdog*.sh; do
		[ -f "$w" ] || continue
		grep -qF "$w" "$TMP/cron.rep" && continue
		nm=$(basename "$w" .sh); cid="$(echo "$nm" | tr -cd 'A-Za-z0-9')WD"
		cru a "$cid" "*/2 * * * * $w" && { n=$((n + 1)); log "cron repuesto: $nm -> $cid (*/2 min)"; }
	done
	rm -f "$TMP/cron.rep"
	publicar reparar.json <<-FIN
	{"ts":$(date +%s),"n":$n}
	FIN
	rm -rf "$TMP/lock.datos"; datos
}
desinstalar() {
	cru d "$ID"; quitar_menu; borrar_paginas
	for f in services-start service-event; do [ -f /jffs/scripts/$f ] && sed -i "/# $ID\$/d" /jffs/scripts/$f; done
	[ -f "$AMTM" ] && sed -i "\\#^$YO\$#d" "$AMTM"
	rm -f "/opt/bin/$(basename "$YO" .sh)"; rm -rf "$WEBDIR" "$TMP" "$DIR"
	echo "Desinstalado. Solo se queda activada la opcion de scripts JFFS, por si la usan otros addons."
}
resumen() {
	echo "Cron activos: $(grep -c . "$TMP/cron.raw" 2>/dev/null)"
	echo "Anomalias:"; awk -F'|' '{print "  - " $3 ": " $4}' "$TMP/av" 2>/dev/null | grep . || echo "  Ninguna"
}
cron() { grep -q "\"$PESTANA\"" "$MENU" 2>/dev/null || montar; datos; :; }
evento_web() { case "$1" in "${ID}_datos") datos;; "${ID}_buscar") buscar;; "${ID}_reparar") reparar;; "${ID}_actualizar") actualizar;; esac; }
confirma() { printf '%s [s/N]: ' "$1"; read -r r; case "$r" in [sS]*) return 0;; esac; return 1; }
pausa() { printf '\nPulsa Intro para seguir '; read -r _; }
menu() {
	while :; do
		printf '\n== %s %s ==\n 1. Ver estado (consola)\n 2. Actualizar\n 3. Desinstalar\n e. Salir\nOpcion: ' "$NOMBRE" "$VERSION"
		read -r o || return 0
		case "$o" in
			1) datos; resumen; pausa;; 2) actualizar; pausa;;
			3) confirma "Desinstalar $NOMBRE?" && { desinstalar; return; };; [eE]) return;;
		esac
	done
}

case "$1" in
	'') menu;; instalar) instalar;; desinstalar) desinstalar;; actualizar) actualizar;; arranque) arranque;;
	cron) cron;; datos|estado) datos; resumen;; evento) evento_web "$2";;
	*) echo "$NOMBRE $VERSION"; echo "Uso: panel-servicios [datos | actualizar | desinstalar]";;
esac
