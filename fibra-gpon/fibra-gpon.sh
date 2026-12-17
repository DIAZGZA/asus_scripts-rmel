#!/bin/sh
# Fibra GPON - supervisión del módulo SFP Huawei MA5671A
# Addon para Asuswrt-Merlin. Sin argumentos abre el menú (también desde amtm).
VERSION="1.1.4"
NOMBRE="Fibra GPON"
REPO=https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/fibra-gpon
export PATH=/sbin:/bin:/usr/sbin:/usr/bin:/opt/sbin:/opt/bin:$PATH
ID=fibragpon
DIR=/jffs/addons/$ID
TMP=/tmp/$ID
WEBDIR=/www/user/$ID
YO=$DIR/fibra-gpon.sh
PAGINA=fibra.asp
PESTANA="Fibra GPON"
MENU=/www/require/modules/menuTree.js
AMTM=/jffs/addons/amtm/personalscript.conf
CONF=$DIR/config
CLAVE=$DIR/gpon.clave
GPON_IP=192.168.1.10; GPON_USER=root; GPON_PORT=22; GPON_IF=auto; GPON_METODO=auto; WEB=0; WEB_PORT=8810
[ -f "$CONF" ] && . "$CONF"
umask 077
mkdir -p "$TMP"

# ---------- utilidades ----------
log() { logger -t "$ID" "$*"; }
nv() { nvram get "$1" 2>/dev/null; }
num() { case "$1" in ''|*[!0-9]*) echo "${2:-0}";; *) echo "$1";; esac; }
# Escapa texto para JSON. "<" se escapa porque la web del router interpreta "<%".
esc() { printf '%s' "$1" | tr '\n\t\r' '   ' | tr -d '\000-\037' | sed 's/\\/\\\\/g; s/"/\\"/g; s/</\\u003c/g'; }
limite() { # limite SEGUNDOS orden...
	_s=$1; shift
	"$@" & _p=$!
	( sleep "$_s"; kill "$_p" ) >/dev/null 2>&1 & _w=$!
	wait "$_p"; _r=$?
	kill "$_w" 2>/dev/null; wait "$_w" 2>/dev/null
	return $_r
}
bloquear() { # un solo proceso por tarea; un bloqueo de más de 3 min se considera muerto
	_l=$TMP/lock.$1; _t=$(cut -d. -f1 /proc/uptime)
	if ! mkdir "$_l" 2>/dev/null; then
		_v=$(num "$(cat "$_l/t" 2>/dev/null)")
		[ $((_t - _v)) -lt 180 ] && return 1
	fi
	echo "$_t" > "$_l/t"
}
liberar() { rm -rf "$TMP/lock.$1"; }
publicar() { mkdir -p "$WEBDIR"; cat > "$WEBDIR/.$1" && mv "$WEBDIR/.$1" "$WEBDIR/$1"; }

# aviso ID NIVEL TITULO DETALLE QUE_HACER   (se acumula en $AV)
aviso() { printf '%s|%s|%s|%s|%s\n' "$1" "$2" "$(echo "$3" | tr '|' '/')" "$(echo "$4" | tr '|' '/')" "$(echo "$5" | tr '|' '/')" >> "$AV"; }
avisos_json() {
	sed 's/\\/\\\\/g; s/"/\\"/g; s/</\\u003c/g' "$1" 2>/dev/null |
	awk -F'|' 'NF>=5{printf "%s{\"id\":\"%s\",\"n\":\"%s\",\"t\":\"%s\",\"d\":\"%s\",\"a\":\"%s\"}", (c++?",":""),$1,$2,$3,$4,$5}'
}
evento() { echo "$(date +%s)|$1|$(echo "$2" | tr '|' '/')" >> "$TMP/eventos"; tail -n 200 "$TMP/eventos" > "$TMP/eventos.n" && mv "$TMP/eventos.n" "$TMP/eventos"; }
# Compara con la pasada anterior y anota qué anomalía empieza o termina
registrar_cambios() {
	touch "$TMP/prev.$1"
	while IFS='|' read -r id n t d a; do
		grep -q "^$id|" "$TMP/prev.$1" || { evento "$n" "$t. $d"; log "[$n] $t. $d"; }
	done < "$2"
	while IFS='|' read -r id n t d a; do
		grep -q "^$id|" "$2" || { evento ok "Resuelto: $t"; log "Resuelto: $t"; }
	done < "$TMP/prev.$1"
	cp "$2" "$TMP/prev.$1"
}
eventos_json() {
	tail -n 40 "$TMP/eventos" 2>/dev/null | sed 's/\\/\\\\/g; s/"/\\"/g; s/</\\u003c/g' |
	awk -F'|' 'NF>=3{printf "%s[%s,\"%s\",\"%s\"]",(c++?",":""),$1,$2,$3}'
}
guardar_conf() {
	cat > "$CONF.n" <<-FIN
	GPON_IP=$GPON_IP
	GPON_USER=$GPON_USER
	GPON_PORT=$GPON_PORT
	GPON_IF=$GPON_IF
	GPON_METODO=$GPON_METODO
	WEB=$WEB
	WEB_PORT=$WEB_PORT
	FIN
	mv "$CONF.n" "$CONF"
}

# ---------- acceso al módulo GPON ----------
red24() { echo "${1%.*}"; }
origen() { # IP con la que el router habla con el módulo
	l=$(nv lan_ipaddr)
	if [ "$(red24 "$l")" = "$(red24 "$GPON_IP")" ]; then echo "$l"
	elif [ "${GPON_IP##*.}" = 9 ]; then echo "$(red24 "$GPON_IP").8"
	else echo "$(red24 "$GPON_IP").9"; fi
}
quitar_ruta() {
	[ -f "$TMP/ruta" ] || return 0
	read -r ri rs rip < "$TMP/ruta"
	ip route del "$rip/32" dev "$ri" 2>/dev/null
	[ "$rs" != "$(nv lan_ipaddr)" ] && ip addr del "$rs/32" dev "$ri" 2>/dev/null
	rm -f "$TMP/ruta"
}
poner_ruta() {
	_o=$(origen)
	[ "$_o" != "$(nv lan_ipaddr)" ] && ! ip addr show dev "$1" | grep -q "inet $_o/" && ip addr add "$_o/32" dev "$1" 2>/dev/null
	ip route replace "$GPON_IP/32" dev "$1" src "$_o" 2>/dev/null || return 1
	echo "$1 $_o $GPON_IP" > "$TMP/ruta"
}
responde() {
	ping -c 2 -W 2 "$GPON_IP" >/dev/null 2>&1 && return 0
	ip neigh show "$GPON_IP" dev "$1" 2>/dev/null | grep -q lladdr
}
en_lan() { [ -e "/sys/class/net/$1/brport" ]; }
detectar() { # busca por qué interfaz contesta el módulo
	ERR=""
	if [ "$GPON_IP" = "$(nv lan_ipaddr)" ]; then ERR="El router y el módulo tienen la misma IP ($GPON_IP). Cambia la IP LAN del router."; return 1; fi
	quitar_ruta
	if [ -e /sys/class/net/eth9 ] && en_lan eth9; then
		if responde br0; then GPON_IF=br0; guardar_conf; return 0; fi
	elif [ "$(red24 "$(nv lan_ipaddr)")" = "$(red24 "$GPON_IP")" ] && ping -c 2 -W 1 "$GPON_IP" >/dev/null 2>&1 && ip neigh show "$GPON_IP" dev br0 | grep -q lladdr; then
		ERR="Otro equipo de tu red local usa la IP $GPON_IP. Cámbiale la IP para poder llegar al módulo."; return 1
	fi
	vistos=" "
	for i in eth9 $(nv wan0_ifname) wan0 eth0; do
		case "$vistos" in *" $i "*) continue;; esac; vistos="$vistos$i "
		case "$i" in ppp*|br*|lo) continue;; esac
		[ -e "/sys/class/net/$i" ] || continue
		en_lan "$i" && continue
		poner_ruta "$i" && responde "$i" && { GPON_IF=$i; guardar_conf; return 0; }
		quitar_ruta
	done
	ERR="El módulo no contesta en $GPON_IP (probado:$vistos). Puede tener otra IP o no atender la gestión por el puerto WAN."
	return 1
}
asegurar_ruta() {
	if [ "$GPON_IF" = auto ]; then detectar; return $?; fi
	if [ "$GPON_IF" != br0 ]; then
		case "$(ip route get "$GPON_IP" 2>/dev/null)" in
			*" dev $GPON_IF "*) ;;
			*) poner_ruta "$GPON_IF" ;;
		esac
	fi
	responde "$GPON_IF" && return 0
	if [ "$GPON_IF" = br0 ]; then detectar; return $?; fi
	ERR="El módulo no contesta en $GPON_IP por $GPON_IF. Si acabas de reiniciarlo, espera 2 minutos."; return 1
}
por_dbclient() { ( export DROPBEAR_PASSWORD="$PASS" HOME=$TMP; limite 25 dbclient -y -y -p "$GPON_PORT" "$GPON_USER@$GPON_IP" "$1" < /dev/null 2>"$TMP/ssh.err" ); }
por_openssh() {
	[ -x /opt/bin/ssh ] || { echo "no matching: falta openssh-client" > "$TMP/ssh.err"; return 1; }
	printf '#!/bin/sh\nprintf "%%s\\n" "$PF_PASS"\n' > "$TMP/pide"; chmod 700 "$TMP/pide"
	( export PF_PASS="$PASS" SSH_ASKPASS="$TMP/pide" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
	  limite 25 /opt/bin/ssh -F /dev/null -p "$GPON_PORT" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR \
		-o ConnectTimeout=8 -o NumberOfPasswordPrompts=1 -o BatchMode=no -o PubkeyAuthentication=no -o PreferredAuthentications=password,keyboard-interactive \
		-o KexAlgorithms=+diffie-hellman-group14-sha1,diffie-hellman-group1-sha1 -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa -o Ciphers=+aes128-cbc \
		"$GPON_USER@$GPON_IP" "$1" < /dev/null 2>"$TMP/ssh.err" )
}
remoto() { # ejecuta en el módulo; deja el método que funciona en la configuración
	PASS=$(cat "$CLAVE" 2>/dev/null); ERR=""
	orden="dbclient openssh"; [ "$GPON_METODO" = openssh ] && orden="openssh dbclient"
	for m in $orden; do
		por_$m "$1" > "$TMP/ssh.out"
		if [ -s "$TMP/ssh.out" ]; then
			[ "$GPON_METODO" = $m ] || { GPON_METODO=$m; guardar_conf; }
			cat "$TMP/ssh.out"; rm -f "$TMP/ssh.out"; return 0
		fi
		if grep -qiE 'no matching|algo|unsupported|bad key types' "$TMP/ssh.err"; then ERR=cifrado
		elif grep -qiE 'denied|auth|password|remote closed' "$TMP/ssh.err"; then ERR=clave; echo $ERR > "$TMP/err"; return 1
		else ERR=${ERR:-conexion}; fi
	done
	echo "$ERR" > "$TMP/err"; return 1
}
ORDEN='export PATH=$PATH:/opt/lantiq/bin:/usr/sbin:/sbin; echo @@pf; onu ploamsg 2>&1; onu lanpsg 0 2>&1; onu gtctcg 2>&1; otop -b -g s 2>&1 | head -n 60; echo @@env; fw_printenv 2>/dev/null | grep -E "^(ont_serial|onu_serial|target|sgmii_mode|image0_version|committed_image)="; echo @@sys; cat /proc/uptime; grep -E "^Mem(Total|Free)" /proc/meminfo'

fibra() {
	bloquear fibra || return 0
	AV=$TMP/av.fibra; : > "$AV"; ahora=$(date +%s); R=$TMP/gpon.txt; : > "$R"; metodo=ninguno; err=""; ERR=""
	webok=0
	if asegurar_ruta; then
		case "$(curl -s -m 4 -o /dev/null -w "%{http_code}" "http://$GPON_IP/" 2>/dev/null)" in ""|000) ;; *) webok=1;; esac
		if [ ! -f "$CLAVE" ]; then err="Falta la contraseña del módulo. Por SSH en el router: fibra-gpon configurar"
		elif remoto "$ORDEN" > "$R" && [ -s "$R" ]; then
			metodo=$GPON_METODO
			if ! grep -q '^@@pf' "$R"; then # consola limitada: una orden por conexión
				: > "$R"; for o in "onu ploamsg" "onu lanpsg 0" "onu gtctcg"; do remoto "/opt/lantiq/bin/$o" >> "$R"; done
				grep -q curr_state "$R" || err="El módulo tiene la consola limitada y no deja leer el estado."
			fi
		else
			case "$(cat "$TMP/err" 2>/dev/null)" in
				clave) err="El módulo rechaza el usuario o la contraseña. Por SSH en el router: fibra-gpon configurar";;
				cifrado) err="El módulo usa un cifrado SSH antiguo que Merlin ya no incluye. Instala el cliente de Entware: opkg install openssh-client";;
				*) err="El módulo responde al ping pero no por SSH.";;
			esac
		fi
	else err=$ERR; fi
	rm -f "$TMP/err"

	# Vía alternativa sin contraseña: diagnóstico óptico que lee el propio router
	ddm=0
	if ! grep -q 'RSSI 1490 power' "$R"; then
		pf=$GPON_IF; case "$pf" in auto|br0|wan*|'') pf=eth9;; esac
		ethtool -m "$pf" 2>/dev/null | grep -E 'dBm|Module temperature|Laser bias|Module voltage' | grep -vi 'threshold\|alarm\|warning' > "$TMP/ddm" && ddm=1
		[ $ddm = 1 ] && cat "$TMP/ddm" >> "$R"
	fi
	tr -d '\r' < "$R" | awk '
		function n(s,u,  m){ if(match(s,"[-+]?[0-9]+(\\.[0-9]+)?[ ]*" u)){m=substr(s,RSTART,RLENGTH); sub("[ ]*" u "$","",m); return m+0} return "null" }
		function k(s,  v){ v=n(s,"K"); return v=="null"?v:sprintf("%.1f",v-273.15) }
		BEGIN{st=pv=ln=rx=tx=tl=tc=bi=vo=sg=pl=mt=mf=ut="null"}
		/curr_state=/{split($0,a,"curr_state="); st=a[2]+0; if(split($0,a,"previous_state=")>1) pv=a[2]+0}
		/link_status=/{split($0,a,"link_status="); ln=a[2]+0}
		/^errorcode=0 bip=/{for(i=1;i<=NF;i++){split($i,q,"="); c[q[1]]=q[2]}}
		/^RSSI 1490 power/{rx=n($0,"dBm")} /^tx power/{tx=n($0,"dBm")}
		/^laser temperature/{tl=k($0)} /^die temperature/{tc=k($0)}
		/^actual bias/{bi=n($0,"mA")} /^DDMI voltage/{vo=n($0,"mV"); if(vo!="null")vo=vo/1000}
		/^Signal detect/{sg=($0~/true/)?1:0} /^PLL lock/{pl=($0~/ locked/)?1:0}
		/Receiver signal average/{rx=n($0,"dBm")} /Laser output power/{tx=n($0,"dBm")}
		/Module temperature/{tl=n($0,"degrees C")} /Laser bias current/{bi=n($0,"mA")} /Module voltage/{vo=n($0,"V")}
		/^@@sys/{s=1;next} s==1{ut=int($1);s=2} /^MemTotal/{mt=int($2/1024)} /^MemFree/{mf=int($2/1024)}
		function g(x){return (x in c)?c[x]:"null"}
		END{print "g_st="st; print "g_pv="pv; print "g_ln="ln; print "g_rx="rx; print "g_tx="tx; print "g_tl="tl; print "g_tc="tc; print "g_bi="bi; print "g_vo="vo; print "g_sg="sg; print "g_pl="pl; print "g_mt="mt; print "g_mf="mf; print "g_ut="ut;
			print "g_bip="g("bip"); print "g_hec="g("hec_error_uncorr"); print "g_bwm="g("bwmap_error_uncorr"); print "g_fec="g("fec_words_uncorr"); print "g_drop="g("rx_gem_frames_dropped"); print "g_rg="g("rx_gem_frames_total"); print "g_tg="g("tx_gem_frames_total")}' | grep -E '^g_[a-z]+=(null|-?[0-9.e+]+)$' > "$TMP/g.vars"
	. "$TMP/g.vars"
	env_de() { sed -n "s/^$1=//p" "$R" | tr -d '\r' | head -n 1; }
	ser=$(env_de ont_serial); [ -n "$ser" ] || ser=$(env_de onu_serial)
	[ ${#ser} -ge 8 ] && ser="$(echo "$ser" | cut -c1-4)····$(echo "$ser" | sed 's/.*\(....\)$/\1/')" || ser=""
	fwg=$(env_de image0_version); tgt=$(env_de target)

	# Errores nuevos desde la lectura anterior
	en=0; hay_prev=0
	if [ "$g_hec" != null ] && [ -f "$TMP/p.gpon" ]; then
		en=$(echo "$g_bip $g_hec $g_bwm $g_fec" | cat "$TMP/p.gpon" - | awk 'NR==1{for(i=1;i<=4;i++)a[i]=$i} NR==2{for(i=1;i<=4;i++) if($i!="null"&&a[i]!="null"&&$i+0>=a[i]+0) s+=$i-a[i]; printf "%d",s}'); hay_prev=1
	fi
	[ "$g_hec" != null ] && echo "$g_bip $g_hec $g_bwm $g_fec" > "$TMP/p.gpon"
	min() { awk -v a="$1" -v b="$2" 'BEGIN{exit !(a+0<b+0)}'; }

	if [ "$g_st" != null ] && [ "$g_st" != 5 ]; then
		case "$g_st" in
			1) d="O1: no llega luz válida de la central"; a="Comprueba que el conector verde SC/APC está bien metido y que la fibra no está doblada.";;
			2|3) d="O$g_st: ve la central pero aún no se registra"; a="Si sigue así, suele ser el número de serie o el IDONT.";;
			4) d="O4: ajustando distancia con la central"; a="Es un paso breve. Si se queda aquí, revisa la señal óptica.";;
			6) d="O6: ha perdido la sincronización"; a="Revisa el conector y los dobleces de la fibra.";;
			7) d="O7: la central ha bloqueado este módulo"; a="Vuelve a poner el equipo de Movistar y llama al 1002.";;
			*) d="Estado $g_st"; a="Reinicia el módulo.";;
		esac
		aviso g_estado critico "La fibra no está registrada" "$d" "$a"
	fi
	if [ "$g_rx" != null ]; then
		if min "$g_rx" -27; then aviso g_rx critico "Señal óptica insuficiente" "$g_rx dBm; el módulo está diseñado para -27 o mejor" "Limpia el conector y revisa dobleces. Si no mejora, avería a Movistar."
		elif min "$g_rx" -25; then aviso g_rx aviso "Señal óptica justa" "$g_rx dBm" "Queda poco margen. Revisa conector y dobleces."
		elif min -8 "$g_rx"; then aviso g_rx critico "Demasiada señal óptica" "$g_rx dBm; el máximo del módulo es -8" "Puede dañar el receptor: hace falta un atenuador."; fi
		if [ -f "$TMP/h.fibra" ] && [ "$(wc -l < "$TMP/h.fibra")" -ge 24 ]; then
			md=$(awk -F'[][,]' '$3!="null"{s+=$3;n++}END{if(n)printf "%.2f",s/n; else print "null"}' "$TMP/h.fibra")
			[ "$md" != null ] && min "$g_rx" "$(awk -v a="$md" 'BEGIN{print a-2}')" && aviso g_caida aviso "La señal ha bajado de golpe" "$g_rx dBm, cuando la media del día es $md" "Alguien puede haber movido o doblado la fibra."
		fi
	fi
	if [ "$g_tx" != null ] && [ "$g_st" = 5 ]; then { min "$g_tx" 0.5 || min 5 "$g_tx"; } && aviso g_tx aviso "Potencia del láser fuera de rango" "$g_tx dBm; lo normal es de 0,5 a 5" "El láser puede estar envejeciendo."; fi
	if [ "$g_tl" != null ]; then
		if min 84.9 "$g_tl"; then aviso g_temp critico "Módulo demasiado caliente" "$g_tl °C" "Mejora la ventilación ya: puede apagarse o dañarse."
		elif min 69.9 "$g_tl"; then aviso g_temp aviso "Módulo caliente" "$g_tl °C" "Deja aire alrededor del router o pon un ventilador pequeño."; fi
	fi
	[ "$en" -gt 100 ] && aviso g_err aviso "Errores en la fibra" "$en nuevos desde la lectura anterior" "Si se repite, limpia el conector y mira la señal."
	[ -n "$err" ] && aviso g_acceso aviso "No se puede leer el módulo" "$err" "Internet puede funcionar igual: solo falla la supervisión."
	registrar_cambios fibra "$AV"

	touch "$TMP/h.fibra"
	if [ "$g_rx" != null ] || [ "$g_st" != null ]; then
		echo "[$ahora,$g_rx,$g_tx,$g_tl,$g_st,$en]" >> "$TMP/h.fibra"; tail -n 288 "$TMP/h.fibra" > "$TMP/h.f"; mv "$TMP/h.f" "$TMP/h.fibra"
	fi
	[ $ddm = 1 ] && [ "$metodo" = ninguno ] && metodo=ddm
	[ "$hay_prev" = 1 ] || en=null
	publicar fibra.json <<-FIN
	{"v":"$VERSION","ts":$ahora,"metodo":"$metodo","err":"$(esc "$err")","ip":"$GPON_IP","if":"$GPON_IF","st":$g_st,"pv":$g_pv,"ln":$g_ln,"rx":$g_rx,"tx":$g_tx,"tl":$g_tl,"tc":$g_tc,"bias":$g_bi,"volt":$g_vo,"sg":$g_sg,"pll":$g_pl,"mt":$g_mt,"mf":$g_mf,"up":$g_ut,
	"c":{"bip":$g_bip,"hec":$g_hec,"bwm":$g_bwm,"fec":$g_fec,"drop":$g_drop,"rxg":$g_rg,"txg":$g_tg},"en":$en,"ser":"$(esc "$ser")","fw":"$(esc "$fwg")","tgt":"$(esc "$tgt")",
	"wan":{"e":"$(esc "$(nv wan0_state_t)")","ip":"$(esc "$(nv wan0_ipaddr)")","p":"$(esc "$(nv wan0_proto)")","gw":"$(esc "$(nv wan0_gateway)")"},
	"web":$WEB,"webok":$webok,"webp":$WEB_PORT,"lan":"$(esc "$(nv lan_ipaddr)")","an":[$(avisos_json "$AV")],"hist":[$(awk '{printf "%s%s",(NR>1?",":""),$0}' "$TMP/h.fibra")],"ev":[$(eventos_json)]}
	FIN
	liberar fibra
}

# ---------- acceso a la web del módulo (solo desde la LAN) ----------
web_quitar() {
	[ -f "$TMP/web" ] || return 0
	read -r wl wp wi wg ws < "$TMP/web"
	iptables -t nat -D PREROUTING -i br0 -d "$wl" -p tcp --dport "$wp" -j DNAT --to-destination "$wg:80" 2>/dev/null
	iptables -t nat -D POSTROUTING -o "$wi" -d "$wg" -p tcp --dport 80 -j SNAT --to-source "$ws" 2>/dev/null
	iptables -D FORWARD -i br0 -o "$wi" -d "$wg" -p tcp --dport 80 -j ACCEPT 2>/dev/null
	rm -f "$TMP/web"
}
web_poner() {
	web_quitar
	[ "$WEB" = 1 ] || return 0
	case "$GPON_IF" in auto|br0) return 0;; esac
	wl=$(nv lan_ipaddr); ws=$(origen)
	iptables -t nat -I PREROUTING -i br0 -d "$wl" -p tcp --dport "$WEB_PORT" -j DNAT --to-destination "$GPON_IP:80"
	iptables -t nat -I POSTROUTING -o "$GPON_IF" -d "$GPON_IP" -p tcp --dport 80 -j SNAT --to-source "$ws"
	iptables -I FORWARD -i br0 -o "$GPON_IF" -d "$GPON_IP" -p tcp --dport 80 -j ACCEPT
	echo "$wl $WEB_PORT $GPON_IF $GPON_IP $ws" > "$TMP/web"
}

# ---------- integración en la web de Merlin ----------
borrar_paginas() { for f in /www/user/user*.asp; do [ -f "$f" ] && grep -q "$ID-pagina" "$f" && rm -f "$f" "${f%.asp}.title"; done; }
quitar_menu() {
	[ -f /tmp/menuTree.js ] || return 0
	umount "$MENU" 2>/dev/null
	sed -i "/tabName: \"$PESTANA\"/d" /tmp/menuTree.js
	mount -o bind /tmp/menuTree.js "$MENU"
}
montar() {
	# los dos addons tocan el mismo menú: se espera el turno
	n=0; while ! mkdir /tmp/panelmenu.lock 2>/dev/null; do n=$((n + 1)); [ $n -ge 10 ] && break; sleep 1; done
	mkdir -p "$WEBDIR"; chmod 755 "$WEBDIR"; borrar_paginas
	. /usr/sbin/helper.sh
	am_get_webui_page "$DIR/$PAGINA"
	if [ "$am_webui_page" = none ]; then rmdir /tmp/panelmenu.lock; log "No quedan huecos para páginas"; echo "No quedan huecos para páginas de addons."; return 1; fi
	cp "$DIR/$PAGINA" "/www/user/$am_webui_page"; chmod 644 "/www/user/$am_webui_page"
	echo "$PESTANA" > "/www/user/${am_webui_page%.asp}.title"
	cp "$DIR/comun.js" "$WEBDIR/comun.js"; chmod 644 "$WEBDIR/comun.js"
	[ -f /tmp/menuTree.js ] || cp "$MENU" /tmp/menuTree.js
	umount "$MENU" 2>/dev/null
	sed -i "/tabName: \"$PESTANA\"/d" /tmp/menuTree.js
	linea="{url: \"$am_webui_page\", tabName: \"$PESTANA\"},"
	# En la sección Addons si otro addon ya la creó; si no, en Administración
	awk -v l="$linea" '{ if(!h && a && /url: "NULL"|Help & Support/){print l; h=1} print } /index: "menu_Addons"/{a=1}' /tmp/menuTree.js > "$TMP/menu"
	grep -qF "$linea" "$TMP/menu" || awk -v l="$linea" '{print} !h && /Tools_OtherSettings\.asp/{print l; h=1}' /tmp/menuTree.js > "$TMP/menu"
	if grep -qF "$linea" "$TMP/menu"; then cat "$TMP/menu" > /tmp/menuTree.js; else echo "No he encontrado dónde añadir la pestaña en el menú."; fi
	rm -f "$TMP/menu"; chmod 644 /tmp/menuTree.js
	mount -o bind /tmp/menuTree.js "$MENU"
	rmdir /tmp/panelmenu.lock 2>/dev/null
}
ganchos() { # añade una sola línea marcada a cada script de Merlin
	mkdir -p /jffs/scripts
	for g in "services-start|$YO arranque &" "firewall-start|$YO cortafuegos &" "service-event|case \"\$2\" in ${ID}_*) $YO evento \"\$2\" & ;; esac"; do
		f=/jffs/scripts/${g%%|*}
		[ -f "$f" ] || echo '#!/bin/sh' > "$f"
		sed -i "/# $ID\$/d" "$f"
		[ -n "$(tail -c 1 "$f")" ] && echo >> "$f"
		echo "${g#*|} # $ID" >> "$f"; chmod 755 "$f"
	done
}
en_amtm() { # se apunta en los scripts personales de amtm (opción p, máximo 8)
	[ -d "${AMTM%/*}" ] || { echo "Abre amtm una vez y añádelo con la opción p: $YO"; return; }
	grep -qxF "$YO" "$AMTM" 2>/dev/null && return
	if [ "$(grep -c . "$AMTM" 2>/dev/null)" -ge 8 ] 2>/dev/null; then echo "amtm ya tiene 8 scripts personales: quita uno y añade $YO"; return; fi
	[ -s "$AMTM" ] && [ -n "$(tail -c 1 "$AMTM")" ] && echo >> "$AMTM"
	echo "$YO" >> "$AMTM"; echo "Añadido a amtm: aparece en su menú como p1, p2..."
}
instalar() {
	nvram get rc_support | grep -q am_addons || { echo "Este firmware no admite addons web."; exit 1; }
	[ -d /jffs/addons/panelfibra ] && { echo "Tienes la versión anterior. Quítala primero:  /jffs/addons/panelfibra/panelfibra.sh desinstalar"; exit 1; }
	[ "$(nv jffs2_scripts)" = 1 ] || { nvram set jffs2_scripts=1; nvram commit; echo "He activado los scripts JFFS (Administración > Sistema)."; }
	chmod 700 "$YO"
	[ -f "$CONF" ] || guardar_conf
	ganchos; arranque
	mkdir -p /opt/bin 2>/dev/null && ln -sf "$YO" /opt/bin/fibra-gpon 2>/dev/null
	echo "Instalado. Abre la web del router: Administración (o Addons) > $PESTANA."
	en_amtm
	if [ -f "$CLAVE" ]; then fibra; resumen; else echo; echo "Datos para entrar en el módulo:"; configurar; fi
}
arranque() {
	[ -f "$DIR/eventos" ] && [ ! -f "$TMP/eventos" ] && cp "$DIR/eventos" "$TMP/eventos"
	montar
	cru a "$ID" "* * * * * $YO cron"
	web_poner
}
actualizar() {
	echo "Descargando..."
	curl -fsSL --retry 2 "$REPO/instalar.sh" -o /tmp/$ID.sh && exec sh /tmp/$ID.sh
	echo "No se ha podido descargar. Se queda la versión actual."
}
desinstalar() {
	cru d "$ID"; web_quitar; quitar_ruta; quitar_menu; borrar_paginas
	for f in services-start firewall-start service-event; do [ -f /jffs/scripts/$f ] && sed -i "/# $ID\$/d" /jffs/scripts/$f; done
	[ -f "$AMTM" ] && sed -i "\\#^$YO\$#d" "$AMTM"
	rm -f "/opt/bin/$(basename "$YO" .sh)"; rm -rf "$WEBDIR" "$TMP" "$DIR"
	echo "Desinstalado. Solo se queda activada la opción de scripts JFFS, por si la usan otros addons."
}
configurar() {
	printf 'IP del módulo [%s]: ' "$GPON_IP"; read -r x
	[ -n "$x" ] && { echo "$x" | grep -qE '^([0-9]{1,3}\.){3}[0-9]{1,3}$' || { echo "IP no válida"; exit 1; }; GPON_IP=$x; }
	printf 'Usuario [%s]: ' "$GPON_USER"; read -r x
	[ -n "$x" ] && { echo "$x" | grep -qE '^[A-Za-z0-9_-]+$' || { echo "Usuario no válido"; exit 1; }; GPON_USER=$x; }
	printf 'Contraseña (no se ve al escribir): '; stty -echo 2>/dev/null; read -r x; stty echo 2>/dev/null; echo
	printf '%s' "$x" > "$CLAVE"; chmod 600 "$CLAVE"
	GPON_IF=auto; GPON_METODO=auto; guardar_conf
	echo "Buscando el módulo..."; fibra; resumen
}
resumen() {
	[ -f "$WEBDIR/fibra.json" ] || { echo "Sin datos todavía"; return; }
	awk -F'"err":"' '{split($2,a,"\",\"ip\""); if(a[1]!="") print "Aviso: " a[1]; exit}' "$WEBDIR/fibra.json"
	. "$TMP/g.vars"; echo "Interfaz: $GPON_IF  Método: $GPON_METODO"; echo "Estado: O$g_st  Recepción: $g_rx dBm  Emisión: $g_tx dBm  Láser: $g_tl °C" | sed 's/Onull/sin dato/; s/null [^ ]*/sin dato/g'
}
cron() {
	grep -q "\"$PESTANA\"" "$MENU" 2>/dev/null || montar
	m=$(date +%M); m=${m#0}
	[ $((m % 5)) = 0 ] && fibra
	[ "$m" = 0 ] && [ -f "$TMP/eventos" ] && ! cmp -s "$TMP/eventos" "$DIR/eventos" && cp "$TMP/eventos" "$DIR/eventos"
	:
}
reiniciar() { evento info "Reinicio del módulo pedido por el usuario"; asegurar_ruta && { remoto 'echo @@pf; (sleep 1; reboot) >/dev/null 2>&1 &' >/dev/null && echo "Reinicio enviado. Tarda de 1 a 3 minutos." || { echo "No se pudo reiniciar el módulo."; log "No se pudo reiniciar el módulo"; }; }; }
buscar() { GPON_IF=auto; GPON_METODO=auto; guardar_conf; fibra; }
web_abrir() { asegurar_ruta; WEB=1; guardar_conf; web_poner; }
web_cerrar() { WEB=0; guardar_conf; web_quitar; }
evento_web() { # única lista de acciones que acepta la web
	case "$1" in
		"${ID}_fibra") fibra;; "${ID}_reiniciar") reiniciar;; "${ID}_buscar") buscar;;
		"${ID}_web1") web_abrir; fibra;; "${ID}_web0") web_cerrar; fibra;;
	esac
}
confirma() { printf '%s [s/N]: ' "$1"; read -r r; case "$r" in [sS]*) return 0;; esac; return 1; }
pausa() { printf '\nPulsa Intro para seguir '; read -r _; }
menu() {
	while :; do
		[ "$WEB" = 1 ] && tw="Cerrar" || tw="Abrir"
		printf '\n== %s %s ==\n 1. Ver estado de la fibra\n 2. Configurar acceso al módulo\n 3. Buscar el módulo\n 4. %s la web del módulo\n 5. Reiniciar el módulo\n 6. Actualizar\n 7. Desinstalar\n e. Salir\nOpción: ' "$NOMBRE" "$VERSION" "$tw"
		read -r o || return 0
		case "$o" in
			1) fibra; resumen; pausa;; 2) configurar; pausa;; 3) buscar; resumen; pausa;;
			4) if [ "$WEB" = 1 ]; then web_cerrar; else web_abrir; echo "Ábrela en http://$(nv lan_ipaddr):$WEB_PORT/"; fi; pausa;;
			5) confirma "Te quedarás sin internet de 1 a 3 minutos. ¿Reiniciar?" && { reiniciar; pausa; };;
			6) actualizar; pausa;; 7) confirma "¿Desinstalar $NOMBRE?" && { desinstalar; return; };; [eE]) return;;
		esac
	done
}


case "$1" in
	'') menu;; instalar) instalar;; desinstalar) desinstalar;; actualizar) actualizar;; arranque) arranque;; cortafuegos) web_poner;;
	cron) cron;; fibra) fibra; resumen;; configurar) configurar;; evento) evento_web "$2";;
	*) echo "$NOMBRE $VERSION"; echo "Uso: fibra-gpon [fibra | configurar | actualizar | desinstalar]";;
esac
