#!/bin/sh
# Panel Estado - estado del router, anomalías y mejoras
# Addon para Asuswrt-Merlin. Sin argumentos abre el menú (también desde amtm).
VERSION="1.1.0"
NOMBRE="Panel Estado"
REPO=https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/panel-estado
export PATH=/sbin:/bin:/usr/sbin:/usr/bin:/opt/sbin:/opt/bin:$PATH
ID=panelestado
DIR=/jffs/addons/$ID
TMP=/tmp/$ID
WEBDIR=/www/user/$ID
YO=$DIR/panel-estado.sh
PAGINA=estado.asp
PESTANA="Panel Estado"
MENU=/www/require/modules/menuTree.js
AMTM=/jffs/addons/amtm/personalscript.conf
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

# ---------- estado del router ----------
estado() {
	bloquear estado || return 0
	AV=$TMP/av.estado; RE=$TMP/av.recom; : > "$AV"
	ahora=$(date +%s); up=$(cut -d. -f1 /proc/uptime)

	# CPU media desde la pasada anterior
	set -- $(awk '/^cpu /{i=$5+$6; t=0; for(k=2;k<=9;k++) t+=$k; print i,t; exit}' /proc/stat)
	ci=$1; ct=$2; pi=0; pt=0
	[ -f "$TMP/p.cpu" ] && read -r pi pt < "$TMP/p.cpu"
	cpu=null; [ "$(num "$pt")" -gt 0 ] && cpu=$(awk -v a="$ci" -v b="$ct" -v c="$pi" -v d="$pt" 'BEGIN{if(b>d) printf "%.0f",100*(1-(a-c)/(b-d)); else print "null"}')
	echo "$ci $ct" > "$TMP/p.cpu"
	nuc=$(grep -c '^processor' /proc/cpuinfo); [ "$nuc" -gt 0 ] || nuc=1
	carga=$(cut -d' ' -f1 /proc/loadavg)

	# Procesos: consumo medio desde la pasada anterior
	cat /proc/[0-9]*/stat 2>/dev/null | awk '{i=index($0,"("); j=0; s=$0; while((k=index(substr(s,j+1),")"))>0) j+=k; n=substr(s,i+1,j-i-1); split(substr(s,j+2),f," "); gsub(/[ |]/,"_",n); print $1, f[12]+f[13], n}' > "$TMP/p.proc.n"
	procs=$(awk -v d="$((ct - $(num "$pt")))" -v n="$nuc" 'FNR==NR{a[$1" "$3]=$2;next} ($1" "$3) in a && d>0 {v=100*($2-a[$1" "$3])/d*n; if(v>=0.5) printf "%.1f %s\n",v,$3}' "$TMP/p.proc" "$TMP/p.proc.n" 2>/dev/null | sort -rn | head -n 5 | sed 's/\\/\\\\/g; s/"/\\"/g; s/</\\u003c/g' | awk '{printf "%s[\"%s\",%s]",(c++?",":""),$2,$1}')
	mv "$TMP/p.proc.n" "$TMP/p.proc"

	set -- $(awk '/^MemTotal:/{t=$2}/^MemAvailable:/{a=$2}/^MemFree:/{f=$2}/^Cached:/{c=$2}/^Buffers:/{b=$2}END{if(a=="")a=f+b+c; printf "%d %d",t/1024,a/1024}' /proc/meminfo)
	mt=$1; ma=$2; rampct=$((100 - 100 * ma / (mt > 0 ? mt : 1)))

	tcpu=null
	if [ -r /sys/class/thermal/thermal_zone0/temp ]; then
		t=$(num "$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)"); [ "$t" -gt 1000 ] && t=$((t / 1000)); [ "$t" -gt 0 ] && tcpu=$t
	fi
	set -- $(df /jffs 2>/dev/null | awk 'END{gsub("%","",$(NF-1)); print $(NF-1)}'); jffs=$(num "$1")
	cn=$(num "$(cat /proc/sys/net/netfilter/nf_conntrack_count 2>/dev/null)"); cm=$(num "$(cat /proc/sys/net/netfilter/nf_conntrack_max 2>/dev/null)")

	# WAN
	wif=$(nv wan0_ifname); wst=$(nv wan0_state_t); wip=$(nv wan0_ipaddr); wpr=$(nv wan0_proto)
	sif=/sys/class/net/$wif/statistics; rx=null; tx=null; werr=0
	if [ -n "$wif" ] && [ -d "$sif" ]; then
		a=$(cat $sif/rx_bytes); b=$(cat $sif/tx_bytes); e=$(( $(cat $sif/rx_errors) + $(cat $sif/tx_errors) ))
		if [ -f "$TMP/p.wan" ]; then
			read -r pa pb pe pup pif < "$TMP/p.wan"
			if [ "$pif" = "$wif" ]; then
				rx=$(awk -v a="$a" -v b="$pa" -v t=$((up - pup)) 'BEGIN{if(t>0&&a>=b)printf "%.0f",(a-b)*8/t;else print "null"}')
				tx=$(awk -v a="$b" -v b="$pb" -v t=$((up - pup)) 'BEGIN{if(t>0&&a>=b)printf "%.0f",(a-b)*8/t;else print "null"}')
				[ "$e" -ge "$pe" ] && werr=$((e - pe))
			fi
		fi
		echo "$a $b $e $up $wif" > "$TMP/p.wan"
	fi
	pr=$(ping -c 4 -W 2 1.1.1.1 2>/dev/null)
	perd=$(echo "$pr" | sed -n 's/.* \([0-9]*\)% packet loss.*/\1/p'); perd=$(num "$perd" 100)
	lat=$(echo "$pr" | sed -n 's/^r[a-z-]* [^=]*= [0-9.]*\/\([0-9.]*\)\/.*/\1/p'); [ -n "$lat" ] || lat=null
	echo "$perd $lat" >> "$TMP/p.ping"; tail -n 5 "$TMP/p.ping" > "$TMP/p.ping.n"; mv "$TMP/p.ping.n" "$TMP/p.ping"
	set -- $(awk '{p+=$1; if($2!="null"){l+=$2;m++}} END{printf "%d %d %d",p/NR,(m?l/m:0),NR}' "$TMP/p.ping"); mperd=$1; mlat=$2; nping=$3
	u0=$(tr -d . < /proc/uptime | cut -d' ' -f1)
	if limite 6 nslookup www.movistar.es 127.0.0.1 >/dev/null 2>&1; then
		u1=$(tr -d . < /proc/uptime | cut -d' ' -f1); dns=$(awk -v a="$u1" -v b="$u0" 'BEGIN{print (a-b)*10}')
	else dns=null; fi

	# Puertos con cable
	puertos=""
	for p in /sys/class/net/eth[0-9]*; do
		[ -e "$p" ] || continue; n=${p##*/}
		case "$n" in *.*) continue;; esac
		command -v wl >/dev/null && wl -i "$n" ver >/dev/null 2>&1 && continue
		s=0; [ "$(cat "$p/carrier" 2>/dev/null)" = 1 ] && s=$(cat "$p/speed" 2>/dev/null)
		case "$s" in ''|-*) s=0;; esac
		puertos="$puertos${puertos:+,}[\"$n\",$s]"
	done

	# WiFi
	wifi=""; flojos=0; w=0
	for i in $(nv wl_ifnames); do
		ch=$(wl -i "$i" chanspec 2>/dev/null | awk '{print $1}'); c=0; f=0; tw=null
		for v in $i $(nv "wl${w}_vifnames"); do
			for m in $(wl -i "$v" assoclist 2>/dev/null | awk '{print $2}'); do
				c=$((c + 1)); r=$(wl -i "$v" rssi "$m" 2>/dev/null | awk '{print int($1)}')
				[ -n "$r" ] && [ "$r" -lt -75 ] 2>/dev/null && f=$((f + 1))
			done
		done
		t=$(wl -i "$i" phy_tempsense 2>/dev/null | awk '{print int($1/2+20)}'); [ "$(num "$t")" -gt 20 ] && tw=$t
		banda="5 GHz"; case "$(nv "wl${w}_nband")" in 2) banda="2,4 GHz";; 4) banda="6 GHz";; esac
		wifi="$wifi${wifi:+,}{\"b\":\"$banda\",\"c\":\"$(esc "$ch")\",\"n\":$c,\"f\":$f,\"t\":$tw}"
		[ "$banda" = "2,4 GHz" ] && ch24=$ch
		flojos=$((flojos + f)); w=$((w + 1))
	done
	cli=$(ip neigh show dev br0 2>/dev/null | awk '$0!~/FAILED|INCOMPLETE/ && $1!~/:/{n++}END{print n+0}')

	# Equipos nuevos (la primera vez solo se aprende la lista)
	K=$DIR/equipos; nuevo=1; [ -f "$K" ] || nuevo=0
	touch "$K"
	ip neigh show dev br0 2>/dev/null | awk '$0!~/FAILED|INCOMPLETE/{for(i=1;i<NF;i++) if($i=="lladdr") print tolower($(i+1))}' | sort -u > "$TMP/macs"
	while read -r m; do
		grep -qi "^$m\$" "$K" && continue
		echo "$m" >> "$K"
		[ "$nuevo" = 1 ] || continue
		nom=$(awk -v m="$m" 'tolower($2)==m{print $4" ("$3")"; exit}' /var/lib/misc/dnsmasq.leases 2>/dev/null)
		case "$m" in ?[26ae]:*) x=" Usa MAC aleatoria: puede ser un móvil ya conocido.";; *) x="";; esac
		evento info "Equipo nuevo en la red: ${nom:-sin nombre} $m.$x"
	done < "$TMP/macs"

	# Registro de hoy
	hoy=$(date '+%b %e'); cat /tmp/syslog.log-1 /tmp/syslog.log 2>/dev/null | grep "^$hoy" | grep -vE ' (panelestado|fibragpon): ' > "$TMP/hoy"
	cuenta() { grep -ciE "$1" "$TMP/hoy"; }
	oom=$(cuenta 'out of memory|oom-killer|oom_reaper'); ker=$(cuenta 'call trace|kernel panic|segfault|Oops:')
	ppp=$(cuenta 'pppd.*(connection terminated|modem hangup|no response to)'); lnk=$(cuenta 'eth[0-9]+.*link.*down')
	log_mal=$(cuenta 'dropbear.*(bad password|nonexistent user)|login.*fail')
	rm -f "$TMP/hoy"

	# --- anomalías ---
	[ "$cpu" != null ] && [ "$cpu" -ge 85 ] && aviso cpu aviso "CPU muy cargada" "Media del ${cpu}% en el último minuto" "Mira abajo qué proceso consume más."
	[ $((100 * ma / (mt > 0 ? mt : 1))) -lt 8 ] && aviso ram critico "Poca memoria libre" "Quedan $ma MB de $mt MB" "Desactiva addons o funciones que no uses y reinicia el router."
	if [ "$tcpu" != null ]; then
		if [ "$tcpu" -ge 100 ]; then aviso temp critico "Temperatura de CPU peligrosa" "$tcpu °C" "Apágalo unos minutos y mejora la ventilación."
		elif [ "$tcpu" -ge 90 ]; then aviso temp aviso "Temperatura de CPU alta" "$tcpu °C" "Sepáralo de la pared y de otros aparatos que den calor."; fi
	fi
	[ "$jffs" -ge 85 ] && aviso jffs aviso "Almacenamiento JFFS casi lleno" "Ocupado al ${jffs}%" "Borra registros o addons que no uses; si se llena se pierden ajustes."
	[ "$cm" -gt 0 ] && [ $((100 * cn / cm)) -ge 80 ] && aviso conn aviso "Demasiadas conexiones abiertas" "$cn de $cm" "Suele ser un equipo con P2P o infectado."
	if [ "$wst" != 2 ]; then aviso wan critico "Internet desconectado" "La WAN no está conectada (estado ${wst:-desconocido})" "Si la pestaña Fibra GPON no marca O5, el problema es la fibra. Si marca O5, revisa usuario y VLAN de la WAN."
	elif [ "$mperd" -ge 50 ] && [ "$nping" -ge 2 ]; then aviso perdida critico "Pérdida de paquetes grave" "${mperd}% de media en los últimos minutos" "Comprueba la señal de la fibra."
	elif [ "$mperd" -ge 10 ] && [ "$nping" -ge 5 ]; then aviso perdida aviso "Se pierden paquetes" "${mperd}% de media en los últimos minutos" "Comprueba la señal óptica y si alguien satura la línea."; fi
	[ "$mlat" -ge 80 ] && [ "$nping" -ge 5 ] && aviso latencia aviso "Latencia alta" "$mlat ms de media" "Puede ser saturación de la línea o un fallo de la operadora."
	if [ "$dns" = null ]; then aviso dns critico "El DNS no responde" "No se ha podido resolver un nombre" "Revisa los servidores en WAN > DNS."
	elif [ "$dns" -ge 400 ]; then aviso dnslento aviso "DNS lento" "$dns ms" "Prueba otros servidores en WAN > DNS."; fi
	[ "$werr" -ge 20 ] && aviso errores aviso "Errores en el puerto WAN" "$werr en el último minuto" "Puede ser el módulo mal asentado o una velocidad de enlace que no encaja."
	[ "$oom" -gt 0 ] && aviso oom critico "El router se ha quedado sin memoria hoy" "$oom avisos en el registro" "Reduce addons; crea un swap en USB desde amtm."
	[ "$ker" -gt 0 ] && aviso kernel aviso "Fallos internos en el registro" "$ker hoy" "Crea el informe para ver qué proceso falla."
	[ "$ppp" -ge 2 ] && aviso ppp aviso "La conexión PPPoE se ha cortado" "$ppp avisos hoy" "Compara la hora con los avisos de la fibra."
	[ "$lnk" -ge 5 ] && aviso enlace aviso "Un puerto se cae repetidamente" "$lnk veces hoy" "Cambia el cable o revisa el equipo conectado."
	[ "$log_mal" -ge 5 ] && aviso acceso aviso "Intentos fallidos de entrar al router" "$log_mal hoy" "Si no has sido tú, cambia la contraseña y cierra el acceso desde internet."
	[ "$flojos" -ge 3 ] && aviso wifi info "Varios equipos con WiFi flojo" "$flojos por debajo de -75 dBm" "Acerca el router o añade un nodo AiMesh."
	registrar_cambios estado "$AV"

	# --- recomendaciones (solo se informan, no se cambia nada) ---
	T=$AV; AV=$RE; : > "$AV"
	[ "$(nv misc_http_x)" = 1 ] && aviso r_web critico "Web del router abierta a internet" "Cualquiera puede intentar entrar" "Administración > Sistema > acceso web desde WAN: No. Usa una VPN."
	[ "$(nv sshd_enable)" = 1 ] && aviso r_ssh critico "SSH abierto a internet" "Está en LAN y WAN" "Administración > Sistema > SSH: solo LAN."
	[ "$(nv telnetd_enable)" = 1 ] && aviso r_tel aviso "Telnet activado" "Envía la contraseña sin cifrar" "Administración > Sistema > Telnet: No."
	[ "$(nv fw_enable_x)" = 0 ] && aviso r_fw critico "Cortafuegos desactivado" "La red queda expuesta" "Cortafuegos > General: Sí."
	for i in 0 1 2; do case "$(nv wl${i}_auth_mode_x)" in open|shared) [ "$(nv wl${i}_radio)" = 1 ] && aviso r_wl$i critico "WiFi sin contraseña o con cifrado obsoleto" "Radio $i" "Inalámbrico > General: WPA2 o WPA3.";; esac; done
	[ "$(nv wps_enable)" = 1 ] && aviso r_wps info "WPS activado" "Facilita los ataques a la WiFi" "Inalámbrico > WPS: No, si no lo usas."
	[ "$(nv wan0_upnp_enable)" = 1 ] && aviso r_upnp info "UPnP activado" "Los equipos pueden abrir puertos solos" "Desactívalo en WAN si no usas consolas o P2P."
	[ "$(nv ntp_ready)" = 1 ] || aviso r_ntp aviso "Hora sin sincronizar" "Afecta a certificados y registros" "Administración > Sistema > servidor NTP."
	grep -q '^pktrunner ' /proc/modules 2>/dev/null || aviso r_hw aviso "Aceleración por hardware no detectada" "Sin ella no se alcanza la velocidad máxima" "Revisa LAN > Control del switch y si algún QoS la desactiva."
	[ "$(nv qos_enable)" = 1 ] && aviso r_qos info "QoS activado" "Puede limitar la velocidad en fibra rápida" "Con 600 Mb o más, prueba a desactivarlo y compara."
	case "$ch24" in [0-9]*[lu]) aviso r_24 info "2,4 GHz usa 40 MHz" "Con vecinos cerca causa interferencias" "Inalámbrico > General > 2,4 GHz: ancho de 20 MHz.";; esac
	[ "$(num "$(nv webs_state_flag)")" -gt 0 ] && aviso r_fwup info "Hay firmware nuevo" "Según el propio router" "Haz copia de seguridad antes de actualizar."
	AV=$T

	touch "$TMP/h.estado"
	ult=$(tail -n 1 "$TMP/h.estado" | cut -d, -f1 | tr -d '['); 
	if [ $((ahora - $(num "$ult"))) -ge 290 ]; then
		echo "[$ahora,$cpu,$rampct,$tcpu,$lat,$perd,$rx,$tx]" >> "$TMP/h.estado"
		tail -n 288 "$TMP/h.estado" > "$TMP/h.n"; mv "$TMP/h.n" "$TMP/h.estado"
	fi
	fwv="$(nv firmver).$(nv buildno)_$(nv extendno)"; mod=$(nv productid)
	publicar estado.json <<-FIN
	{"v":"$VERSION","ts":$ahora,"modelo":"$(esc "$mod")","fw":"$(esc "$fwv")","up":$up,"cpu":$cpu,"nuc":$nuc,"carga":$carga,"ram":$rampct,"ramt":$mt,"raml":$ma,"tcpu":$tcpu,"jffs":$jffs,"conn":$cn,"connm":$cm,
	"wan":{"e":"$(esc "$wst")","p":"$(esc "$wpr")","ip":"$(esc "$wip")","if":"$(esc "$wif")","rx":$rx,"tx":$tx,"lat":$lat,"perd":$perd,"dns":$dns},
	"puertos":[$puertos],"wifi":[$wifi],"cli":$cli,"procs":[$procs],
	"an":[$(avisos_json "$TMP/av.estado")],"re":[$(avisos_json "$RE")],
	"hist":[$(paste -sd, "$TMP/h.estado" 2>/dev/null || awk '{printf "%s%s",(NR>1?",":""),$0}' "$TMP/h.estado")],
	"ev":[$(eventos_json)]}
	FIN
	liberar estado
}

# ---------- informe sin datos privados ----------
informe() {
	I=$TMP/informe.txt
	{
		echo "PANEL ESTADO $VERSION - informe del $(date '+%d/%m/%Y %H:%M')"
		echo "== Router"; echo "$(nv productid) $(nv firmver).$(nv buildno)_$(nv extendno)"; uptime; free
		echo "== Estado"; grep -v '"hist"' "$WEBDIR/estado.json"
		echo "== Fibra"; sed 's/"hist":.*/"fin":1}/' /www/user/fibragpon/fibra.json 2>/dev/null || echo "Addon Fibra GPON no instalado"
		echo "== Ajustes"
		for v in wan0_proto wan0_ifname wan0_gw_ifname wan0_pppoe_ifname wan0_dot1q wan0_vid wan0_state_t wan0_sbstate_t wan0_dns wans_dualwan wans_mode switch_wantag qos_enable qos_type ctf_disable runner_disable fc_disable jumbo_frame_enable bwdpi_db_enable TM_EULA smart_connect_x wl0_bw wl1_bw wl0_11be wl1_11be sw_mode ipv6_service dnspriv_enable jffs2_scripts sshd_enable; do echo "$v=$(nv $v)"; done
		echo "== Interfaces"; ip -o link | cut -c1-150; ip route
		echo "== eth9"; ethtool eth9 2>&1 | grep -E 'Speed|Duplex|Link|Auto'; ethtool -m eth9 2>&1 | head -n 5
		echo "== Salida del módulo"; grep -vE 'serial=' /tmp/fibragpon/gpon.txt 2>/dev/null; cat /tmp/fibragpon/ssh.err 2>/dev/null
		echo "== Addons"; ls /jffs/addons
		echo "== Registro"; grep -iE 'error|fail|down|terminated|oom|trace' /tmp/syslog.log 2>/dev/null | tail -n 40
	} 2>&1 | limpiar > "$I"
	printf '{"ts":%s,"texto":"%s"}\n' "$(date +%s)" "$(sed 's/\\/\\\\/g; s/"/\\"/g; s/</\\u003c/g' "$I" | tr '\t' ' ' | tr -d '\r' | awk '{printf "%s\\n",$0}' | tr -d '\000-\037')" | publicar informe.json
}
limpiar() { # oculta MAC, IP públicas, IPv6, nombres de WiFi y de equipos
	_pat=$(for v in wan0_pppoe_username wl0_ssid wl1_ssid wl2_ssid http_username lan_hostname; do x=$(nv $v); [ ${#x} -ge 4 ] && printf '%s\n' "$x"; done | sed 's/[][\/$*.^&]/\\&/g; s/.*/s\/&\/[oculto]\/g/')
	sed -e "$_pat" -e 's/\([0-9A-Fa-f][0-9A-Fa-f]:\)\{5\}[0-9A-Fa-f][0-9A-Fa-f]/[MAC]/g' -e 's/\([0-9A-Fa-f]\{1,4\}:\)\{3,7\}[0-9A-Fa-f:]*/[IPv6]/g' -e 's/Equipo nuevo en la red: [^"]*/Equipo nuevo en la red/g' |
	awk '{o="";s=$0; while(match(s,/[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/)){p=substr(s,RSTART,RLENGTH); split(p,q,"."); if(!(q[1]==10||q[1]==127||q[1]==0||q[1]==255||(q[1]==192&&q[2]==168)||(q[1]==172&&q[2]>=16&&q[2]<=31)||p=="1.1.1.1")) p="[IP]"; o=o substr(s,1,RSTART-1) p; s=substr(s,RSTART+RLENGTH)} print o s}'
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
	for g in "services-start|$YO arranque &" "service-event|case \"\$2\" in ${ID}_*) $YO evento \"\$2\" & ;; esac"; do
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
	ganchos; arranque
	mkdir -p /opt/bin 2>/dev/null && ln -sf "$YO" /opt/bin/panel-estado 2>/dev/null
	echo "Primera lectura..."; estado
	echo "Instalado. Abre la web del router: Administración (o Addons) > $PESTANA."
	en_amtm
}
arranque() {
	[ -f "$DIR/eventos" ] && [ ! -f "$TMP/eventos" ] && cp "$DIR/eventos" "$TMP/eventos"
	montar
	cru a "$ID" "* * * * * $YO cron"
	:
}
actualizar() {
	echo "Descargando..."
	curl -fsSL --retry 2 "$REPO/instalar.sh" -o /tmp/$ID.sh && exec sh /tmp/$ID.sh
	echo "No se ha podido descargar. Se queda la versión actual."
}
desinstalar() {
	cru d "$ID"; quitar_menu; borrar_paginas
	for f in services-start firewall-start service-event; do [ -f /jffs/scripts/$f ] && sed -i "/# $ID\$/d" /jffs/scripts/$f; done
	[ -f "$AMTM" ] && sed -i "\\#^$YO\$#d" "$AMTM"
	rm -f "/opt/bin/$(basename "$YO" .sh)"; rm -rf "$WEBDIR" "$TMP" "$DIR"
	echo "Desinstalado. Solo se queda activada la opción de scripts JFFS, por si la usan otros addons."
}
resumen() {
	echo "Anomalías:"; awk -F'|' '{print "  - " $3 ": " $4}' "$TMP/av.estado" | grep . || echo "  Ninguna"
	echo "Mejoras recomendadas:"; awk -F'|' '{print "  - " $3 ". " $5}' "$TMP/av.recom" | grep . || echo "  Ninguna"
}
cron() {
	grep -q "\"$PESTANA\"" "$MENU" 2>/dev/null || montar
	estado
	[ "$(date +%M)" = 00 ] && [ -f "$TMP/eventos" ] && ! cmp -s "$TMP/eventos" "$DIR/eventos" && cp "$TMP/eventos" "$DIR/eventos"
	:
}
evento_web() { case "$1" in "${ID}_estado") estado;; "${ID}_informe") informe;; esac; } # única lista de acciones que acepta la web
confirma() { printf '%s [s/N]: ' "$1"; read -r r; case "$r" in [sS]*) return 0;; esac; return 1; }
pausa() { printf '\nPulsa Intro para seguir '; read -r _; }
menu() {
	while :; do
		printf '\n== %s %s ==\n 1. Ver estado y recomendaciones\n 2. Crear informe\n 3. Actualizar\n 4. Desinstalar\n e. Salir\nOpción: ' "$NOMBRE" "$VERSION"
		read -r o || return 0
		case "$o" in
			1) estado; resumen; pausa;; 2) informe; cat "$TMP/informe.txt"; pausa;; 3) actualizar; pausa;;
			4) confirma "¿Desinstalar $NOMBRE?" && { desinstalar; return; };; [eE]) return;;
		esac
	done
}


case "$1" in
	'') menu;; instalar) instalar;; desinstalar) desinstalar;; actualizar) actualizar;; arranque) arranque;;
	cron) cron;; estado) estado; resumen;; informe) informe; cat "$TMP/informe.txt";; evento) evento_web "$2";;
	*) echo "$NOMBRE $VERSION"; echo "Uso: panel-estado [estado | informe | actualizar | desinstalar]";;
esac
